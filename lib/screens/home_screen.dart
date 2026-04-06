import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:demo/constants/app_colors.dart';
import 'package:demo/models/note_model.dart';
import 'package:demo/utils/db_helper.dart';
import 'package:demo/utils/network_service.dart';
import 'package:demo/services/sync_service.dart';
import 'package:demo/widgets/note_card.dart';
import 'package:sqflite/sqflite.dart';
import 'add_note_dialog.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Note> notes = [];
  bool showLikedOnly = false;
  bool isLoading = true;

  StreamSubscription? _subscription;

  @override
  void initState() {
    super.initState();
    NetworkService.startListening();
    initLoad(); 
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }


  Future<void> initLoad() async {
    await fetchLocalNotes();

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }

    listenToFirebase();
  }

  String getTime() {
    final now = DateTime.now();
    return "${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}";
  }


  Future<void> fetchLocalNotes() async {
    final db = await DBHelper.getDb();
    final data = await db.query('notes');

    List<Note> loaded = data.map((e) => Note.fromDb(e)).toList();

    loaded.sort((a, b) => b.id.compareTo(a.id));

    setState(() {
      notes = loaded;
      isLoading = false;
    });
  }

 
  void listenToFirebase() async {
    if (!await NetworkService.hasInternet()) return;

    final db = await DBHelper.getDb();

    _subscription = _firestore.collection("notes").snapshots().listen(
      (snapshot) async {
        await SyncService.processQueue();

        List<Note> firebaseNotes = snapshot.docs
            .map((doc) => Note.fromFirestore(doc.data(), doc.id))
            .toList();

        firebaseNotes.sort((a, b) => b.id.compareTo(a.id));

        for (var note in firebaseNotes) {
          await db.insert(
            'notes',
            {
              'id': note.id,
              'title': note.title,
              'content': note.content,
              'date': note.date,
              'liked': note.liked ? 1 : 0,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        fetchLocalNotes();
      },
    );
  }

  void addNote(String title, String content) async {
    String id = DateTime.now().millisecondsSinceEpoch.toString();

    final note = Note(
      id: id,
      title: title,
      content: content,
      date: getTime(),
    );

    final db = await DBHelper.getDb();

    await db.insert('notes', {
      'id': note.id,
      'title': note.title,
      'content': note.content,
      'date': note.date,
      'liked': 0,
    });

    await fetchLocalNotes();

    if (!await NetworkService.hasInternet()) {
      await DBHelper.addToQueue('add_note', note.toJsonString());
    } else {
      await SyncService.addNoteToFirebase(note.toMap());
    }
  }


  void toggleLike(int index) async {
    final note = notes[index];
    note.liked = !note.liked;

    final db = await DBHelper.getDb();

    await db.update(
      'notes',
      {'liked': note.liked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [note.id],
    );

    await fetchLocalNotes();

    if (!await NetworkService.hasInternet()) {
      await DBHelper.addToQueue('like', note.toJsonString());
    } else {
      await SyncService.updateLikeInFirebase(note.toMap());
    }
  }


  void deleteNote(Note note) async {
    final db = await DBHelper.getDb();

    await db.delete('notes', where: 'id = ?', whereArgs: [note.id]);

    await fetchLocalNotes();

    if (!await NetworkService.hasInternet()) {
      await DBHelper.addToQueue('delete', note.toJsonString());
    } else {
      await SyncService.deleteNoteFromFirebase(note.toMap());
    }
  }


  Future<void> refreshData() async {
    await SyncService.processQueue();
    await fetchLocalNotes();
  }

  @override
  Widget build(BuildContext context) {
    List<Note> filtered =
        showLikedOnly ? notes.where((n) => n.liked).toList() : notes;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text("Notes", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: Icon(
              showLikedOnly ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                showLikedOnly = !showLikedOnly;
              });
            },
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AddNoteDialog(onSave: addNote),
          );
        },
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              showLikedOnly ? "Liked Notes" : "All Notes",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: refreshData,
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? ListView(
                          children: [
                            SizedBox(height: 300),
                            Center(child: Text("No notes")),
                          ],
                        )
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final note = filtered[i];

                            return NoteCard(
                              note: note,
                              onLike: () {
                                int realIndex = notes.indexOf(note);
                                toggleLike(realIndex);
                              },
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => noteDetailDialog(note),
                                );
                              },
                            );
                          },
                        ),
            ),
          )
        ],
      ),
    );
  }


  Widget noteDetailDialog(Note note) {
    return StatefulBuilder(
      builder: (context, setStateDialog) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        note.liked ? Icons.favorite : Icons.favorite_border,
                        color:
                            note.liked ? AppColors.red : AppColors.grey,
                      ),
                      onPressed: () {
                        int index = notes.indexOf(note);
                        toggleLike(index);
                        setStateDialog(() {});
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () {
                        deleteNote(note);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(note.content),
                SizedBox(height: 12),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    note.date,
                    style: TextStyle(color: AppColors.grey),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}