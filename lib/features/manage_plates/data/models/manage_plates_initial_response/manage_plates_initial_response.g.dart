// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_plates_initial_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManagePlatesInitialResponse _$ManagePlatesInitialResponseFromJson(
  Map<String, dynamic> json,
) => ManagePlatesInitialResponse(
  plates: (json['plates'] as List<dynamic>)
      .map((e) => PlateModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  found:
      (json['matched'] as List<dynamic>?)
          ?.map((e) => FoundPlateModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  next: ManagePlatesNextCursors.fromJson(json['next'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ManagePlatesInitialResponseToJson(
  ManagePlatesInitialResponse instance,
) => <String, dynamic>{
  'plates': instance.plates,
  'matched': instance.found,
  'next': instance.next,
};

ManagePlatesNextCursors _$ManagePlatesNextCursorsFromJson(
  Map<String, dynamic> json,
) => ManagePlatesNextCursors(
  platesBefore: json['plates_before'] == null
      ? null
      : PlatesCursor.fromJson(json['plates_before'] as Map<String, dynamic>),
  foundBefore: json['matched_before'] == null
      ? null
      : FoundCursor.fromJson(json['matched_before'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ManagePlatesNextCursorsToJson(
  ManagePlatesNextCursors instance,
) => <String, dynamic>{
  'plates_before': instance.platesBefore,
  'matched_before': instance.foundBefore,
};
