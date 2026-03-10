import 'package:json_annotation/json_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easylib/core/utils/timestamp_converter.dart';

part 'reservation.g.dart';

enum ReservationStatus { active, fulfilled, cancelled }

@JsonSerializable()
class Reservation {
  final String id;
  final String bookId;
  final String userId;
  
  @TimestampConverter()
  final DateTime reservedAt;
  
  final ReservationStatus status;
  
  @TimestampConverter()
  final DateTime expiryAt;

  Reservation({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.reservedAt,
    required this.status,
    required this.expiryAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => _$ReservationFromJson(json);
  Map<String, dynamic> toJson() => _$ReservationToJson(this);

  Reservation copyWith({
    String? id,
    String? bookId,
    String? userId,
    DateTime? reservedAt,
    ReservationStatus? status,
    DateTime? expiryAt,
  }) {
    return Reservation(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      userId: userId ?? this.userId,
      reservedAt: reservedAt ?? this.reservedAt,
      status: status ?? this.status,
      expiryAt: expiryAt ?? this.expiryAt,
    );
  }
}
