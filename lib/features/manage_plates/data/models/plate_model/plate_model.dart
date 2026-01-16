import 'package:json_annotation/json_annotation.dart';

part 'plate_model.g.dart';

@JsonSerializable()
class PlateModel {
  @JsonKey(name: 'id')
  final String id;
  @JsonKey(name: 'plate_number')
  final String plateNumber;

  final String? type;
  @JsonKey(name: 'longitude')
  final double locationLong;
  @JsonKey(name: 'latitude')
  final double locationLat;

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isOptimistic;

  PlateModel({
    required this.id,
    required this.plateNumber,
    this.type,
    required this.locationLong,
    required this.locationLat,
    required this.createdAt,
    this.isOptimistic = false,
  });

  PlateModel copyWith({
    String? id,
    String? plateNumber,
    String? type,
    double? locationLong,
    double? locationLat,
    String? createdAt,
    bool? isOptimistic,
  }) {
    return PlateModel(
      id: id ?? this.id,
      plateNumber: plateNumber ?? this.plateNumber,
      type: type ?? this.type,
      locationLong: locationLong ?? this.locationLong,
      locationLat: locationLat ?? this.locationLat,
      createdAt: createdAt ?? this.createdAt,
      isOptimistic: isOptimistic ?? this.isOptimistic,
    );
  }

  factory PlateModel.fromJson(Map<String, dynamic> json) =>
      _$PlateModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlateModelToJson(this);
}
