import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/db_helper.dart';

class SyncService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> processQueue() async {
    final queue = await DBHelper.getPendingQueue();
    print("📦 Pending Queue: ${queue.length}");

    for (var item in queue) {
      try {
        final id = item["id"];
        final action = item["action"];
        final data =jsonDecode(item["data"]); 

        if (action == "add_note") {
          await addNoteToFirebase(data);
        } else if (action == "like") {
          await updateLikeInFirebase(data);
        } else if (action == "delete") {
          await deleteNoteFromFirebase(data);
        }

        await DBHelper.markSynced(id);
        print("✅ Synced: $action");
      } catch (e) {
        print("❌ Failed: ${item["action"]} -> $e");
        await DBHelper.markFailed(item["id"]);
      }
    }
  }

  static Future<void> addNoteToFirebase(Map data) async {
    final docId = data["id"];
    await _firestore.collection("notes").doc(docId).set({
      ...data,
      "liked": data["liked"] ?? false,
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> updateLikeInFirebase(Map data) async {
    final docId = data["id"];
    await _firestore.collection("notes").doc(docId).update({
      "liked": data["liked"],
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteNoteFromFirebase(Map data) async {
    final docId = data["id"];
    await _firestore.collection("notes").doc(docId).delete();
  }
}