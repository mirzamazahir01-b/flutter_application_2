import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CurrencyFormatter {
  static final Map<String, String> _currencySymbols = {
    'LKR': 'Rs.',
    'Euro': '€',
    'US-Dollar': '\$',
    'Saudi Riyal': '﷼',
    'Japanese Yen': '¥',
  };

  static final Map<String, double> _conversionRates = {
    'LKR': 1.0,
    'Euro': 0.0031,
    'US-Dollar': 0.0033,
    'Saudi Riyal': 0.012,
    'Japanese Yen': 0.5,
  };

  static String format(BuildContext context, double amount) {
    final auth = Provider.of<AppAuthProvider>(context, listen: true);
    final currency = auth.user?.currency ?? 'LKR';
    final symbol = _currencySymbols[currency] ?? 'LKR';
    final rate = _conversionRates[currency] ?? 1.0;

    final convertedAmount = amount * rate;

    if (currency == 'Japanese Yen') {
      return '$symbol${convertedAmount.toStringAsFixed(0)}';
    }
    return '$symbol${convertedAmount.toStringAsFixed(2)}';
  }

  static String getSymbol(String currency) {
    return _currencySymbols[currency] ?? 'Rs.';
  }
}
