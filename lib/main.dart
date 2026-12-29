import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'views/home_view.dart';

void main() {
  runApp(
    // ProviderScope stores the state of every Riverpod provider.
    ProviderScope(
      // Riverpod 3 retries failed providers by itself. We turn that off so the
      // error state stays visible, and so retries don't use up CoinGecko's
      // small free request limit. The user retries with a button instead.
      retry: (retryCount, error) => null,
      child: const CryptoApiLabApp(),
    ),
  );
}

class CryptoApiLabApp extends StatelessWidget {
  const CryptoApiLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0B6E4F);
    return MaterialApp(
      title: 'Crypto API Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed)),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeView(),
    );
  }
}
