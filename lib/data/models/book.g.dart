// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Book _$BookFromJson(Map<String, dynamic> json) => Book(
  id: json['id'] as String,
  title: json['title'] as String,
  author: json['author'] as String,
  category: json['category'] as String,
  description: json['description'] as String,
  coverUrl: json['coverUrl'] as String?,
  totalCopies: (json['totalCopies'] as num).toInt(),
  availableCopies: (json['availableCopies'] as num).toInt(),
  status: $enumDecode(_$BookStatusEnumMap, json['status']),
);

Map<String, dynamic> _$BookToJson(Book instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'author': instance.author,
  'category': instance.category,
  'description': instance.description,
  'coverUrl': instance.coverUrl,
  'totalCopies': instance.totalCopies,
  'availableCopies': instance.availableCopies,
  'status': _$BookStatusEnumMap[instance.status]!,
};

const _$BookStatusEnumMap = {
  BookStatus.available: 'available',
  BookStatus.borrowed: 'borrowed',
  BookStatus.reserved: 'reserved',
};
