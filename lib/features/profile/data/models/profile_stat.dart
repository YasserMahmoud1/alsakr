
import 'package:json_annotation/json_annotation.dart';

part 'profile_stat.g.dart';

@JsonSerializable()
class ProfileStat {

  @JsonKey(name: "found_count")
  final int foundPlates;
  
  ProfileStat({required this.foundPlates});

  factory ProfileStat.fromJson(Map<String, dynamic> json) =>
      _$ProfileStatFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileStatToJson(this);
}