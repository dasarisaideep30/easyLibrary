// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'borrow_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BorrowRecord _$BorrowRecordFromJson(Map<String, dynamic> json) => BorrowRecord(
  id: json['id'] as String,
  bookId: json['bookId'] as String,
  userId: json['userId'] as String,
  borrowedAt: const TimestampConverter().fromJson(
    json['borrowedAt'] as Timestamp,
  ),
  dueDate: const TimestampConverter().fromJson(json['dueDate'] as Timestamp),
  returnedAt: const OptionalTimestampConverter().fromJson(
    json['returnedAt'] as Timestamp?,
  ),
  status: $enumDecode(_$BorrowStatusEnumMap, json['status']),
  fineAmount: (json['fineAmount'] as num?)?.toDouble() ?? 0.0,
  isFinePaid: json['isFinePaid'] as bool? ?? false,
);

Map<String, dynamic> _$BorrowRecordToJson(
  BorrowRecord instance,
) => <String, dynamic>{
  'id': instance.id,
  'bookId': instance.bookId,
  'userId': instance.userId,
  'borrowedAt': const TimestampConverter().toJson(instance.borrowedAt),
  'dueDate': const TimestampConverter().toJson(instance.dueDate),
  'returnedAt': const OptionalTimestampConverter().toJson(instance.returnedAt),
  'status': _$BorrowStatusEnumMap[instance.status]!,
  'fineAmount': instance.fineAmount,
  'isFinePaid': instance.isFinePaid,
};

const _$BorrowStatusEnumMap = {
  BorrowStatus.borrowed: 'borrowed',
  BorrowStatus.returned: 'returned',
  BorrowStatus.overdue: 'overdue',
};
