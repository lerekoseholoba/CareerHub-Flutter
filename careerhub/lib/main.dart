import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/app_config.dart';
import 'core/isar_provider.dart';
import 'core/prefs_provider.dart';
import 'data/job_cache.dart';
import 'router/app_router.dart';
import 'features/job_applications/data/app_database.dart';

// Placeholder providers: intentionally throw if read without an override,
// so a missing override surfaces immediately and loudly at the read site
// instead of consumers null-checking and silently degrading.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden in main()');
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  );
});

Future<void> main() async {
  // Two different classes of uncaught error need two different hooks:
  // FlutterError.onError catches errors thrown synchronously inside the
  // widget framework itself (build/layout/paint exceptions), while
  // runZonedGuarded's onError catches Dart errors that escape an
  // unmanaged Future/Stream/async call with no try/catch anywhere in the
  // chain — neither hook sees the other kind of error, so both are wired
  // to _reportError here rather than relying on just one.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      _reportError(details.exception, details.stack);
    };

    final directory = await getApplicationDocumentsDirectory();

    // Isar backs the jobs cache; Drift (AppDatabase) backs applications.
    // Independent schemas, opened side by side.
    final isar = await Isar.open(
      [JobCacheSchema],
      directory: directory.path,
    );

    // AppDatabase owns its own connection setup (see _openConnection in
    // app_database.dart — LazyDatabase + NativeDatabase against a file in
    // the app's documents directory), so unlike Isar.open there's no
    // schema list to pass here; @DriftDatabase(tables: [...]) on the
    // AppDatabase class itself is what registers the schema.
    final appDatabase = AppDatabase(openConnection());

    // Single SharedPreferences instance, fed to both prefsProvider (used
    // by existing filter code) and sharedPreferencesProvider (used by the
    // applications feature) so filter state stays consistent regardless
    // of which provider a widget watches.
    final prefs = await SharedPreferences.getInstance();

    runApp(
      // ProviderScope must sit above everything that calls ref.watch or
      // ref.read — including HomeScreen (via the router) and
      // JobDetailScreen, both ConsumerWidgets. Without it, any provider
      // read throws immediately.
      ProviderScope(
        overrides: [
          isarProvider.overrideWithValue(isar),
          prefsProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(appDatabase),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const CareerHubApp(),
      ),
    );
  }, _reportError);
}

/// Central sink for both uncaught-error surfaces wired up in [main]. In
/// development, prints straight to the debug console so whoever is running
/// the app locally sees it immediately — including deliberately-triggered
/// test errors, which should never reach a real crash-reporting backend
/// and pollute it with noise unrelated to any actual user's session. In
/// production, the equivalent call is left commented out rather than
/// wired up, since no crash-reporting SDK (Crashlytics/Sentry) is
/// configured in this project yet — calling an unconfigured SDK here
/// would itself throw, defeating the point of an error handler.
void _reportError(Object error, StackTrace? stackTrace) {
  if (!AppConfig.isProduction) {
    debugPrint('[UNCAUGHT ERROR] $error');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
    return;
  }

  // TODO: FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
}

class CareerHubApp extends ConsumerWidget {
  const CareerHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'CareerHub Jobs',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}