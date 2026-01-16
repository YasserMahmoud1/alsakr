
import 'package:json_annotation/json_annotation.dart';

part 'get_collection_plates_request.g.dart';
@JsonSerializable()
class GetCollectionPlatesRequest {
  @JsonKey(name: 'p_collection_id')
  final String collectionId;

  @JsonKey(name: 'p_limit')
  final int limit;

  @JsonKey(name: 'p_before_created_at')
  final String? beforeCreatedAt;


  GetCollectionPlatesRequest({
    required this.collectionId,
    this.limit = 30,
    this.beforeCreatedAt,
  });

  factory GetCollectionPlatesRequest.fromJson(Map<String, dynamic> json) =>
      _$GetCollectionPlatesRequestFromJson(json);

  Map<String, dynamic> toJson() => _$GetCollectionPlatesRequestToJson(this);
}