import 'package:json_annotation/json_annotation.dart';

part 'found_plate_model.g.dart';

@JsonSerializable()
class FoundPlateModel {
  @JsonKey(name: 'id')
  final String id;
  @JsonKey(name: 'plate_id')
  final String plateId;
  @JsonKey(name: 'collection_id')
  final String collectionId;
  @JsonKey(name: 'plate_number')
  final String plateNumber;
  @JsonKey(name: 'matched_at')
  final String matchedAt;
  @JsonKey(name: 'agent_plate_id')
  final String? agentPlateId;
  @JsonKey(name: 'agent_name')
  final String? agentName;
  @JsonKey(name: 'agent_type')
  final String? agentType;
  @JsonKey(name: 'chassis_number')
  final String? chassisNumber;
  @JsonKey(name: 'type')
  final String? type;
  @JsonKey(name: 'latitude')
  final double? locationLat;
  @JsonKey(name: 'longitude')
  final double? locationLong;

  FoundPlateModel({
    required this.id,
    required this.plateId,
    required this.collectionId,
    required this.plateNumber,
    required this.matchedAt,
    this.agentPlateId,
    this.agentName,
    this.agentType,
    this.chassisNumber,
    this.type,
    this.locationLat,
    this.locationLong,
  });

  factory FoundPlateModel.fromJson(Map<String, dynamic> json) =>
      _$FoundPlateModelFromJson(json);

  Map<String, dynamic> toJson() => _$FoundPlateModelToJson(this);
}
