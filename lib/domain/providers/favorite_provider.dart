import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/models/favorite.dart';
import '../../data/repositories/favorite_repository.dart';

part 'favorite_provider.g.dart';

@riverpod
FavoriteRepository favoriteRepository(FavoriteRepositoryRef ref) {
  return FavoriteRepository(FirebaseFirestore.instance);
}

@riverpod
Stream<List<Favorite>> favorites(FavoritesRef ref, String userId) {
  return ref.watch(favoriteRepositoryProvider).getFavorites(userId);
}

@riverpod
Stream<bool> isFavorite(IsFavoriteRef ref, String userId, String bookId) {
  return ref.watch(favoriteRepositoryProvider).isFavorite(userId, bookId);
}
