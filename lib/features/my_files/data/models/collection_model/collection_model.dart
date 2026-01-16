
import 'package:json_annotation/json_annotation.dart';

part 'collection_model.g.dart';

@JsonSerializable()
class CollectionModel {

  final String id;
  final String name;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  CollectionModel({
    required this.id,
    required this.name,
    this.createdAt,
  });

  factory CollectionModel.fromJson(Map<String, dynamic> json) => _$CollectionModelFromJson(json);

  Map<String, dynamic> toJson() => _$CollectionModelToJson(this);

}