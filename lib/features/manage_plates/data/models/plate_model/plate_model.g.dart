// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plate_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlateModel _$PlateModelFromJson(Map<String, dynamic> json) => PlateModel(
  id: json['id'] as String,
  plateNumber: json['plate_number'] as String,
  type: json['type'] as String?,
  locationLong: (json['longitude'] as num).toDouble(),
  locationLat: (json['latitude'] as num).toDouble(),
  createdAt: json['created_at'] as String,
);

Map<String, dynamic> _$PlateModelToJson(PlateModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plate_number': instance.plateNumber,
      'type': instance.type,
      'longitude': instance.locationLong,
      'latitude': instance.locationLat,
      'created_at': instance.createdAt,
    };
