import 'package:alsaqr/features/agent_plates/data/models/get_agent_plates_params/get_agent_plates_params.dart';
import 'package:alsaqr/features/agent_plates/data/service/agent_plates_consts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/agent_plate_model/agent_plate_model.dart';
import '../models/agent_model/agent_model.dart';

class AgentPlatesService {
  final SupabaseClient _supabase;

  AgentPlatesService(this._supabase);

  Future<List<AgentPlate>> getAgentPlates({
    required GetAgentPlatesParams params,
  }) async {
    try {
      final data = await _supabase.rpc(
        AgentPlatesConsts.getAgentPlatesRPC,
        params: params.toJson(),
      );

      if (data == null) {
        debugPrint(
          'Received null data from ${AgentPlatesConsts.getAgentPlatesRPC}',
        );
        return [];
      }

      if (data is! List) {
        debugPrint(
          'Unexpected data type from ${AgentPlatesConsts.getAgentPlatesRPC}: ${data.runtimeType}',
        );
        throw Exception('Invalid response format from server');
      }

      return data
          .map((e) {
            try {
              return AgentPlate.fromJson(e as Map<String, dynamic>);
            } catch (e) {
              debugPrint('Failed to parse AgentPlate: $e');
              return null;
            }
          })
          .whereType<AgentPlate>()
          .toList();
    } on PostgrestException catch (e) {
      debugPrint('PostgrestException in getAgentPlates: ${e.message}');
      throw Exception('Database error: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint('Unexpected error in getAgentPlates: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<List<AgentModel>> getUniqueAgents() async {
    try {
      final data = await _supabase.rpc(AgentPlatesConsts.getDistinctAgentsRPC);

      if (data == null) {
        debugPrint(
          'Received null data from ${AgentPlatesConsts.getDistinctAgentsRPC}',
        );
        return [];
      }

      if (data is! List) {
        debugPrint(
          'Unexpected data type from ${AgentPlatesConsts.getDistinctAgentsRPC}: ${data.runtimeType}',
        );
        throw Exception('Invalid response format from server');
      }

      return data
          .map((e) {
            try {
              // Handle both String and Map formats
              if (e is String) {
                // If RPC returns just agent names as strings
                return AgentModel(agent: e);
              } else if (e is Map<String, dynamic>) {
                // If RPC returns objects with agent field
                return AgentModel.fromJson(e);
              } else {
                debugPrint('Unexpected agent data type: ${e.runtimeType}');
                return null;
              }
            } catch (e) {
              debugPrint('Failed to parse AgentModel: $e');
              return null;
            }
          })
          .whereType<AgentModel>()
          .toList();
    } on PostgrestException catch (e) {
      debugPrint('PostgrestException in getUniqueAgents: ${e.message}');
      throw Exception('Database error: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint('Unexpected error in getUniqueAgents: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }
}
