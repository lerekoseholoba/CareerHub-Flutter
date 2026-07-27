import 'user.dart';

/// The four possible states of the app's authentication flow.
///
/// Modeled as a sealed class (rather than, say, a nullable User plus a
/// separate loading bool) so that every consumer — the router's redirect
/// logic, the login screen, any auth-gated widget — is forced by the
/// compiler to handle all four cases explicitly via a switch, with no
/// possibility of an unhandled or ambiguous combination of flags.
sealed class AuthState {
  const AuthState();
}

/// The initial state: no token was found in secure storage during the
/// cold-boot check, or the user has explicitly logged out.
final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Emitted only while a login attempt is actively in flight — never
/// emitted during the cold-boot token check, which instead resolves
/// directly to Unauthenticated or Authenticated without passing through
/// this state.
final class Authenticating extends AuthState {
  const Authenticating();
}

/// Emitted once a valid, non-expired token is confirmed to exist — either
/// found in secure storage at cold boot, or just returned by a successful
/// login call.
final class Authenticated extends AuthState {
  final User user;

  const Authenticated({required this.user});
}

/// Emitted when a login attempt fails — bad credentials, an expired/
/// malformed token, or a network error during the login request.
final class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);
}