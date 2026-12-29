import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/coin.dart';
import '../services/coin_service.dart';

/// Gives controllers the service. Tests replace it with a fake one.
final coinServiceProvider = Provider<CoinService>((ref) => const CoinService());

/// CONTROLLER: owns the list of coins.
///
/// Because `build` returns a Future, Riverpod exposes an AsyncValue, which is
/// always one of three states:
///   AsyncLoading -> the Future has not finished
///   AsyncData    -> it finished with a value
///   AsyncError   -> it threw
class CoinController extends AsyncNotifier<List<Coin>> {
  @override
  Future<List<Coin>> build() => ref.watch(coinServiceProvider).fetchCoins();

  /// Pull to refresh. The current list stays on screen while this runs.
  ///
  /// If it fails, `state` is never reassigned, so the old list survives. The
  /// exception reaches the view, which shows a message.
  Future<void> refresh() async {
    final coins = await ref.read(coinServiceProvider).fetchCoins();
    state = AsyncData(coins);
  }

  /// "Try again" on the error screen: runs `build` again from the start.
  void retry() => ref.invalidateSelf();
}

final coinControllerProvider =
    AsyncNotifierProvider<CoinController, List<Coin>>(CoinController.new);

/// CONTROLLER: owns the search text.
///
/// Not called SearchController, because Flutter's Material library already has
/// a class with that name.
class CoinSearchController extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final searchControllerProvider =
    NotifierProvider<CoinSearchController, String>(CoinSearchController.new);

/// The list the view shows: coins combined with the search text.
///
/// It recalculates when either one changes. Searching filters the coins that
/// are already in memory, so typing never sends a request.
final filteredCoinsProvider = Provider<AsyncValue<List<Coin>>>((ref) {
  final query = ref.watch(searchControllerProvider);
  final coins = ref.watch(coinControllerProvider);
  return coins.whenData(
    (list) => list.where((coin) => coin.matches(query)).toList(),
  );
});
