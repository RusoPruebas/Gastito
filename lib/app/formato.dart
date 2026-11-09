import 'package:intl/intl.dart';

final _euros = NumberFormat.currency(
  locale: 'es_ES',
  symbol: '€',
  decimalDigits: 2,
);

/// 3420 → "34,20 €"
String formatearEuros(int centimos) => _euros.format(centimos / 100);
