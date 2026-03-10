import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easylib/domain/repositories/reservation_repository.dart';
import '../models/reservation.dart';

class FirebaseReservationRepository implements ReservationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<Reservation>> getReservations(String userId) {
    return _firestore.collection('reservations')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Reservation.fromJson(doc.data())).toList());
  }

  @override
  Stream<List<Reservation>> getAllReservations() {
    return _firestore.collection('reservations')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Reservation.fromJson(doc.data())).toList());
  }

  @override
  Future<void> createReservation(Reservation reservation) {
    return _firestore.collection('reservations').doc(reservation.id).set(reservation.toJson());
  }

  @override
  Future<void> updateReservationStatus(String id, ReservationStatus status) {
    return _firestore.collection('reservations').doc(id).update({'status': status.name});
  }

  @override
  Future<void> deleteReservation(String id) {
    return _firestore.collection('reservations').doc(id).delete();
  }
}
