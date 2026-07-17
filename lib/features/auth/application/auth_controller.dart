import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/validators.dart';
import '../../../shared/providers/core_providers.dart';
import '../data/auth_repository.dart';
import 'auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(dioProvider), ref.watch(secureStorageProvider)),
);

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    Future.microtask(checkSession);
    return const AuthState();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> checkSession() async {
    final result = await _repository.fetchCurrentUser();
    result.when(
      success: (user) => state = state.copyWith(status: AuthStatus.authenticated, user: user),
      failure: (_) => state = state.copyWith(status: AuthStatus.unauthenticated),
    );
  }

  Future<bool> requestOtp(String rawPhone) async {
    final phone = AppValidators.toE164(rawPhone);
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.requestOtp(phone);
    return result.when(
      success: (_) {
        state = state.copyWith(isLoading: false, otpPhone: phone);
        return true;
      },
      failure: (f) {
        state = state.copyWith(isLoading: false, errorMessage: f.message);
        return false;
      },
    );
  }

  Future<bool> verifyOtp(String code) async {
    final phone = state.otpPhone;
    if (phone == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.verifyOtp(phoneE164: phone, code: code);
    return result.when(
      success: (user) {
        state = state.copyWith(isLoading: false, status: AuthStatus.authenticated, user: user);
        return true;
      },
      failure: (f) {
        state = state.copyWith(isLoading: false, errorMessage: f.message);
        return false;
      },
    );
  }

  Future<bool> loginWithEmail({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.loginWithEmail(email: email, password: password);
    return result.when(
      success: (user) {
        state = state.copyWith(isLoading: false, status: AuthStatus.authenticated, user: user);
        return true;
      },
      failure: (f) {
        state = state.copyWith(isLoading: false, errorMessage: f.message);
        return false;
      },
    );
  }

  Future<bool> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String rawPhone,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _repository.registerWithEmail(
      fullName: fullName,
      email: email,
      password: password,
      phoneE164: AppValidators.toE164(rawPhone),
    );
    return result.when(
      success: (user) {
        state = state.copyWith(isLoading: false, status: AuthStatus.authenticated, user: user);
        return true;
      },
      failure: (f) {
        state = state.copyWith(isLoading: false, errorMessage: f.message);
        return false;
      },
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
