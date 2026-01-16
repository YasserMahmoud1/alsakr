import 'dart:async';

import 'package:alsaqr/features/my_files/data/models/collection_model/collection_model.dart';
import 'package:alsaqr/features/my_files/logic/my_files_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final myFilesProvider =
    AsyncNotifierProvider<MyFilesNotifier, List<CollectionModel>>(
      MyFilesNotifier.new,
    );

class MyFilesNotifier extends AsyncNotifier<List<CollectionModel>> {
  @override
  FutureOr<List<CollectionModel>> build() {
    return _fetchCollections();
  }

  Future<List<CollectionModel>> _fetchCollections() async {
    final repo = ref.read(myFilesRepoProvider);
    return repo.getUserCollections();
  }

  /// Refreshes the collections list
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchCollections());
  }

  Future<void> exportExcel(String collectionId) async {
    final repo = ref.read(myFilesRepoProvider);
    // We typically don't await this in the UI thread blocking way if it's long,
    // but for now we can wrap it or just call it.
    // If we want to show loading state specifically for export, we might need a separate state or provider.
    // For now, let's just make the call.
    await repo.exportCollectionExcel(collectionId);
  }
}
