// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_cursors.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatesCursor _$PlatesCursorFromJson(Map<String, dynamic> json) => PlatesCursor(
  createdAt: DateTime.parse(json['created_at'] as String),
  id: json['id'] as String,
);

Map<String, dynamic> _$PlatesCursorToJson(PlatesCursor instance) =>
    <String, dynamic>{
      'created_at': instance.createdAt.toIso8601String(),
      'id': instance.id,
    };

FoundCursor _$FoundCursorFromJson(Map<String, dynamic> json) => FoundCursor(
  matchedAt: DateTime.parse(json['matched_at'] as String),
  id: json['id'] as String,
);

Map<String, dynamic> _$FoundCursorToJson(FoundCursor instance) =>
    <String, dynamic>{
      'matched_at': instance.matchedAt.toIso8601String(),
      'id': instance.id,
    };
