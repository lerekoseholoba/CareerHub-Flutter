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

  // login() and logout() unchanged
}