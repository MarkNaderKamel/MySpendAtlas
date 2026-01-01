import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Keys
const String kThemeMode = 'themeMode';
const String kBaseCurrency = 'baseCurrency';
const String kUseBiometrics = 'useBiometrics';
const String kShowSensitiveData = 'showSensitiveData';

class SettingsService {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Theme
  ThemeMode get themeMode {
    final idx = _prefs.getInt(kThemeMode) ?? ThemeMode.system.index;
    return ThemeMode.values[idx];
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(kThemeMode, mode.index);
  }

  // Currency
  String get baseCurrency => _prefs.getString(kBaseCurrency) ?? 'EGP';
  
  Future<void> setBaseCurrency(String currency) async {
    await _prefs.setString(kBaseCurrency, currency);
  }

  // Language
  // Language / Locale (Unified)
  String get localeCode => _prefs.getString('localeCode') ?? 'en'; 

  Future<void> setLocale(String code) async {
    await _prefs.setString('localeCode', code);
    // Remove old key if exists
    if (_prefs.containsKey('languageCode')) {
      await _prefs.remove('languageCode');
    }
  }

  // Categories
  List<String> get expenseCategories {
    return _prefs.getStringList('expenseCategories') ?? 
           ['Food', 'Transport', 'Utilities', 'Entertainment', 'Health', 'Education', 'Shopping', 'Other'];
  }

  Future<void> setExpenseCategories(List<String> categories) async {
    await _prefs.setStringList('expenseCategories', categories);
  }

  List<String> get incomeCategories {
    return _prefs.getStringList('incomeCategories') ?? 
           ['Salary', 'Freelance', 'Investment', 'Gift', 'Rental', 'Other'];
  }

  Future<void> setIncomeCategories(List<String> categories) async {
    await _prefs.setStringList('incomeCategories', categories);
  }
 
  // Onboarding
  bool get hasSeenOnboarding => _prefs.getBool('hasSeenOnboarding') ?? false;

  Future<void> setHasSeenOnboarding() async {
    await _prefs.setBool('hasSeenOnboarding', true);
  }

  // Biometrics
  bool get useBiometrics => _prefs.getBool(kUseBiometrics) ?? false;
  
  Future<void> setUseBiometrics(bool value) async {
    await _prefs.setBool(kUseBiometrics, value);
  }

  // Locale
  // Locale Accessors (Delegates to centralized logic above)
  // Already defined as localeCode and setLocale above.
}

// Provider
final settingsServiceProvider = Provider<SettingsService>((ref) => SettingsService());

// StateNotifier for Theme to listen to changes
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final service = ref.watch(settingsServiceProvider);
  return ThemeModeNotifier(service);
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SettingsService _service;
  
  ThemeModeNotifier(this._service) : super(_service.themeMode);

  void setMode(ThemeMode mode) {
    state = mode;
    _service.setThemeMode(mode);
  }
}

// StateNotifier for Currency
final currencyProvider = StateNotifierProvider<CurrencyNotifier, String>((ref) {
  final service = ref.watch(settingsServiceProvider);
  return CurrencyNotifier(service);
});

class CurrencyNotifier extends StateNotifier<String> {
  final SettingsService _service;
  
  CurrencyNotifier(this._service) : super(_service.baseCurrency);

  void setCurrency(String currency) {
    state = currency;
    _service.setBaseCurrency(currency);
  }
}

// Category Notifiers
final expenseCategoriesProvider = StateNotifierProvider<CategoryNotifier, List<String>>((ref) {
  final service = ref.watch(settingsServiceProvider);
  return CategoryNotifier(service, isExpense: true);
});

final incomeCategoriesProvider = StateNotifierProvider<CategoryNotifier, List<String>>((ref) {
  final service = ref.watch(settingsServiceProvider);
  return CategoryNotifier(service, isExpense: false);
});

class CategoryNotifier extends StateNotifier<List<String>> {
  final SettingsService _service;
  final bool isExpense;

  CategoryNotifier(this._service, {required this.isExpense}) 
      : super(isExpense ? _service.expenseCategories : _service.incomeCategories);

  void addCategory(String category) {
    if (state.contains(category)) return;
    state = [...state, category];
    _save();
  }

  void removeCategory(String category) {
    state = state.where((c) => c != category).toList();
    _save();
  }

  void _save() {
    if (isExpense) {
      _service.setExpenseCategories(state);
    } else {
      _service.setIncomeCategories(state);
    }
  }
}

// StateNotifier for Locale
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final service = ref.watch(settingsServiceProvider);
  return LocaleNotifier(service);
});

final biometricsEnabledProvider = StateNotifierProvider<BiometricNotifier, bool>((ref) {
  final service = ref.watch(settingsServiceProvider);
  return BiometricNotifier(service);
});

class BiometricNotifier extends StateNotifier<bool> {
  final SettingsService _service;
  BiometricNotifier(this._service) : super(_service.useBiometrics);

  void setEnabled(bool value) {
    state = value;
    _service.setUseBiometrics(value);
  }
}

class LocaleNotifier extends StateNotifier<Locale> {
  final SettingsService _service;
  
  LocaleNotifier(this._service) : super(Locale(_service.localeCode));

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await _service.setLocale(locale.languageCode);
  }
}
