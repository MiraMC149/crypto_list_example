import 'package:crypto_api_lab/models/api_exception.dart';
import 'package:crypto_api_lab/models/coin.dart';
import 'package:crypto_api_lab/services/coin_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Runs fetchCoins against a fake server. No real network is used.
Future<List<Coin>> fetchWith(MockClientHandler handler) => http.runWithClient(
  () => const CoinService().fetchCoins(),
  () => MockClient(handler),
);

Matcher throwsApiException({int? status}) => throwsA(
  isA<ApiException>().having((e) => e.statusCode, 'statusCode', status),
);

void main() {
  test('200: decodes coins and calls the right endpoint', () async {
    late Uri requested;
    final coins = await fetchWith((request) async {
      requested = request.url;
      return http.Response(
        '[{"id":"bitcoin","symbol":"btc","name":"Bitcoin","image":"x",'
        '"current_price":65000,"market_cap":null,"market_cap_rank":1,'
        '"price_change_percentage_24h":-1.5}]',
        200,
      );
    });

    expect(requested.host, 'api.coingecko.com');
    expect(requested.path, '/api/v3/coins/markets');
    expect(requested.queryParameters['vs_currency'], 'usd');
    expect(coins.single.symbol, 'BTC');
    expect(coins.single.price, 65000.0);
    expect(coins.single.marketCap, isNull);
  });

  test('429: throws with the status code', () {
    expect(
      fetchWith((_) async => http.Response('slow down', 429)),
      throwsApiException(status: 429),
    );
  });

  test('invalid JSON: throws ApiException', () {
    expect(
      fetchWith((_) async => http.Response('<html>', 200)),
      throwsApiException(),
    );
  });

  test('JSON with the wrong shape: throws ApiException', () {
    expect(
      fetchWith((_) async => http.Response('{"error":"x"}', 200)),
      throwsApiException(),
    );
  });

  test('no connection: throws without a status code', () {
    expect(
      fetchWith((_) async => throw http.ClientException('offline')),
      throwsApiException(),
    );
  });
}
