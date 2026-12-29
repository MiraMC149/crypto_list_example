# Crypto API Lab

A small Flutter app that shows the top 100 coins from CoinGecko and explains how the request behind them works.

- **Coins tab:** the live list, with search, pull to refresh, and loading, error and empty states.
- **Learn tab:** each concept in a few lines, with buttons that send real requests and one that freezes the UI on purpose.

## Run it

From this folder:

```bash
flutter create --project-name crypto_api_lab .   # adds the missing android/ios/macos files
flutter pub get
flutter test
flutter run
```

`flutter create` keeps the files that are already here, including the Android manifest with the internet permission. No API key is needed.

**Deprecation notice on `package:flutter/material.dart`?** Recent Flutter versions moved Material into its own package. The app still runs. To switch over on macOS:

```bash
flutter pub add material_ui
grep -rl 'package:flutter/material.dart' lib test | xargs sed -i '' 's#package:flutter/material.dart#package:material_ui/material_ui.dart#'
```

## Structure (MVC)

```
lib/
  models/        M  Coin, ApiException, ApiCall: plain data
  services/      M  CoinService: the only place that uses http and JSON
  controllers/   C  Riverpod notifiers: hold state, call the service
  views/         V  widgets: draw the state, forward taps and typing
```

What happens when the app opens:

```
CoinListView  watches  filteredCoinsProvider
                         watches  CoinController  calls  CoinService  calls  CoinGecko
                         watches  CoinSearchController
```

The answer travels back the same way, and the view rebuilds. Views never call the service, and the service never knows about widgets.

## The concepts, and where to find them

| Concept | In short | File |
|---|---|---|
| Internet permission | Android release builds need it declared | `android/app/src/main/AndroidManifest.xml` |
| Endpoint | One address of an API: host + path + query | `CoinService.marketsUri` |
| Request / response | You send a method and an address; you get a status, headers and a body | `CoinService._get` |
| Status code | `http.get` does not throw on 404 or 500, so check it yourself | `CoinService.fetchCoins` |
| JSON decode | Text to maps, then maps to `Coin` objects | `Coin.fromJson` |
| Future, async, await | A value that arrives later, and a way to wait for it without freezing | `CoinService.fetchCoins` |
| Not blocking the UI | `await` frees the thread; a long loop holds it | `views/widgets/blocking_demo.dart` |
| Loading, error, data | The three states of an `AsyncValue` | `views/coin_list_view.dart` |
| Pull to refresh | The spinner stays until the returned Future completes | `CoinController.refresh` |

`await` helps with *waiting*, not with heavy *computing*. Decoding 100 coins is quick. For a body of several megabytes, move the decoding to another isolate with `compute()`.

### Why there is no FutureBuilder

`FutureBuilder` also shows the three states, and is fine for a single widget. Here the list, the search and the refresh share the same data, so Riverpod's `AsyncNotifier` holds the Future's result outside the widget tree.

## Good to know

- **429 errors:** without a key, CoinGecko allows only a few requests per minute per IP address. Wait a minute and try again.
- **Search** filters the 100 loaded coins in memory, so typing sends no requests.
- **Automatic retry** is on by default in Riverpod 3. It is turned off in `main.dart` so the error screen shows and retries don't use up the limit.
- **iOS** needs no permission for HTTPS. **macOS** needs the `network.client` entitlement, which is included.
