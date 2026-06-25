import 'category.dart';

class Note {
  final int id;
  final int categoryId;
  final String title;
  final String content;
  final String? createdAt;
  final Category? category;

  Note({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.content,
    this.createdAt,
    this.category,
  });

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'],
        categoryId: json['category_id'],
        title: json['title'],
        content: json['content'],
        createdAt: json['created_at'],
        category: json['category'] != null
            ? Category.fromJson(json['category'])
            : null,
      );
}