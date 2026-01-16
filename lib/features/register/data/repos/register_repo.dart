import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/register_request_body.dart';
import '../services/register_service.dart';

final registerRepoProvider = Provider<RegisterRepo>((ref) {
  final registerService = ref.read(registerServiceProvider);
  return RegisterRepo(registerService);
});

class RegisterRepo {
  final RegisterService _registerService;

  RegisterRepo(this._registerService);

  Future<AuthResponse> register(RegisterRequestBody registerRequestBody) async {
    return await _registerService.register(registerRequestBody);
  }
}
