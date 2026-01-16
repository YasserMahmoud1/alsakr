import 'dart:typed_data';

import 'package:alsaqr/core/services/share_service.dart';
import 'package:alsaqr/features/my_files/data/api/my_files_service.dart';
import 'package:alsaqr/features/my_files/data/models/collection_model/collection_model.dart';

class MyFilesRepo {
  final MyFilesService _service;
  final ShareService _shareService;

  MyFilesRepo(this._service, this._shareService);

  Future<List<CollectionModel>> getUserCollections() async {
    return _service.getUserCollections();
  }

  Future<void> exportCollectionExcel(String collectionId) async {
    final Uint8List bytes = await _service.exportCollectionExcel(collectionId);
    await _shareService.shareFile(bytes: bytes, fileName: 'plates.xlsx');
  }
}
