import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  // AppDatabase owns its own connection setup (see _openConnection in
  // app_database.dart — LazyDatabase + NativeDatabase against a file in
  // the app's documents directory), so unlike Isar.open there's no
  // schema list to pass here; @DriftDatabase(tables: [...]) on the
  // AppDatabase class itself is what registers the schema.
  final appDatabase = AppDatabase(openConnection());

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(appDatabase),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const CareerHubApp(),
    ),
  );
}

class CareerHubApp extends StatelessWidget {
  const CareerHubApp({super.key});

  @override
  Widget build(BuildContext context) {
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
      routerConfig: appRouter,
    );
  }
}