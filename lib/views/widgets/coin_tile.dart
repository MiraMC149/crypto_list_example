import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/coin.dart';

final _price = NumberFormat.currency(locale: 'en_US', symbol: r'$');
final _smallPrice = NumberFormat.currency(
  locale: 'en_US',
  symbol: r'$',
  decimalDigits: 8,
);
final _marketCap = NumberFormat.compactCurrency(locale: 'en_US', symbol: r'$');

class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin});

  final Coin coin;

  /// Coins worth far less than a cent would show as $0.00 with two decimals.
  String get _priceText {
    final price = coin.price;
    if (price == null) return 'No price';
    return (price > 0 && price < 0.01 ? _smallPrice : _price).format(price);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final marketCap = coin.marketCap;

    return ListTile(
      leading: SizedBox.square(
        dimension: 36,
        child: Image.network(
          coin.imageUrl,
          cacheWidth: 108,
          errorBuilder:
              (context, error, stackTrace) =>
                  const Icon(Icons.monetization_on_outlined, size: 36),
        ),
      ),
      title: Text(coin.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          if (coin.rank != null) '#${coin.rank}',
          coin.symbol,
          if (marketCap != null) 'Cap ${_marketCap.format(marketCap)}',
        ].join('  '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_priceText, style: theme.textTheme.titleSmall),
          _Change(percent: coin.change24h),
        ],
      ),
    );
  }
}

class _Change extends StatelessWidget {
  const _Change({required this.percent});

  final double? percent;

  @override
  Widget build(BuildContext context) {
    final value = percent;
    if (value == null) return const Text('-');

    final dark = Theme.of(context).brightness == Brightness.dark;
    final color =
        value >= 0
            ? (dark ? Colors.green.shade300 : Colors.green.shade800)
            : (dark ? Colors.red.shade300 : Colors.red.shade800);

    // The sign carries the meaning too, not only the color.
    final sign = value >= 0 ? '+' : '';
    return Text(
      '$sign${value.toStringAsFixed(2)}%',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
    );
  }
}
