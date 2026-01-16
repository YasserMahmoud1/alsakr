import 'package:alsaqr/features/manage_plates/data/models/found_plate_model/found_plate_model.dart';
import 'package:alsaqr/features/manage_plates/data/models/page_cursors/page_cursors.dart';
import 'package:alsaqr/features/manage_plates/data/models/plate_model/plate_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'manage_plates_more_responses.g.dart';

@JsonSerializable()
class ManagePlatesMoreResponse {
  final List<PlateModel> items;
  @JsonKey(name: 'next_before')
  final PlatesCursor? nextBefore;

  ManagePlatesMoreResponse({required this.items, this.nextBefore});

  factory ManagePlatesMoreResponse.fromJson(Map<String, dynamic> json) =>
      _$ManagePlatesMoreResponseFromJson(json);
    
  Map<String, dynamic> toJson() => _$ManagePlatesMoreResponseToJson(this);
}

@JsonSerializable()
class ManageFoundMoreResponse {
  final List<FoundPlateModel> items;
  @JsonKey(name: 'next_before')
  final FoundCursor? nextBefore;

  ManageFoundMoreResponse({required this.items, this.nextBefore});

  factory ManageFoundMoreResponse.fromJson(Map<String, dynamic> json) =>
      _$ManageFoundMoreResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ManageFoundMoreResponseToJson(this);
}
