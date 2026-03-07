import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'book.g.dart';

enum BookStatus { available, borrowed, reserved }

@JsonSerializable()
class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final String? coverUrl;
  final int totalCopies;
  final int availableCopies;
  final BookStatus status;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    this.coverUrl,
    required this.totalCopies,
    required this.availableCopies,
    required this.status,
  });

  factory Book.fromJson(Map<String, dynamic> json) => _$BookFromJson(json);
  Map<String, dynamic> toJson() => _$BookToJson(this);

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? category,
    String? description,
    String? coverUrl,
    int? totalCopies,
    int? availableCopies,
    BookStatus? status,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      status: status ?? this.status,
    );
  }
}
