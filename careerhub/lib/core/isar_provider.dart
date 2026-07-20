import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

/// Provides the app's single opened [Isar] instance.
///
/// This has no default implementation — it must be overridden in
/// `main.dart` with the real instance once `Isar.open()` has completed,
/// since opening Isar is asynchronous and can't happen inside a provider
/// body itself.
final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError(
    'isarProvider must be overridden in main.dart with overrideWithValue '
    'after Isar.open() has completed.',
  );
});