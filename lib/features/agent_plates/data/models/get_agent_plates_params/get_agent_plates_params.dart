
import 'package:alsaqr/features/agent_plates/data/models/agent_plates_check_enum/agent_plates_check_enum.dart';
import 'package:json_annotation/json_annotation.dart';

part 'get_agent_plates_params.g.dart';

@JsonSerializable()
class GetAgentPlatesParams {

  @JsonKey(name: 'p_page')
  final int page;

  @JsonKey(name: 'p_page_size')
  final int pageSize;

  @JsonKey(name: 'p_found')
  final AgentPlatesCheckEnum checked;

  @JsonKey(name: 'p_agent_name')
  final String? agent;

  @JsonKey(name: 'p_search')
  final String? searchQuery;

  GetAgentPlatesParams({
    required this.page,
    required this.pageSize,
    this.checked = AgentPlatesCheckEnum.all,
    this.agent,
    this.searchQuery,
  });

  factory GetAgentPlatesParams.fromJson(Map<String, dynamic> json) =>
      _$GetAgentPlatesParamsFromJson(json);

  Map<String, dynamic> toJson() => _$GetAgentPlatesParamsToJson(this);
}