// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_plate_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddPlateRequestModel _$AddPlateRequestModelFromJson(
  Map<String, dynamic> json,
) => AddPlateRequestModel(
  plateNumber: json['p_plate_number'] as String,
  collectionId: json['p_collection_id'] as String,
  longitude: (json['p_longitude'] as num).toDouble(),
  latitude: (json['p_latitude'] as num).toDouble(),
);

Map<String, dynamic> _$AddPlateRequestModelToJson(
  AddPlateRequestModel instance,
) => <String, dynamic>{
  'p_plate_number': instance.plateNumber,
  'p_collection_id': instance.collectionId,
  'p_longitude': instance.longitude,
  'p_latitude': instance.latitude,
};
