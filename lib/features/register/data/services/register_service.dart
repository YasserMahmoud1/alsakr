import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/auth_service.dart';
import '../models/register_request_body.dart';

final registerServiceProvider = Provider<RegisterService>((ref) {
  final authService = ref.read(authServiceProvider);
  return RegisterService(authService);
});

class RegisterService {
  final AuthService _authService;

  RegisterService(this._authService);

  Future<AuthResponse> register(RegisterRequestBody registerRequestBody) async {
    return await _authService.signUp(
      email: registerRequestBody.email,
      password: registerRequestBody.password,
      fullName: registerRequestBody.fullName,
    );
  }
}
