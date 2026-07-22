import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/api_result.dart';
import '../models/auth.dart';
import '../data/auth_repository.dart';

part 'auth_notifier.g.dart';

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  FutureOr<AuthState> build() async {
    final authRepository = ref.read(authRepositoryProvider);

    final token = await authRepository.readAccessToken();
    if (token == null) {
      return const Unauthenticated();
    }

    if (authRepository.isTokenExpired(token)) {
      final user = await authRepository.tryRefresh();
      return user == null ? const Unauthenticated() : Authenticated(user: user);
    }

    final user = authRepository.decodeUser(token);
    return Authenticated(user: user);
  }

  Future<void> login(String email, String password) async {
    final authRepository = ref.read(authRepositoryProvider);

    state = const AsyncData(Authenticating());

    final result = await authRepository.login(email, password);

    state = switch (result) {
      Success(:final data) => AsyncData(Authenticated(user: data)),
      Failure(:final message) => AsyncData(AuthError(message)),
    };
  }

  Future<void> logout() async {
    final authRepository = ref.read(authRepositoryProvider);

    await authRepository.logout();
    state = const AsyncData(Unauthenticated());
  }
}