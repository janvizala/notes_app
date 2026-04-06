import 'package:demo/constants/app_colors.dart';
import 'package:flutter/material.dart';
import '../models/note_model.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onLike;
  final VoidCallback onTap;

  NoteCard({
    required this.note,
    required this.onLike,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, 
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
            )
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    note.date,
                    style:
                        TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),

            IconButton(
              icon: Icon(
                note.liked
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: note.liked ? AppColors.red : AppColors.grey,
              ),
              onPressed: onLike,
            ),
          ],
        ),
      ),
    );
  }
}