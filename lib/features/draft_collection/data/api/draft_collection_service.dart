import 'package:alsaqr/features/draft_collection/data/api/draft_collection_consts.dart';
import 'package:flutter/rendering.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class DraftCollectionService {
  final SupabaseClient _supabase;

  DraftCollectionService(this._supabase);

  Future<String> saveDraft(String collectionId, String collectionName) async {
    try {
      final response = await _supabase.rpc(
        DraftCollectionConsts.saveDraft,
        params: {
          'p_draft_collection_id': collectionId,
          'p_collection_name': collectionName,
        },
      );

      return response.toString();
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  Future<String> discardDraft(String collectionId) async {
    try {
      final newDraftId = await _supabase.rpc(
        DraftCollectionConsts.discardDraft,
        params: {'p_draft_collection_id': collectionId},
      );
      return newDraftId.toString();
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }
}
