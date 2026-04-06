import 'package:flutter/material.dart';

class AddNoteDialog extends StatefulWidget {
  final Function(String, String) onSave;

  AddNoteDialog({required this.onSave});

  @override
  State<AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<AddNoteDialog> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      title: Text("Add Note"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleController,
            decoration: InputDecoration(hintText: "Title"),
          ),
          SizedBox(height: 10),
          TextField(
            controller: contentController,
            decoration: InputDecoration(hintText: "Content"),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(
              titleController.text,
              contentController.text,
            );
            Navigator.pop(context);
          },
          child: Text("Save"),
        )
      ],
    );
  }
}