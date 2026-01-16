import '../api/draft_collection_service.dart';

class DraftCollectionRepo {
  final DraftCollectionService _draftCollectionService;

  DraftCollectionRepo(this._draftCollectionService);

  Future<String> saveDraft(String collectionId, String collectionName) async {
    return await _draftCollectionService.saveDraft(collectionId, collectionName);
  }

  Future<String> discardDraft(String collectionId) async {
    return await _draftCollectionService.discardDraft(collectionId);
  }
}
