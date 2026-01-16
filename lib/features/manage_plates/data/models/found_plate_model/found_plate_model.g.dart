// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'found_plate_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FoundPlateModel _$FoundPlateModelFromJson(Map<String, dynamic> json) =>
    FoundPlateModel(
      id: json['id'] as String,
      plateId: json['plate_id'] as String,
      collectionId: json['collection_id'] as String,
      plateNumber: json['plate_number'] as String,
      matchedAt: json['matched_at'] as String,
      agentPlateId: json['agent_plate_id'] as String?,
      agentName: json['agent_name'] as String?,
      agentType: json['agent_type'] as String?,
      chassisNumber: json['chassis_number'] as String?,
      type: json['type'] as String?,
      locationLat: (json['latitude'] as num?)?.toDouble(),
      locationLong: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$FoundPlateModelToJson(FoundPlateModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plate_id': instance.plateId,
      'collection_id': instance.collectionId,
      'plate_number': instance.plateNumber,
      'matched_at': instance.matchedAt,
      'agent_plate_id': instance.agentPlateId,
      'agent_name': instance.agentName,
      'agent_type': instance.agentType,
      'chassis_number': instance.chassisNumber,
      'type': instance.type,
      'latitude': instance.locationLat,
      'longitude': instance.locationLong,
    };
