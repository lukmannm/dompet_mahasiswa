// Exchange rate source: Frankfurter (https://frankfurter.dev)
import 'dart:convert';
import 'package:http/http.dart' as http;

class ExchangeRate {
  final double usd, jpy; // rupiah per 1 unit
  final String date;

  const ExchangeRate(this.usd, this.jpy, this.date);
}

ExchangeRate? lastExchangeRate;
DateTime? _lastUpdated;

Future<(double, String)> _fetchRate(String currency) async {
  final response = await http
      .get(Uri.parse(
          'https://api.frankfurter.dev/v2/rate/$currency/idr'))
      .timeout(const Duration(seconds: 10));

  if (response.statusCode != 200) {
    throw 'Layanan kurs error (${response.statusCode}).';
  }

  final data = jsonDecode(response.body);
  final rate = (data['rate'] as num).toDouble();

  if (rate <= 0) throw const FormatException();

  return (rate, '${data['date']}');
}

// Exchange rates are cached in memory for 1 hour to avoid excessive API calls.
Future<ExchangeRate> fetchExchangeRate({bool forceRefresh = false}) async {
  if (!forceRefresh &&
      lastExchangeRate != null &&
      DateTime.now().difference(_lastUpdated!).inHours < 1) {
    return lastExchangeRate!;
  }

  try {
    final results = await Future.wait([
      _fetchRate('usd'),
      _fetchRate('jpy'),
    ]);

    _lastUpdated = DateTime.now();

    return lastExchangeRate = ExchangeRate(
      results[0].$1,
      results[1].$1,
      results[0].$2,
    );
  } on String {
    rethrow;
  } on FormatException {
    throw 'Data kurs tidak valid.';
  } catch (_) {
    throw 'Gagal mengambil kurs. Periksa internet.';
  }
}