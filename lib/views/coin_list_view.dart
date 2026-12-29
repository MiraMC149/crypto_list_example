import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/coin_controller.dart';
import '../models/api_exception.dart';
import '../models/coin.dart';
import '../services/coin_service.dart';
import 'widgets/coin_tile.dart';
import 'widgets/error_message.dart';

/// VIEW: draws the state and forwards what the user does to the controllers.
/// There is no http, JSON or filtering in here.
class CoinListView extends ConsumerStatefulWidget {
  const CoinListView({super.key});

  @override
  ConsumerState<CoinListView> createState() => _CoinListViewState();
}

class _CoinListViewState extends ConsumerState<CoinListView> {
  // Starts from the saved query, so it survives switching tabs.
  late final _searchField = TextEditingController(
    text: ref.read(searchControllerProvider),
  );

  @override
  void dispose() {
    _searchField.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchField.clear();
    ref.read(searchControllerProvider.notifier).setQuery('');
  }

  /// RefreshIndicator shows its spinner until this Future completes.
  Future<void> _refresh() async {
    try {
      await ref.read(coinControllerProvider.notifier).refresh();
    } on ApiException catch (error) {
      // The widget may be gone after an await, so check before using context.
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Prices were not updated. $error')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // `watch` rebuilds this widget whenever the value changes.
    final coins = ref.watch(filteredCoinsProvider);
    final query = ref.watch(searchControllerProvider);

    return Column(
      children: [
        const _EndpointBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchField,
            onChanged: ref.read(searchControllerProvider.notifier).setQuery,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Search by name or symbol',
              prefixIcon: const Icon(Icons.search),
              suffixIcon:
                  query.isEmpty
                      ? null
                      : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          // One function per state, so no state can be forgotten.
          child: coins.when(
            skipLoadingOnRefresh: false, // show the spinner on "Try again"
            loading: () => const Center(child: CircularProgressIndicator()),
            error:
                (error, stackTrace) => ErrorMessage(
                  message: '$error',
                  onRetry: ref.read(coinControllerProvider.notifier).retry,
                ),
            data:
                (list) => RefreshIndicator(
                  onRefresh: _refresh,
                  child: _CoinList(coins: list, query: query),
                ),
          ),
        ),
      ],
    );
  }
}

class _CoinList extends StatelessWidget {
  const _CoinList({required this.coins, required this.query});

  final List<Coin> coins;
  final String query;

  @override
  Widget build(BuildContext context) {
    // Without this, a list shorter than the screen can't be pulled.
    const physics = AlwaysScrollableScrollPhysics();

    if (coins.isEmpty) {
      return ListView(
        physics: physics,
        padding: const EdgeInsets.all(32),
        children: [
          Text(
            'No coin in the top 100 matches "${query.trim()}".',
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    // ListView.builder only builds the rows that are on screen.
    return ListView.builder(
      key: const PageStorageKey('coins'), // remembers the scroll position
      physics: physics,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: coins.length,
      itemBuilder: (context, index) => CoinTile(coin: coins[index]),
    );
  }
}

/// Shows which API request produced the list below it.
class _EndpointBanner extends StatelessWidget {
  const _EndpointBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uri = CoinService.marketsUri;
    return Container(
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GET ${uri.host}${uri.path}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Data provided by CoinGecko',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
