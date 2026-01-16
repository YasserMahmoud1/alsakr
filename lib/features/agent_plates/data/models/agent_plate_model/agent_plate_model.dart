import 'package:json_annotation/json_annotation.dart';

part 'agent_plate_model.g.dart';

@JsonSerializable()
class AgentPlate {
  final String id;

  @JsonKey(name: 'plate_number')
  final String plateNumber;
  
  @JsonKey(defaultValue: '')
  final String type;

  @JsonKey(defaultValue: '')
  final String agent;

  @JsonKey(name: 'chassis_number', defaultValue: '')
  final String chassisNumber;

  @JsonKey(name: 'is_checked', defaultValue: false)
  final bool isChecked;

  const AgentPlate({
    required this.id,
    required this.plateNumber,
    required this.type,
    required this.agent,
    required this.chassisNumber,
    required this.isChecked,
  });

  factory AgentPlate.fromJson(Map<String, dynamic> json) =>
      _$AgentPlateFromJson(json);

  Map<String, dynamic> toJson() => _$AgentPlateToJson(this);
}
