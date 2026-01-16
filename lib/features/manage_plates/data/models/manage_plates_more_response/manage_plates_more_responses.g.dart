// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_plates_more_responses.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManagePlatesMoreResponse _$ManagePlatesMoreResponseFromJson(
  Map<String, dynamic> json,
) => ManagePlatesMoreResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => PlateModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextBefore: json['next_before'] == null
      ? null
      : PlatesCursor.fromJson(json['next_before'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ManagePlatesMoreResponseToJson(
  ManagePlatesMoreResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_before': instance.nextBefore,
};

ManageFoundMoreResponse _$ManageFoundMoreResponseFromJson(
  Map<String, dynamic> json,
) => ManageFoundMoreResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => FoundPlateModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextBefore: json['next_before'] == null
      ? null
      : FoundCursor.fromJson(json['next_before'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ManageFoundMoreResponseToJson(
  ManageFoundMoreResponse instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_before': instance.nextBefore,
};
