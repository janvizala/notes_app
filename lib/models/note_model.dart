import 'dart:convert';

class Note {
  String id;
  String title;
  String content;
  String date;
  bool liked;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.liked = false,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "content": content,
      "date": date,
      "liked": liked,
    };
  }

  String toJsonString() => jsonEncode(toMap());

 
  factory Note.fromFirestore(Map<String, dynamic> data, String id) {
    return Note(
      id: id,
      title: data["title"] ?? "",
      content: data["content"] ?? "",
      date: data["date"] ?? "",
      liked: data["liked"] ?? false,
    );
  }

  
  factory Note.fromDb(Map<String, dynamic> data) {
    return Note(
      id: data["id"].toString(),
      title: data["title"] ?? "",
      content: data["content"] ?? "",
      date: data["date"] ?? "",
      liked: (data["liked"] ?? 0) == 1,
    );
  }
}