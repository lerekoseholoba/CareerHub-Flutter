/// A minimal, decoded representation of the currently authenticated user.
///
/// This is deliberately not a @freezed or @collection class: it is never
/// read from or written to JSON, and it is never persisted in Isar. It
/// exists purely as the in-memory result of decoding a JWT's payload —
/// the token itself is what gets persisted (in secure storage), not this
/// object. Recreating a User is always just a matter of decoding the
/// token again.
class User {
  final String id;
  final String email;
  final String displayName;

  const User({
    required this.id,
    required this.email,
    required this.displayName,
  });
}