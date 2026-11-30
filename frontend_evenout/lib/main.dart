import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/theme/theme_provider.dart';
import 'core/session/session_reset.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/storage/secure_local_storage.dart';
import 'core/offline/offline_database.dart';
import 'core/offline/sync_service.dart';
import 'features/user/presentation/providers/user_provider.dart';
import 'core/notifications/fcm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Supabase with Secure Storage (pass via --dart-define in production)
  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://your-project.supabase.co',
    ),
    anonKey: const String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'your-supabase-anon-key',
    ),
    authOptions: FlutterAuthClientOptions(
      localStorage: SecureLocalStorage(),
    ),
  );
  
  // Initialize offline SQLite database
  await OfflineDatabase.instance.database;
  
  runApp(
    const ProviderScope(
      child: EvenOutApp(),
    ),
  );
}

class EvenOutApp extends ConsumerStatefulWidget {
  const EvenOutApp({super.key});

  @override
  ConsumerState<EvenOutApp> createState() => _EvenOutAppState();
}

class _EvenOutAppState extends ConsumerState<EvenOutApp> {
  /// Tracks the currently signed-in user so we can detect account switches.
  String? _lastUserId;
  bool _seenInitialAuthEvent = false;

  @override
  Widget build(BuildContext context) {
    // Whenever the authenticated account changes (sign-out, or login as a
    // different user — email OR Google), wipe all cached user-scoped data so
    // the previous account's name / avatar / balances never leak through.
    ref.listen(authStateProvider, (_, next) {
      final newUserId = next.value?.session?.user.id;

      if (!_seenInitialAuthEvent) {
        _seenInitialAuthEvent = true;
        _lastUserId = newUserId;
        if (newUserId != null) {
          final userRepo = ref.read(userRepositoryProvider);
          FcmService.instance.initialize(userRepo);
        }
        return;
      }

      if (newUserId != _lastUserId) {
        clearUserScopedProviders(ref);
        _lastUserId = newUserId;
        if (newUserId != null) {
          final userRepo = ref.read(userRepositoryProvider);
          FcmService.instance.initialize(userRepo);
        }
      }
    });

    // Eagerly instantiate the SyncService so it runs in the background
    ref.listen(syncServiceProvider, (_, __) {});

    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'EvenOut',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}