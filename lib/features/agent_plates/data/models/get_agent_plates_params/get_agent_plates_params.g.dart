// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_agent_plates_params.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetAgentPlatesParams _$GetAgentPlatesParamsFromJson(
  Map<String, dynamic> json,
) => GetAgentPlatesParams(
  page: (json['p_page'] as num).toInt(),
  pageSize: (json['p_page_size'] as num).toInt(),
  checked:
      $enumDecodeNullable(_$AgentPlatesCheckEnumEnumMap, json['p_found']) ??
      AgentPlatesCheckEnum.all,
  agent: json['p_agent_name'] as String?,
  searchQuery: json['p_search'] as String?,
);

Map<String, dynamic> _$GetAgentPlatesParamsToJson(
  GetAgentPlatesParams instance,
) => <String, dynamic>{
  'p_page': instance.page,
  'p_page_size': instance.pageSize,
  'p_found': _$AgentPlatesCheckEnumEnumMap[instance.checked]!,
  'p_agent_name': instance.agent,
  'p_search': instance.searchQuery,
};

const _$AgentPlatesCheckEnumEnumMap = {
  AgentPlatesCheckEnum.all: 'all',
  AgentPlatesCheckEnum.checked: 'checked',
  AgentPlatesCheckEnum.unchecked: 'unchecked',
};
