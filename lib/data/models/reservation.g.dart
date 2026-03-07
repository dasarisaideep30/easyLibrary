// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reservation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Reservation _$ReservationFromJson(Map<String, dynamic> json) => Reservation(
  id: json['id'] as String,
  bookId: json['bookId'] as String,
  userId: json['userId'] as String,
  reservedAt: const TimestampConverter().fromJson(
    json['reservedAt'] as Timestamp,
  ),
  status: $enumDecode(_$ReservationStatusEnumMap, json['status']),
  expiryAt: const TimestampConverter().fromJson(json['expiryAt'] as Timestamp),
);

Map<String, dynamic> _$ReservationToJson(Reservation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'bookId': instance.bookId,
      'userId': instance.userId,
      'reservedAt': const TimestampConverter().toJson(instance.reservedAt),
      'status': _$ReservationStatusEnumMap[instance.status]!,
      'expiryAt': const TimestampConverter().toJson(instance.expiryAt),
    };

const _$ReservationStatusEnumMap = {
  ReservationStatus.active: 'active',
  ReservationStatus.fulfilled: 'fulfilled',
  ReservationStatus.cancelled: 'cancelled',
};
