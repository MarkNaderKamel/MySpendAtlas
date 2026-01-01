import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Currency conversion service that fetches exchange rates and converts amounts to EGP
class CurrencyService {
  static const String _baseUrl = 'https://api.exchangerate-api.com/v4/latest';
  static const String _cacheKey = 'exchange_rates_cache';
  static const String _cacheTimeKey = 'exchange_rates_cache_time';
  static const Duration _cacheValidDuration = Duration(hours: 6);
  
  Map<String, double> _rates = {};
  DateTime? _lastFetched;
  
  /// Get the exchange rate map
  Map<String, double> get rates => _rates;
  
  /// Initialize the service by loading cached rates or fetching new ones
  Future<void> init() async {
    await _loadCachedRates();
    if (_shouldRefreshRates()) {
      await refreshRates();
    }
  }
  
  /// Load cached exchange rates from SharedPreferences
  Future<void> _loadCachedRates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedRates = prefs.getString(_cacheKey);
      final cacheTime = prefs.getInt(_cacheTimeKey);
      
      if (cachedRates != null && cacheTime != null) {
        _rates = Map<String, double>.from(json.decode(cachedRates));
        _lastFetched = DateTime.fromMillisecondsSinceEpoch(cacheTime);
      }
    } catch (e) {
      debugPrint('Error loading cached rates: $e');
    }
  }
  
  /// Check if rates should be refreshed
  bool _shouldRefreshRates() {
    if (_lastFetched == null || _rates.isEmpty) return true;
    return DateTime.now().difference(_lastFetched!) > _cacheValidDuration;
  }
  
  /// Refresh exchange rates from API
  Future<bool> refreshRates() async {
    try {
      // Fetch rates with EGP as base for direct conversion
      final response = await http.get(Uri.parse('$_baseUrl/EGP'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final Map<String, dynamic> ratesData = data['rates'];
        
        // Store inverted rates (how many EGP per 1 unit of currency)
        // API returns how many of each currency per 1 EGP, we need the inverse
        _rates = {};
        ratesData.forEach((currency, rate) {
          if (rate != 0) {
            _rates[currency] = 1 / (rate as num).toDouble();
          }
        });
        
        // EGP to EGP is always 1
        _rates['EGP'] = 1.0;
        
        _lastFetched = DateTime.now();
        await _cacheRates();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error fetching exchange rates: $e');
      // Use fallback rates if API fails
      _useFallbackRates();
      return false;
    }
  }
  
  /// Cache exchange rates to SharedPreferences
  Future<void> _cacheRates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, json.encode(_rates));
      await prefs.setInt(_cacheTimeKey, _lastFetched!.millisecondsSinceEpoch);
    } catch (e) {
      debugPrint('Error caching rates: $e');
    }
  }
  
  /// Set fallback rates when API is unavailable
  void _useFallbackRates() {
    // Approximate rates as of Dec 2024
    _rates = {
      'EGP': 1.0,
      'USD': 49.50,
      'EUR': 52.00,
      'GBP': 62.50,
      'SAR': 13.20,
      'AED': 13.50,
      'KWD': 161.00,
    };
    _lastFetched = DateTime.now();
  }
  
  /// Convert an amount from one currency to EGP
  double convertToEGP(double amount, String fromCurrency) {
    if (fromCurrency == 'EGP') return amount;
    
    final rate = _rates[fromCurrency];
    if (rate == null) {
      debugPrint('Warning: No rate found for $fromCurrency, using 1:1');
      return amount;
    }
    
    return amount * rate;
  }
  
  /// Convert an amount from EGP to another currency
  double convertFromEGP(double amountEGP, String toCurrency) {
    if (toCurrency == 'EGP') return amountEGP;
    
    final rate = _rates[toCurrency];
    if (rate == null || rate == 0) {
      debugPrint('Warning: No rate found for $toCurrency, using 1:1');
      return amountEGP;
    }
    
    return amountEGP / rate;
  }
  
  /// Get the exchange rate for a currency to EGP
  double getRate(String currency) {
    return _rates[currency] ?? 1.0;
  }
  
  /// Get formatted rate string for display
  String getFormattedRate(String currency) {
    final rate = getRate(currency);
    return '1 $currency = ${rate.toStringAsFixed(2)} EGP';
  }
  
  /// Get the last update time
  String getLastUpdateTime() {
    if (_lastFetched == null) return 'Never';
    return _lastFetched!.toLocal().toString().substring(0, 16);
  }
}

/// Riverpod provider for CurrencyService
final currencyServiceProvider = Provider<CurrencyService>((ref) {
  final service = CurrencyService();
  // Initialize on first access
  service.init();
  return service;
});

/// Provider for current exchange rates
final exchangeRatesProvider = FutureProvider<Map<String, double>>((ref) async {
  final service = ref.watch(currencyServiceProvider);
  await service.init();
  return service.rates;
});
