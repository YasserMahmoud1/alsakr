import 'package:json_annotation/json_annotation.dart';

part 'matched_plate_event.g.dart';

@JsonSerializable()
class MatchedPlateEvent {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'plate_id')
  final String plateId;

  @JsonKey(name: 'collection_id')
  final String collectionId;

  @JsonKey(name: 'plate_number')
  final String plateNumber;

  @JsonKey(name: 'matched_at')
  final DateTime matchedAt;

  @JsonKey(name: 'agent_plate_id')
  final String? agentPlateId;

  MatchedPlateEvent({
    required this.id,
    required this.plateId,
    required this.collectionId,
    required this.plateNumber,
    required this.matchedAt,
    this.agentPlateId,
  });

  factory MatchedPlateEvent.fromJson(Map<String, dynamic> json) =>
      _$MatchedPlateEventFromJson(json);

  Map<String, dynamic> toJson() => _$MatchedPlateEventToJson(this);
}
