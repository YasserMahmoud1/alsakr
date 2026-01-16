import 'dart:async';
import 'package:alsaqr/features/draft_collection/logic/draft_collection_providers.dart';
import 'package:alsaqr/features/manage_plates/logic/manage_plates_providers.dart';
import 'package:alsaqr/features/my_files/logic/my_files_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

import 'package:alsaqr/core/shared_prefs/shared_prefs_provider.dart';
import 'package:alsaqr/core/services/auth_service.dart';

final draftCollectionProvider =
    AsyncNotifierProvider<DraftCollectionNotifier, void>(
      DraftCollectionNotifier.new,
    );

class DraftCollectionNotifier extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> saveDraft(String collectionId, String collectionName) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(draftCollectionRepoProvider);
      final newDraftId = await repo.saveDraft(collectionId, collectionName);
      ref.read(managePlatesProvider.notifier).clearPlates(newDraftId);

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString('draft_collection_id', newDraftId);

      // CRITICAL: Invalidate authServiceProvider to force rebuild with new ID
      ref.invalidate(authServiceProvider);

      // Refresh the my files list to show the newly saved collection
      ref.read(myFilesProvider.notifier).refresh();
    });
  }

  Future<void> discardDraft(String collectionId) async {
    debugPrint(
      'DraftCollection: discardDraft START - collectionId: $collectionId',
    );

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(draftCollectionRepoProvider);

      debugPrint('DraftCollection: discardDraft - calling RPC');
      final newDraftId = await repo.discardDraft(collectionId);

      debugPrint(
        'DraftCollection: discardDraft - received new draft ID: $newDraftId',
      );

      // Clear plates and update to new collection ID
      ref.read(managePlatesProvider.notifier).clearPlates(newDraftId);

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString('draft_collection_id', newDraftId);

      // CRITICAL: Invalidate authServiceProvider to force rebuild with new ID
      ref.invalidate(authServiceProvider);

      debugPrint(
        'DraftCollection: discardDraft COMPLETE - new draft ID saved: $newDraftId',
      );

      // Clear local list start fresh
    });
  }
}
