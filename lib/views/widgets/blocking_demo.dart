import 'package:flutter/material.dart';

/// Two ways to wait two seconds. Only one of them keeps the UI alive.
class BlockingDemo extends StatefulWidget {
  const BlockingDemo({super.key});

  @override
  State<BlockingDemo> createState() => _BlockingDemoState();
}

class _BlockingDemoState extends State<BlockingDemo> {
  static const _wait = Duration(seconds: 2);

  String _status = 'Ready';
  bool _busy = false;

  /// GOOD: await hands the thread back, so frames are still drawn.
  Future<void> _awaitIt() async {
    setState(() {
      _busy = true;
      _status = 'Waiting with await...';
    });
    await Future<void>.delayed(_wait);
    _finish('Done. The spinner never stopped.');
  }

  /// BAD, on purpose: the loop keeps the thread, so nothing can be drawn.
  Future<void> _blockIt() async {
    setState(() {
      _busy = true;
      _status = 'Blocking the UI thread...';
    });
    // Leave time to draw the message above before freezing.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsed < _wait) {}
    _finish('Done. The whole app was frozen.');
  }

  void _finish(String status) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(_status)),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: _busy ? null : _awaitIt,
              child: const Text('Wait with await'),
            ),
            OutlinedButton(
              onPressed: _busy ? null : _blockIt,
              child: const Text('Block the thread'),
            ),
          ],
        ),
      ],
    );
  }
}
