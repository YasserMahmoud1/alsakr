
import 'package:json_annotation/json_annotation.dart';

part 'add_plate_request_model.g.dart';

@JsonSerializable()
class AddPlateRequestModel {
  @JsonKey(name: 'p_plate_number')
  final String plateNumber;
  @JsonKey(name: 'p_collection_id')
  final String collectionId;
  @JsonKey(name: 'p_longitude')
  final double longitude;
  @JsonKey(name: 'p_latitude')
  final double latitude;

  AddPlateRequestModel({
    required this.plateNumber,
    required this.collectionId,
    required this.longitude,
    required this.latitude,
  });

  factory AddPlateRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AddPlateRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddPlateRequestModelToJson(this);
}