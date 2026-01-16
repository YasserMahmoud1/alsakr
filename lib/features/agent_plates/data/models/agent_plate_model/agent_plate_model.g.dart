// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_plate_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AgentPlate _$AgentPlateFromJson(Map<String, dynamic> json) => AgentPlate(
  id: json['id'] as String,
  plateNumber: json['plate_number'] as String,
  type: json['type'] as String? ?? '',
  agent: json['agent'] as String? ?? '',
  chassisNumber: json['chassis_number'] as String? ?? '',
  isChecked: json['is_checked'] as bool? ?? false,
);

Map<String, dynamic> _$AgentPlateToJson(AgentPlate instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plate_number': instance.plateNumber,
      'type': instance.type,
      'agent': instance.agent,
      'chassis_number': instance.chassisNumber,
      'is_checked': instance.isChecked,
    };
