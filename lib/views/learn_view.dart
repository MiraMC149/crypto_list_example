import 'package:flutter/material.dart';

import '../services/coin_service.dart';
import 'widgets/blocking_demo.dart';
import 'widgets/lesson.dart';
import 'widgets/request_demo.dart';

/// VIEW: a short lesson with two live demos.
class LearnView extends StatelessWidget {
  const LearnView({super.key});

  @override
  Widget build(BuildContext context) {
    final uri = CoinService.marketsUri;
    return ListView(
      key: const PageStorageKey('learn'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        const Lesson(
          title: 'API',
          text:
              'An API is a set of rules that lets one program ask another for '
              'something. This app asks CoinGecko\'s servers for prices. It '
              'never sees their database, only the answers they agree to send.',
        ),
        Lesson(
          title: 'Endpoint',
          text:
              'An endpoint is one address of an API that does one job. The '
              'coin list uses this one:',
          child: Column(
            children: [
              LabeledRow(label: 'Scheme', value: uri.scheme),
              LabeledRow(label: 'Host', value: uri.host),
              LabeledRow(label: 'Path', value: uri.path),
              LabeledRow(
                label: 'Query',
                value: uri.queryParameters.entries
                    .map((e) => '${e.key} = ${e.value}')
                    .join('\n'),
              ),
            ],
          ),
        ),
        const Lesson(
          title: 'Request and response',
          text:
              'The app sends a request: a method (GET means "read") plus the '
              'endpoint. The server sends back a response: a status code, '
              'headers and a body. Send a real one:',
          child: RequestDemo(),
        ),
        const Lesson(
          title: 'Status codes',
          text: 'The first digit tells you who has to act.',
          child: Column(
            children: [
              LabeledRow(label: '200', value: 'OK. The body has your data.'),
              LabeledRow(label: '3xx', value: 'Redirect. It moved elsewhere.'),
              LabeledRow(
                label: '4xx',
                value:
                    'The request was wrong.\n'
                    '404: no such address\n'
                    '429: too many requests',
              ),
              LabeledRow(label: '5xx', value: 'The server failed.'),
              LabeledRow(
                label: 'None',
                value: 'No response arrived, for example when offline.',
              ),
            ],
          ),
        ),
        const Lesson(
          title: 'Future, async and await',
          text:
              'A response takes time, so http.get returns a Future: a promise '
              'of a value later. An async function can use await to pause '
              'itself until the value is ready.',
          child: CodeBlock(
            'Future<List<Coin>> fetchCoins() async {\n'
            '  final response = await http.get(uri);\n'
            '  if (response.statusCode != 200) {\n'
            '    throw ApiException.fromStatus(\n'
            '        response.statusCode);\n'
            '  }\n'
            '  final data =\n'
            '      jsonDecode(response.body) as List;\n'
            '  return data.map(...).toList();\n'
            '}',
          ),
        ),
        const Lesson(
          title: 'Why the UI must not block',
          text:
              'Your Dart code and the UI share one thread. At 60 frames per '
              'second, each frame has about 16 ms. await gives the thread back '
              'while waiting, so animations and taps keep working. A long loop '
              'does not, so the whole app freezes. Watch the spinner:',
          child: BlockingDemo(),
        ),
        const Lesson(
          title: 'Loading, error and data',
          text:
              'A Future is either not finished, failed or done, so the screen '
              'needs three looks. Riverpod holds them in one AsyncValue, and '
              'when() asks for all three:',
          child: CodeBlock(
            'coins.when(\n'
            '  loading: () => Spinner(),\n'
            '  error: (e, st) => ErrorMessage(...),\n'
            '  data: (list) => CoinList(list),\n'
            ');',
          ),
        ),
      ],
    );
  }
}
