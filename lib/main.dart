import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/database_service.dart';
import 'services/seed_data_service.dart';
import 'services/settings_service.dart'; // Added for localeProvider
import 'services/notification_service.dart';
import 'services/biometric_service.dart';
import 'services/recurring_service.dart';
import 'utils/app_theme.dart';
import 'screens/main_screen.dart';
import 'screens/onboarding_screen.dart';

import 'l10n/app_localizations.dart';

import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'services/push_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set System UI Overlay Style (Status Bar Color)
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, // Create transparency
    statusBarIconBrightness: Brightness.dark, // Dark icons for light theme by default
  ));

  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  
  // Initialize Push Notifications
  final pushService = PushNotificationService();
  await pushService.init();
  
  final dbService = DatabaseService();
  await dbService.init();

  final settingsService = SettingsService();
  await settingsService.init();

  final notificationService = NotificationService();
  await notificationService.init();

  // Load localization for background services
  final localeCode = settingsService.localeCode;
  final locale = Locale(localeCode, '');
  final l10n = await AppLocalizations.delegate.load(locale);

  final recurringService = RecurringService();
  await recurringService.checkAndGenerateRecurringItems(l10n);
  
  final seedService = SeedDataService();
  await seedService.seedData();

  final hasSeenOnboarding = settingsService.hasSeenOnboarding;

  runApp(ProviderScope(
    overrides: [
      settingsServiceProvider.overrideWithValue(settingsService),
      notificationServiceProvider.overrideWithValue(notificationService),
    ],
    child: MonApp(hasSeenOnboarding: hasSeenOnboarding),
  ));
}

class MonApp extends ConsumerWidget {
  final bool hasSeenOnboarding;
  const MonApp({super.key, required this.hasSeenOnboarding});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'My Spend Atlas',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      locale: locale,
      supportedLocales: const [
        Locale('en', ''),
        Locale('ar', ''),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      
      home: hasSeenOnboarding ? const BiometricGuard(child: MainScreen()) : const OnboardingScreen(),
    );
  }
}

class BiometricGuard extends ConsumerStatefulWidget {
  final Widget child;
  const BiometricGuard({super.key, required this.child});

  @override
  ConsumerState<BiometricGuard> createState() => _BiometricGuardState();
}

class _BiometricGuardState extends ConsumerState<BiometricGuard> with WidgetsBindingObserver {
  bool _isAuthenticated = false;
  bool _isEmbedding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkBiometrics();
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkBiometrics();
    }
  }

  Future<void> _checkBiometrics() async {
    final enabled = ref.read(settingsServiceProvider).useBiometrics; // Direct read avoiding watch loop
    if (!enabled) {
      if (mounted) setState(() => _isAuthenticated = true);
      return;
    }

    if (_isAuthenticated) return;
    if (_isEmbedding) return;

    _isEmbedding = true;
    final success = await ref.read(biometricServiceProvider).authenticate();
    _isEmbedding = false;

    if (mounted) {
      setState(() => _isAuthenticated = success);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAuthenticated) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('App Locked'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _checkBiometrics,
                child: const Text('Unlock'),
              ),
            ],
          ),
        ),
      );
    }
    return widget.child;
  }
}
