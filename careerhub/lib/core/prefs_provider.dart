import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provides the app's single [SharedPreferences] instance.
///
/// This has no default implementation — it must be overridden in
/// `main.dart` with the real instance once `SharedPreferences.getInstance()`
/// has completed, since that call is asynchronous and can't happen inside
/// a provider body itself.
final prefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'prefsProvider must be overridden in main.dart with overrideWithValue '
    'after SharedPreferences.getInstance() has completed.',
  );
});