import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../controllers/api_lab_controller.dart';
import '../../models/api_call.dart';
import '../../services/coin_service.dart';
import 'lesson.dart';

/// Sends real requests and shows the raw response.
class RequestDemo extends ConsumerWidget {
  const RequestDemo({super.key});

  static final _examples = <String, Uri>{
    'Valid request': Uri.https(CoinService.host, '/api/v3/coins/markets', {
      'vs_currency': 'usd',
      'per_page': '1',
    }),
    'Wrong path': Uri.https(CoinService.host, '/api/v3/not-an-endpoint'),
    // The .invalid domain is reserved and never exists.
    'Unknown host': Uri.https('coingecko.invalid', '/api/v3/ping'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(apiLabControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final MapEntry(key: label, value: uri) in _examples.entries)
              OutlinedButton(
                onPressed:
                    call.isLoading
                        ? null
                        : () => ref
                            .read(apiLabControllerProvider.notifier)
                            .send(uri),
                child: Text(label),
              ),
          ],
        ),
        const SizedBox(height: 8),
        call.when(
          skipLoadingOnRefresh: false,
          loading: () => const LinearProgressIndicator(),
          error:
              (error, stackTrace) => LabeledRow(
                label: 'Status',
                value: 'None: no response arrived.\n$error',
              ),
          data:
              (result) =>
                  result == null
                      ? const SizedBox.shrink()
                      : _Response(call: result),
        ),
      ],
    );
  }
}

class _Response extends StatelessWidget {
  const _Response({required this.call});

  final ApiCall call;

  @override
  Widget build(BuildContext context) {
    final body = call.body;
    return Column(
      children: [
        LabeledRow(label: 'Request', value: 'GET ${call.uri}'),
        LabeledRow(label: 'Status', value: '${call.statusCode}'),
        LabeledRow(label: 'Time', value: '${call.elapsed.inMilliseconds} ms'),
        LabeledRow(label: 'Type', value: call.contentType),
        const LabeledRow(label: 'Body', value: ''),
        CodeBlock(
          // Break the one-line JSON at commas, so that it is readable.
          (body.length > 500 ? '${body.substring(0, 500)}...' : body)
              .replaceAll(',"', ',\n"'),
        ),
      ],
    );
  }
}
