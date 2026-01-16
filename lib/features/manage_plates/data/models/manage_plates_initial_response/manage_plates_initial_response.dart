import 'package:alsaqr/features/manage_plates/data/models/found_plate_model/found_plate_model.dart';
import 'package:alsaqr/features/manage_plates/data/models/page_cursors/page_cursors.dart';
import 'package:alsaqr/features/manage_plates/data/models/plate_model/plate_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'manage_plates_initial_response.g.dart';

@JsonSerializable()
class ManagePlatesInitialResponse {
  final List<PlateModel> plates;
  @JsonKey(name: 'matched', defaultValue: [])
  final List<FoundPlateModel> found;
  @JsonKey(name: 'next')
  final ManagePlatesNextCursors next;

  ManagePlatesInitialResponse({
    required this.plates,
    required this.found,
    required this.next,
  });

  factory ManagePlatesInitialResponse.fromJson(Map<String, dynamic> json) =>
      _$ManagePlatesInitialResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ManagePlatesInitialResponseToJson(this);
}

@JsonSerializable()
class ManagePlatesNextCursors {
  @JsonKey(name: 'plates_before')
  final PlatesCursor? platesBefore;
  @JsonKey(name: 'matched_before')
  final FoundCursor? foundBefore;

  ManagePlatesNextCursors({this.platesBefore, this.foundBefore});

  factory ManagePlatesNextCursors.fromJson(Map<String, dynamic> json) =>
      _$ManagePlatesNextCursorsFromJson(json);

  Map<String, dynamic> toJson() => _$ManagePlatesNextCursorsToJson(this);
}
