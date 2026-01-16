import 'package:alsaqr/features/draft_collection/data/api/draft_collection_service.dart';
import 'package:alsaqr/features/draft_collection/data/repo/draft_collection_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final draftCollectionRepoProvider = Provider<DraftCollectionRepo>((ref) {
  return DraftCollectionRepo(ref.watch(draftCollectionServiceProvider));
});

final draftCollectionServiceProvider = Provider<DraftCollectionService>((ref) {
  return DraftCollectionService(Supabase.instance.client);
});
