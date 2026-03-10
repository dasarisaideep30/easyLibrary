import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easylib/core/utils/timestamp_converter.dart';

part 'borrow_record.g.dart';

enum BorrowStatus { borrowed, returned, overdue }

@JsonSerializable()
class BorrowRecord {
  final String id;
  final String bookId;
  final String userId;

  @TimestampConverter()
  final DateTime borrowedAt;

  @TimestampConverter()
  final DateTime dueDate;

  @OptionalTimestampConverter()
  final DateTime? returnedAt;

  final BorrowStatus status;
  final double fineAmount;
  final bool isFinePaid;

  BorrowRecord({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.borrowedAt,
    required this.dueDate,
    this.returnedAt,
    required this.status,
    this.fineAmount = 0.0,
    this.isFinePaid = false,
  });

  factory BorrowRecord.fromJson(Map<String, dynamic> json) => _$BorrowRecordFromJson(json);
  Map<String, dynamic> toJson() => _$BorrowRecordToJson(this);

  BorrowRecord copyWith({
    String? id,
    String? bookId,
    String? userId,
    DateTime? borrowedAt,
    DateTime? dueDate,
    DateTime? returnedAt,
    BorrowStatus? status,
    double? fineAmount,
    bool? isFinePaid,
  }) {
    return BorrowRecord(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      userId: userId ?? this.userId,
      borrowedAt: borrowedAt ?? this.borrowedAt,
      dueDate: dueDate ?? this.dueDate,
      returnedAt: returnedAt ?? this.returnedAt,
      status: status ?? this.status,
      fineAmount: fineAmount ?? this.fineAmount,
      isFinePaid: isFinePaid ?? this.isFinePaid,
    );
  }
}
