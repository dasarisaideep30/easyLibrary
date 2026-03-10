import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:easylib/data/models/reservation.dart';
import 'package:easylib/data/repositories/firebase_reservation_repository.dart';
import 'package:easylib/domain/repositories/reservation_repository.dart';
import 'auth_provider.dart';

part 'reservation_provider.g.dart';

@riverpod
ReservationRepository reservationRepository(Ref ref) {
  return FirebaseReservationRepository();
}

@riverpod
Stream<List<Reservation>> userReservations(Ref ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(reservationRepositoryProvider).getReservations(user.uid);
}

@riverpod
Stream<List<Reservation>> allReservations(Ref ref) {
  return ref.watch(reservationRepositoryProvider).getAllReservations();
}
