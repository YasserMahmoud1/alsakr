import 'package:json_annotation/json_annotation.dart';

part 'register_request_body.g.dart';

@JsonSerializable()
class RegisterRequestBody {
  final String email;
  final String password;
  @JsonKey(name: 'full_name')
  final String fullName;

  RegisterRequestBody({
    required this.email,
    required this.password,
    required this.fullName,
  });

  Map<String, dynamic> toJson() => _$RegisterRequestBodyToJson(this);

  factory RegisterRequestBody.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestBodyFromJson(json);
}
