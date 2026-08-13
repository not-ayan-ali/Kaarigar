import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:handymatch/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/theme_service.dart';
import 'services/locale_service.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/worker/worker_profile_screen.dart';
import 'widgets/app_shell.dart';
import 'constants/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await ThemeService.instance.init();
    await LocaleService.instance.init();
  } catch (e) {
    runApp(_FatalErrorWidget(
      message: 'App initialization failed: $e',
    ));
    return;
  }
  runApp(const KaarigarApp());
}

class _FatalErrorWidget extends StatelessWidget {
  final String message;
  const _FatalErrorWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 56, color: AppColors.error),
                const SizedBox(height: 16),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KaarigarApp extends StatefulWidget {
  const KaarigarApp({super.key});

  @override
  State<KaarigarApp> createState() => _KaarigarAppState();
}

class _KaarigarAppState extends State<KaarigarApp> {
  @override
  void initState() {
    super.initState();
    ThemeService.instance.addListener(_onThemeChanged);
    LocaleService.instance.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    ThemeService.instance.removeListener(_onThemeChanged);
    LocaleService.instance.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onThemeChanged() {
    setState(() {});
  }

  void _onLocaleChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kaarigar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeService.instance.themeMode,
      locale: LocaleService.instance.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English
        Locale('ur', ''), // Urdu
      ],
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  int _retryKey = 0;
  bool? _showOnboarding;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasSeen = prefs.getBool('hasSeenOnboarding') ?? false;
      if (mounted) {
        setState(() => _showOnboarding = !hasSeen);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _showOnboarding = false);
      }
    }
  }

  void _onOnboardingComplete() {
    setState(() => _showOnboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Loading...',
                  style: TextStyle(color: context.onSurfaceVariant)),
            ],
          ),
        ),
      );
    }
    if (_showOnboarding!) {
      return OnboardingScreen(onComplete: _onOnboardingComplete);
    }
    return StreamBuilder(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Loading...',
                      style: TextStyle(color: context.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }
        final user = snapshot.data;
        if (user == null) return const WelcomeScreen();

        return FutureBuilder<String?>(
          key: ValueKey('role_$_retryKey'),
          future: _firestoreService.getUserRole(user.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text('Loading your profile...',
                          style: TextStyle(color: context.onSurfaceVariant)),
                    ],
                  ),
                ),
              );
            }
            if (roleSnapshot.hasError) {
              return _ErrorRetry(
                message: 'Could not load your profile. Check your connection.',
                onRetry: () => setState(() => _retryKey++),
              );
            }
            final role = roleSnapshot.data;
            if (role == 'customer') {
              return AppShell(role: 'customer', uid: user.uid);
            } else if (role == 'worker') {
              return FutureBuilder<bool>(
                key: ValueKey('profile_$_retryKey'),
                future: _firestoreService.hasWorkerProfile(user.uid),
                builder: (context, profileSnapshot) {
                  if (profileSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return Scaffold(
                      body: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text('Checking profile...',
                                style: TextStyle(
                                    color: context.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    );
                  }
                  if (profileSnapshot.hasError) {
                    return _ErrorRetry(
                      message:
                          'Could not load your profile. Check your connection.',
                      onRetry: () => setState(() => _retryKey++),
                    );
                  }
                  final hasProfile = profileSnapshot.data ?? false;
                  if (hasProfile) {
                    return AppShell(role: 'worker', uid: user.uid);
                  }
                  return WorkerProfileScreen(uid: user.uid);
                },
              );
            }
            // Role not found yet (race condition right after auth — the Firestore
            // user doc may still be created by AuthScreen). Show loading spinner
            // instead of an error screen to avoid a broken-looking flash.
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text('Loading your profile...',
                        style: TextStyle(
                            color: context.onSurfaceVariant)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorRetry({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, size: 56, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                icon: const Icon(Icons.refresh),
                onPressed: onRetry,
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
