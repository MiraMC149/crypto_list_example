import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/api_call.dart';
import 'coin_controller.dart';

/// CONTROLLER: the live request demo on the "Learn" tab.
///
/// The value is null until the user sends a first request.
class ApiLabController extends AsyncNotifier<ApiCall?> {
  @override
  Future<ApiCall?> build() async => null;

  Future<void> send(Uri uri) async {
    state = const AsyncLoading();
    // guard is try/catch in one line: AsyncData on success, AsyncError if it
    // throws.
    state = await AsyncValue.guard(
      () => ref.read(coinServiceProvider).inspect(uri),
    );
  }
}

final apiLabControllerProvider =
    AsyncNotifierProvider<ApiLabController, ApiCall?>(ApiLabController.new);
