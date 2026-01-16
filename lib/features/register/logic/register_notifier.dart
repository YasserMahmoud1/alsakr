import 'package:alsaqr/features/register/data/models/register_request_body.dart';
import 'package:alsaqr/features/register/data/repos/register_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'register_state.dart';

final registerProvider = NotifierProvider<RegisterNotifier, RegisterState>(
  RegisterNotifier.new,
);

class RegisterNotifier extends Notifier<RegisterState> {
  @override
  RegisterState build() {
    return RegisterState.initial();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final registerRepo = ref.read(registerRepoProvider);
      final response = await registerRepo.register(
        RegisterRequestBody(
          email: email,
          password: password,
          fullName: fullName,
        ),
      );

      if (response.user != null) {
        state = state.copyWith(isLoading: false, isSuccess: true);
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Registration failed: No user returned',
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}
