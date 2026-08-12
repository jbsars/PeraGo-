import 'package:intl/intl.dart';

const List<String> kSupportedCurrencies = [
  'PHP', 'USD', 'EUR', 'GBP', 'JPY', 'AUD', 'CAD', 'CHF', 'CNY', 'HKD',
  'SGD', 'NZD', 'KRW', 'INR', 'IDR', 'MYR', 'THB', 'VND', 'AED', 'SAR',
  'TWD', 'ZAR', 'BRL', 'MXN', 'SEK', 'NOK', 'DKK', 'PLN', 'TRY', 'RUB',
  'ILS', 'CZK', 'HUF', 'RON', 'CLP', 'COP', 'ARS', 'EGP', 'KWD', 'QAR',
  'BHD', 'PKR', 'BDT', 'NGN',
];

/// Static reference rates vs USD, used as offline defaults / manual
/// fallback when no cached or live rate is available.
const Map<String, double> kStaticUsdRates = {
  'USD': 1,
  'PHP': 58.5,
  'EUR': 0.92,
  'GBP': 0.79,
  'JPY': 155.0,
  'AUD': 1.52,
  'CAD': 1.37,
  'CHF': 0.88,
  'CNY': 7.24,
  'HKD': 7.82,
  'SGD': 1.34,
  'NZD': 1.65,
  'KRW': 1370.0,
  'INR': 83.4,
  'IDR': 16200.0,
  'MYR': 4.7,
  'THB': 36.0,
  'VND': 25400.0,
  'AED': 3.67,
  'SAR': 3.75,
  'TWD': 32.0,
  'ZAR': 18.5,
  'BRL': 5.2,
  'MXN': 17.0,
  'SEK': 10.4,
  'NOK': 10.6,
  'DKK': 6.9,
  'PLN': 4.0,
  'TRY': 32.5,
  'RUB': 92.0,
  'ILS': 3.7,
  'CZK': 23.0,
  'HUF': 360.0,
  'RON': 4.6,
  'CLP': 950.0,
  'COP': 3900.0,
  'ARS': 900.0,
  'EGP': 47.5,
  'KWD': 0.31,
  'QAR': 3.64,
  'BHD': 0.377,
  'PKR': 278.0,
  'BDT': 117.0,
  'NGN': 1550.0,
};

double convertCurrency(double amount, String from, String to) {
  if (from == to) return amount;
  final fromRate = kStaticUsdRates[from] ?? 1;
  final toRate = kStaticUsdRates[to] ?? 1;
  final usd = amount / fromRate;
  return usd * toRate;
}

String formatMoney(double amount, String currency, {bool showDecimals = true}) {
  final fmt = NumberFormat.currency(
    name: currency,
    symbol: _symbolFor(currency),
    decimalDigits: showDecimals ? 2 : 0,
  );
  return fmt.format(amount);
}

String _symbolFor(String currency) {
  switch (currency) {
    case 'PHP':
      return '₱';
    case 'USD':
      return '\$';
    case 'EUR':
      return '€';
    case 'GBP':
      return '£';
    case 'JPY':
      return '¥';
    case 'KRW':
      return '₩';
    case 'INR':
      return '₹';
    default:
      return '$currency ';
  }
}

String formatDate(DateTime d) => DateFormat.yMMMd().format(d);
String formatDateTime(DateTime d) => DateFormat.yMMMd().add_jm().format(d);
String formatMonthYear(DateTime d) => DateFormat.yMMMM().format(d);
String formatDay(DateTime d) => DateFormat.d().format(d);
String formatWeekday(DateTime d) => DateFormat.E().format(d);
