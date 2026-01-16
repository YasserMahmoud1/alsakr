import 'package:alsaqr/features/agent_plates/data/models/agent_model/agent_model.dart';
import 'package:alsaqr/features/agent_plates/data/models/agent_plate_model/agent_plate_model.dart';
import 'package:alsaqr/features/agent_plates/data/models/get_agent_plates_params/get_agent_plates_params.dart';
import 'package:alsaqr/features/agent_plates/data/service/agent_plates_service.dart';

class AgentPlatesRepo {
  final AgentPlatesService _agentPlatesService;

  AgentPlatesRepo(this._agentPlatesService);

  Future<List<AgentPlate>> getAgentPlates({
    required GetAgentPlatesParams params,
  }) async {
    return await _agentPlatesService.getAgentPlates(params: params);
  }

  Future<List<AgentModel>> getUniqueAgents() async {
    return await _agentPlatesService.getUniqueAgents();
  }
}
