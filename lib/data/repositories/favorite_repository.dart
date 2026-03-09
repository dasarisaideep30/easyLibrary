import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/favorite.dart';

class FavoriteRepository {
  final FirebaseFirestore _firestore;

  FavoriteRepository(this._firestore);

  Future<void> addFavorite(Favorite favorite) async {
    await _firestore.collection('favorites').doc(favorite.id).set(favorite.toJson());
  }

  Future<void> removeFavorite(String favoriteId) async {
    await _firestore.collection('favorites').doc(favoriteId).delete();
  }

  Future<void> removeFavoriteByBookId(String userId, String bookId) async {
    final querySnapshot = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .where('bookId', isEqualTo: bookId)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      await querySnapshot.docs.first.reference.delete();
    }
  }

  Stream<List<Favorite>> getFavorites(String userId) {
    return _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Favorite.fromJson(doc.data())).toList());
  }

  Stream<bool> isFavorite(String userId, String bookId) {
    return _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .where('bookId', isEqualTo: bookId)
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }
}
