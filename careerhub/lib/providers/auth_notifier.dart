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
      final refreshResult = await authRepository.tryRefresh();
      return switch (refreshResult) {
        Success(data: final user) => Authenticated(user: user),
        Failure() => const Unauthenticated(),
      };
    }

    final user = authRepository.decodeUser(token);
    return Authenticated(user: user);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncData(Authenticating());

    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.login(email, password);

    switch (result) {
      case Success(data: final data):
        state = AsyncData(Authenticated(user: data));
      case Failure(message: final message):
        state = AsyncData(AuthError(message));
    }
  }

  Future<void> logout() async {
    final authRepository = ref.read(authRepositoryProvider);
    await authRepository.logout();
    state = const AsyncData(Unauthenticated());
  }
}