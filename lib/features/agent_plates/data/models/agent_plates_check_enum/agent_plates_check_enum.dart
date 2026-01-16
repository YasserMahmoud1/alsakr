import 'package:json_annotation/json_annotation.dart';

enum AgentPlatesCheckEnum {
  @JsonValue('all')
  all,

  @JsonValue('checked')
  checked,

  @JsonValue('unchecked')
  unchecked,
}
