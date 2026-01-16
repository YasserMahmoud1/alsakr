import 'package:alsaqr/features/manage_plates/data/api/manage_plates_consts.dart';
import 'package:alsaqr/features/manage_plates/data/models/add_plate_request_model/add_plate_request_model.dart';
import 'package:alsaqr/features/manage_plates/data/models/manage_plates_initial_response/manage_plates_initial_response.dart';
import 'package:alsaqr/features/manage_plates/data/models/manage_plates_more_response/manage_plates_more_responses.dart';
import 'package:alsaqr/features/manage_plates/data/models/page_cursors/page_cursors.dart';
import 'package:alsaqr/features/manage_plates/data/models/plate_model/plate_model.dart';
import 'dart:async';
import 'package:alsaqr/features/manage_plates/data/models/matched_plate_event/matched_plate_event.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManagePlatesService {
  final SupabaseClient _supabase;

  ManagePlatesService(this._supabase);

  Future<ManagePlatesInitialResponse> getManagePlatesInitial(
    String collectionId, {
    int limit = 20,
  }) async {
    try {
      final response = await _supabase.rpc(
        ManagePlatesConsts.getManagePlatesInitial,
        params: {'p_collection_id': collectionId, 'p_limit': limit},
      );
      return ManagePlatesInitialResponse.fromJson(response);
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  Future<ManagePlatesMoreResponse> getManagePlatesMore(
    String collectionId,
    PlatesCursor before, {
    int limit = 20,
  }) async {
    try {
      final response = await _supabase.rpc(
        ManagePlatesConsts.getManagePlatesMore,
        params: {
          'p_collection_id': collectionId,
          'p_before_created_at': before.createdAt.toIso8601String(),
          'p_before_id': before.id,
          'p_limit': limit,
        },
      );
      return ManagePlatesMoreResponse.fromJson(response);
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  Future<ManageFoundMoreResponse> getManageFoundMore(
    String collectionId,
    FoundCursor before, {
    int limit = 20,
  }) async {
    try {
      final response = await _supabase.rpc(
        ManagePlatesConsts.getManageFoundMore,
        params: {
          'p_collection_id': collectionId,
          'p_before_matched_at': before.matchedAt.toIso8601String(),
          'p_before_id': before.id,
          'p_limit': limit,
        },
      );
      return ManageFoundMoreResponse.fromJson(response);
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  // Deprecated usage of getPlates can be removed or kept for compatibility

  Future<PlateModel> addPlate(AddPlateRequestModel addPlateRequestModel) async {
    try {
      final response = await _supabase.rpc(
        ManagePlatesConsts.addPlate,
        params: addPlateRequestModel.toJson(),
      );

      return PlateModel.fromJson(response);
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  Future<void> updatePlateNumber(
    String plateId,
    String newPlateNumber,
    double latitude,
    double longitude,
  ) async {
    try {
      await _supabase.rpc(
        'update_plate_number',
        params: {
          'p_plate_id': plateId,
          'p_new_plate_number': newPlateNumber,
          'p_latitude': latitude,
          'p_longitude': longitude,
        },
      );
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  Future<void> updatePlateType(String plateId, String newType) async {
    try {
      await _supabase
          .from('plates')
          .update({'type': newType})
          .eq('id', plateId);
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  Future<void> deletePlate(String plateId) async {
    try {
      await _supabase.rpc(
        ManagePlatesConsts.deletePlate,
        params: {'p_plate_id': plateId},
      );
    } catch (e) {
      debugPrint(e.toString());
      throw e.toString();
    }
  }

  Stream<MatchedPlateEvent> matchedPlatesStream(String collectionId) {
    late RealtimeChannel channel;
    final controller = StreamController<MatchedPlateEvent>();

    channel = _supabase.channel('public:matched_plates:coll_$collectionId');

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public', // specific schema if needed
          table: 'matched_plates',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'collection_id',
            value: collectionId,
          ),
          callback: (payload) {
            if (payload.newRecord.isNotEmpty) {
              try {
                // Ensure the event belongs to this collection (double check)
                if (payload.newRecord['collection_id'] == collectionId) {
                  final event = MatchedPlateEvent.fromJson(payload.newRecord);
                  controller.add(event);
                }
              } catch (e) {
                debugPrint('Realtime parse error: $e');
              }
            }
          },
        )
        .subscribe((status, error) {
          debugPrint('Realtime Status: $status $error');
          if (status == RealtimeSubscribeStatus.closed) {
            controller.close();
          }
        });

    controller.onCancel = () async {
      await _supabase.removeChannel(channel);
      await controller.close();
    };

    return controller.stream;
  }

  Future<Map<String, dynamic>?> getPlateDetails(String plateId) async {
    try {
      final response = await _supabase
          .from('plates')
          .select('id, plate_number, type, latitude, longitude')
          .eq('id', plateId)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint('getPlateDetails error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getAgentDetails(String agentId) async {
    try {
      // Assuming table agent_plates, checking fields
      // agent_plates(id, plate_number, type, agent, chassis_number, added_at)
      final response = await _supabase
          .from('agent_plates')
          .select('id, agent, type, chassis_number')
          .eq('id', agentId)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint('getAgentDetails error: $e');
      return null;
    }
  }
}
