// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(favoriteRepository)
const favoriteRepositoryProvider = FavoriteRepositoryProvider._();

final class FavoriteRepositoryProvider
    extends
        $FunctionalProvider<
          FavoriteRepository,
          FavoriteRepository,
          FavoriteRepository
        >
    with $Provider<FavoriteRepository> {
  const FavoriteRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteRepositoryHash();

  @$internal
  @override
  $ProviderElement<FavoriteRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FavoriteRepository create(Ref ref) {
    return favoriteRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FavoriteRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FavoriteRepository>(value),
    );
  }
}

String _$favoriteRepositoryHash() =>
    r'e83d189a1724d493aa15940ec643616f8d2cfeae';

@ProviderFor(favorites)
const favoritesProvider = FavoritesFamily._();

final class FavoritesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Favorite>>,
          List<Favorite>,
          Stream<List<Favorite>>
        >
    with $FutureModifier<List<Favorite>>, $StreamProvider<List<Favorite>> {
  const FavoritesProvider._({
    required FavoritesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'favoritesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$favoritesHash();

  @override
  String toString() {
    return r'favoritesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Favorite>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Favorite>> create(Ref ref) {
    final argument = this.argument as String;
    return favorites(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FavoritesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$favoritesHash() => r'3f5c0f6b555fec77bd81071610e20f8d7e3c8c26';

final class FavoritesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Favorite>>, String> {
  const FavoritesFamily._()
    : super(
        retry: null,
        name: r'favoritesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FavoritesProvider call(String userId) =>
      FavoritesProvider._(argument: userId, from: this);

  @override
  String toString() => r'favoritesProvider';
}

@ProviderFor(isFavorite)
const isFavoriteProvider = IsFavoriteFamily._();

final class IsFavoriteProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  const IsFavoriteProvider._({
    required IsFavoriteFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'isFavoriteProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isFavoriteHash();

  @override
  String toString() {
    return r'isFavoriteProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    final argument = this.argument as (String, String);
    return isFavorite(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is IsFavoriteProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isFavoriteHash() => r'e034c7de1b899db4b9740ecf6c49c6414bff24f6';

final class IsFavoriteFamily extends $Family
    with $FunctionalFamilyOverride<Stream<bool>, (String, String)> {
  const IsFavoriteFamily._()
    : super(
        retry: null,
        name: r'isFavoriteProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  IsFavoriteProvider call(String userId, String bookId) =>
      IsFavoriteProvider._(argument: (userId, bookId), from: this);

  @override
  String toString() => r'isFavoriteProvider';
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
