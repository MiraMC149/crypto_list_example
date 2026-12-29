import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/api_call.dart';
import '../models/api_exception.dart';
import '../models/coin.dart';

/// SERVICE: the model layer's data source, and the only file that uses `http`.
///
/// It knows about URLs, status codes and JSON. It knows nothing about widgets.
class CoinService {
  const CoinService();

  static const host = 'api.coingecko.com';

  /// Builds:
  /// https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&per_page=100&page=1
  ///
  /// `Uri.https` takes host, path and query separately and escapes special
  /// characters, which is safer than gluing strings together.
  static final Uri marketsUri = Uri.https(host, '/api/v3/coins/markets', {
    'vs_currency': 'usd',
    'per_page': '100',
    'page': '1',
  });

  /// Request -> status check -> JSON decode -> typed objects.
  Future<List<Coin>> fetchCoins() async {
    // 1. REQUEST. `await` pauses this function until the response arrives.
    //    The UI keeps drawing in the meantime.
    final response = await _get(marketsUri);

    // 2. STATUS CODE. http.get does not throw on 404 or 500: those are normal
    //    responses, so we have to check the code ourselves.
    if (response.statusCode != 200) {
      throw ApiException.fromStatus(response.statusCode);
    }

    // 3. JSON DECODE. The body is only text. jsonDecode turns it into Dart
    //    lists and maps, then Coin.fromJson turns each map into a Coin.
    //    (For very large bodies, run this part in `compute()`: decoding is CPU
    //    work, and `await` does not move CPU work off the UI thread.)
    try {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((item) => Coin.fromJson(item as Map<String, dynamic>))
          .toList();
    } on FormatException {
      throw const ApiException('The server did not send valid JSON.');
    } on TypeError {
      throw const ApiException('The data had an unexpected shape.');
    }
  }

  /// Used by the "Learn" tab: reports any response as it is, even a 404.
  Future<ApiCall> inspect(Uri uri) async {
    final stopwatch = Stopwatch()..start();
    final response = await _get(uri);
    return ApiCall(
      uri: uri,
      statusCode: response.statusCode,
      elapsed: stopwatch.elapsed,
      contentType: response.headers['content-type'] ?? 'unknown',
      body: response.body,
    );
  }

  /// Sends a GET and translates "no response at all" into an [ApiException].
  Future<http.Response> _get(Uri uri) async {
    try {
      return await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException('The server took too long to answer.');
    } on Exception {
      // Offline, unknown host, connection dropped...
      throw const ApiException(
        'Could not reach the server. Check your internet connection.',
      );
    }
  }
}
