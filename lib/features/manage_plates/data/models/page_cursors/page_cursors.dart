import 'package:json_annotation/json_annotation.dart';

part 'page_cursors.g.dart';

@JsonSerializable()
class PlatesCursor {
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  final String id;

  PlatesCursor({required this.createdAt, required this.id});

  factory PlatesCursor.fromJson(Map<String, dynamic> json) =>
      _$PlatesCursorFromJson(json);
  Map<String, dynamic> toJson() => _$PlatesCursorToJson(this);
}

@JsonSerializable()
class FoundCursor {
  @JsonKey(name: 'matched_at')
  final DateTime matchedAt;
  final String id;

  FoundCursor({required this.matchedAt, required this.id});

  factory FoundCursor.fromJson(Map<String, dynamic> json) =>
      _$FoundCursorFromJson(json);
  Map<String, dynamic> toJson() => _$FoundCursorToJson(this);
}
