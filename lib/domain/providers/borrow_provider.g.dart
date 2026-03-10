// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'borrow_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

@ProviderFor(borrowRepository)
const borrowRepositoryProvider = BorrowRepositoryProvider._();

final class BorrowRepositoryProvider
    extends
        $FunctionalProvider<
          BorrowRepository,
          BorrowRepository,
          BorrowRepository
        >
    with $Provider<BorrowRepository> {
  const BorrowRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'borrowRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$borrowRepositoryHash();

  @$internal
  @override
  $ProviderElement<BorrowRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BorrowRepository create(Ref ref) {
    return borrowRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BorrowRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BorrowRepository>(value),
    );
  }
}

String _$borrowRepositoryHash() => r'd059db1dd385c16a93e553b7fd70c3fafe903f76';

@ProviderFor(userBorrowHistory)
const userBorrowHistoryProvider = UserBorrowHistoryProvider._();

final class UserBorrowHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BorrowRecord>>,
          List<BorrowRecord>,
          Stream<List<BorrowRecord>>
        >
    with
        $FutureModifier<List<BorrowRecord>>,
        $StreamProvider<List<BorrowRecord>> {
  const UserBorrowHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userBorrowHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userBorrowHistoryHash();

  @$internal
  @override
  $StreamProviderElement<List<BorrowRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BorrowRecord>> create(Ref ref) {
    return userBorrowHistory(ref);
  }
}

String _$userBorrowHistoryHash() => r'4076ed2b18355e859e334986756d45ada804acae';

@ProviderFor(userActiveBorrows)
const userActiveBorrowsProvider = UserActiveBorrowsProvider._();

final class UserActiveBorrowsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BorrowRecord>>,
          List<BorrowRecord>,
          Stream<List<BorrowRecord>>
        >
    with
        $FutureModifier<List<BorrowRecord>>,
        $StreamProvider<List<BorrowRecord>> {
  const UserActiveBorrowsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userActiveBorrowsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userActiveBorrowsHash();

  @$internal
  @override
  $StreamProviderElement<List<BorrowRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BorrowRecord>> create(Ref ref) {
    return userActiveBorrows(ref);
  }
}

String _$userActiveBorrowsHash() => r'b29db86cf4daed1a742f30ccde865f8b06ec321e';

@ProviderFor(allBorrowRecords)
const allBorrowRecordsProvider = AllBorrowRecordsProvider._();

final class AllBorrowRecordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BorrowRecord>>,
          List<BorrowRecord>,
          Stream<List<BorrowRecord>>
        >
    with
        $FutureModifier<List<BorrowRecord>>,
        $StreamProvider<List<BorrowRecord>> {
  const AllBorrowRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allBorrowRecordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allBorrowRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<BorrowRecord>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BorrowRecord>> create(Ref ref) {
    return allBorrowRecords(ref);
  }
}

String _$allBorrowRecordsHash() => r'12cbdcca84eb782a71d6b3b88517f43e4cc2ba76';

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
