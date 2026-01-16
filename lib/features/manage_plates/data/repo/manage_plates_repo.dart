import 'package:alsaqr/features/manage_plates/data/api/manage_plates_service.dart';
import 'package:alsaqr/features/manage_plates/data/models/add_plate_request_model/add_plate_request_model.dart';
import 'package:alsaqr/features/manage_plates/data/models/matched_plate_event/matched_plate_event.dart';
import 'package:alsaqr/features/manage_plates/data/models/plate_model/plate_model.dart';

import 'package:alsaqr/features/manage_plates/data/models/manage_plates_initial_response/manage_plates_initial_response.dart';
import 'package:alsaqr/features/manage_plates/data/models/manage_plates_more_response/manage_plates_more_responses.dart';
import 'package:alsaqr/features/manage_plates/data/models/page_cursors/page_cursors.dart';

class ManagePlatesRepo {
  final ManagePlatesService _service;

  ManagePlatesRepo(this._service);

  Future<ManagePlatesInitialResponse> getManagePlatesInitial(
    String collectionId, {
    int limit = 20,
  }) async {
    return await _service.getManagePlatesInitial(collectionId, limit: limit);
  }

  Future<ManagePlatesMoreResponse> getManagePlatesMore(
    String collectionId,
    PlatesCursor before, {
    int limit = 20,
  }) async {
    return await _service.getManagePlatesMore(
      collectionId,
      before,
      limit: limit,
    );
  }

  Future<ManageFoundMoreResponse> getManageFoundMore(
    String collectionId,
    FoundCursor before, {
    int limit = 20,
  }) async {
    return await _service.getManageFoundMore(
      collectionId,
      before,
      limit: limit,
    );
  }

  Future<PlateModel> addPlate(AddPlateRequestModel addPlateRequestModel) async {
    return await _service.addPlate(addPlateRequestModel);
  }

  Future<void> updatePlateNumber(
    String plateId,
    String newPlateNumber,
    double latitude,
    double longitude,
  ) async {
    await _service.updatePlateNumber(
      plateId,
      newPlateNumber,
      latitude,
      longitude,
    );
  }

  Future<void> updatePlateType(String plateId, String newType) async {
    await _service.updatePlateType(plateId, newType);
  }

  Future<void> deletePlate(String plateId) async {
    await _service.deletePlate(plateId);
  }

  Stream<MatchedPlateEvent> matchedPlatesStream(String collectionId) {
    return _service.matchedPlatesStream(collectionId);
  }

  Future<Map<String, dynamic>?> getPlateDetails(String plateId) async {
    return await _service.getPlateDetails(plateId);
  }

  Future<Map<String, dynamic>?> getAgentDetails(String agentId) async {
    return await _service.getAgentDetails(agentId);
  }
}
