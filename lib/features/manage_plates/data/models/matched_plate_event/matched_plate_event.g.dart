// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'matched_plate_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchedPlateEvent _$MatchedPlateEventFromJson(Map<String, dynamic> json) =>
    MatchedPlateEvent(
      id: json['id'] as String,
      plateId: json['plate_id'] as String,
      collectionId: json['collection_id'] as String,
      plateNumber: json['plate_number'] as String,
      matchedAt: DateTime.parse(json['matched_at'] as String),
      agentPlateId: json['agent_plate_id'] as String?,
    );

Map<String, dynamic> _$MatchedPlateEventToJson(MatchedPlateEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plate_id': instance.plateId,
      'collection_id': instance.collectionId,
      'plate_number': instance.plateNumber,
      'matched_at': instance.matchedAt.toIso8601String(),
      'agent_plate_id': instance.agentPlateId,
    };
