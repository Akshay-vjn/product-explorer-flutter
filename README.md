# Product Explorer

A Flutter app for browsing the [DummyJSON products catalogue](https://dummyjson.com/docs/products). Browse the full catalogue, search by title, brand, or category, filter by category, and open a product to see its images and details. The last successful response is saved locally so product information remains available offline.

## Screenshots

| Product listing | Product details |
| --- | --- |
| ![Product listing](screenshots/product-listing.png) | ![Product details](screenshots/product-details.png) |

## Requirements

- Flutter 3.44 or newer, with Dart 3.12 or newer
- An Android emulator/device or iOS Simulator/device
- Internet access for the first catalogue load
- For iOS builds: macOS, Xcode, CocoaPods, and iOS 15 or newer

## Setup and run

```bash
git clone https://github.com/Akshay-vjn/product-explorer-flutter.git
cd product-explorer-flutter
flutter pub get
flutter run
```

Choose a device with `flutter devices` or use `flutter run -d <device-id>`. No API key or other secret is required. The app requests `https://dummyjson.com/products?limit=0`; prices are shown in the API's dollar denomination.

## Tests and checks

```bash
flutter analyze
flutter test
flutter test --coverage
```

Tests use an injected repository and an HTTP mock client. They verify parsing, persistent cache access, offline fallback, empty and error states, retry, search, category filtering, gallery swipes, navigation, and compact-screen keyboard behavior. They do not call the live API.

## Architecture

- `lib/data/product.dart` parses the API product model, including optional details and gallery images.
- `lib/data/product_repository.dart` fetches the catalogue with a 12-second timeout and saves the successful JSON in `SharedPreferences`. On a failed request, it reads the cached response and labels the result offline.
- `lib/main.dart` provides the repository and catalogue through Riverpod. The repository can be overridden in tests.
- `lib/ui/` contains the listing, details screen, and reusable image, card, status, and theme components.

The catalogue is fetched once at app launch and refreshed with the header refresh button. Search and category filtering operate on the fetched catalogue. Product details use the selected API product, so opening an item does not require another network request. Offline support covers product data; images may be unavailable without a connection unless the platform image cache still contains them.
