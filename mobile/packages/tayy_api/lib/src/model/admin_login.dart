//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_login.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminLogin {
  /// Returns a new [AdminLogin] instance.
  AdminLogin({required this.email, required this.password});

  @JsonKey(name: r'email', required: true, includeIfNull: false)
  final String email;

  @JsonKey(name: r'password', required: true, includeIfNull: false)
  final String password;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminLogin && other.email == email && other.password == password;

  @override
  int get hashCode => email.hashCode + password.hashCode;

  factory AdminLogin.fromJson(Map<String, dynamic> json) =>
      _$AdminLoginFromJson(json);

  Map<String, dynamic> toJson() => _$AdminLoginToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
