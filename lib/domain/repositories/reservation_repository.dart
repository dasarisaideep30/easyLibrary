import 'package:easylib/data/models/reservation.dart';

abstract class ReservationRepository {
  Stream<List<Reservation>> getReservations(String userId);
  Stream<List<Reservation>> getAllReservations();
  Future<void> createReservation(Reservation reservation);
  Future<void> updateReservationStatus(String id, ReservationStatus status);
  Future<void> deleteReservation(String id);
}
