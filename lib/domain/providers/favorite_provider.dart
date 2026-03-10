import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:easylib/data/models/favorite.dart';
import 'package:easylib/data/repositories/favorite_repository.dart';

part 'favorite_provider.g.dart';

@riverpod
FavoriteRepository favoriteRepository(Ref ref) {
  return FavoriteRepository(FirebaseFirestore.instance);
}

@riverpod
Stream<List<Favorite>> favorites(Ref ref, String userId) {
  return ref.watch(favoriteRepositoryProvider).getFavorites(userId);
}

@riverpod
Stream<bool> isFavorite(Ref ref, String userId, String bookId) {
  return ref.watch(favoriteRepositoryProvider).isFavorite(userId, bookId);
}
