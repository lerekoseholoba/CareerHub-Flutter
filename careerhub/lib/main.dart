import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  WidgetsFlutterBinding.ensureInitialized();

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

  // Single SharedPreferences instance, fed to both prefsProvider (used by
  // existing filter code) and sharedPreferencesProvider (used by the
  // applications feature) so filter state stays consistent regardless of
  // which provider a widget watches.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    // ProviderScope must sit above everything that calls ref.watch or
    // ref.read — including HomeScreen (via the router) and JobDetailScreen,
    // both ConsumerWidgets. Without it, any provider read throws immediately.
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