// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_collection_plates_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetCollectionPlatesRequest _$GetCollectionPlatesRequestFromJson(
  Map<String, dynamic> json,
) => GetCollectionPlatesRequest(
  collectionId: json['p_collection_id'] as String,
  limit: (json['p_limit'] as num?)?.toInt() ?? 30,
  beforeCreatedAt: json['p_before_created_at'] as String?,
);

Map<String, dynamic> _$GetCollectionPlatesRequestToJson(
  GetCollectionPlatesRequest instance,
) => <String, dynamic>{
  'p_collection_id': instance.collectionId,
  'p_limit': instance.limit,
  'p_before_created_at': instance.beforeCreatedAt,
};
