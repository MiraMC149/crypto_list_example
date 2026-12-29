import 'package:crypto_api_lab/controllers/coin_controller.dart';
import 'package:crypto_api_lab/main.dart';
import 'package:crypto_api_lab/models/api_exception.dart';
import 'package:crypto_api_lab/models/coin.dart';
import 'package:crypto_api_lab/services/coin_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCoinService extends CoinService {
  bool fail = false;
  double bitcoinPrice = 65000;

  @override
  Future<List<Coin>> fetchCoins() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    if (fail) throw ApiException.fromStatus(500);
    return [
      Coin(
        id: 'bitcoin',
        symbol: 'BTC',
        name: 'Bitcoin',
        imageUrl: 'https://example.com/btc.png',
        price: bitcoinPrice,
      ),
      const Coin(
        id: 'ethereum',
        symbol: 'ETH',
        name: 'Ethereum',
        imageUrl: 'https://example.com/eth.png',
        price: 3000,
      ),
    ];
  }
}

Future<void> pumpApp(WidgetTester tester, FakeCoinService service) {
  return tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [coinServiceProvider.overrideWithValue(service)],
      child: const CryptoApiLabApp(),
    ),
  );
}

void main() {
  testWidgets('loading, then data, then search', (tester) async {
    await pumpApp(tester, FakeCoinService());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Bitcoin'), findsOneWidget);
    expect(find.text('Ethereum'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'eth');
    await tester.pumpAndSettle();
    expect(find.text('Bitcoin'), findsNothing);
    expect(find.text('Ethereum'), findsOneWidget);
  });

  testWidgets('error, then Try again recovers', (tester) async {
    final service = FakeCoinService()..fail = true;
    await pumpApp(tester, service);
    await tester.pumpAndSettle();
    expect(find.textContaining('status 500'), findsOneWidget);

    service.fail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Bitcoin'), findsOneWidget);
  });

  testWidgets('pull to refresh updates, and a failure keeps the list', (
    tester,
  ) async {
    final service = FakeCoinService();
    await pumpApp(tester, service);
    await tester.pumpAndSettle();

    service.bitcoinPrice = 70000;
    await tester.fling(find.text('Bitcoin'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text(r'$70,000.00'), findsOneWidget);

    service.fail = true;
    await tester.fling(find.text('Bitcoin'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text(r'$70,000.00'), findsOneWidget);
    expect(find.textContaining('Prices were not updated'), findsOneWidget);
  });
}
