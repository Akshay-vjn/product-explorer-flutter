# Product Explorer

A Flutter mobile app that loads products from the [DummyJSON Products API](https://dummyjson.com/docs/products). The catalogue is fetched from the API; no products are hardcoded in the app.

## Features

- **Listing:** Product image, title, price, category, and rating. Search by title, brand, or category; filter with category chips; pull down to refresh.
- **States:** Loading indicator, empty catalogue message, search no-results message, and network error with a **Try again** button.
- **Details:** Swipeable image gallery, title, description, price, discount, rating, brand, category, stock, and available SKU, shipping, warranty, returns, availability, and tags.
- **Offline data:** The last successful catalogue response is saved locally. When a request fails, saved products are shown with an offline label. Product images may be unavailable offline unless the device has cached them.

## Screenshots

| Listing | Details |
| --- | --- |
| ![Product listing](screenshots/product-listing.png) | ![Product details](screenshots/product-details.png) |

## Setup and run

Requirements: Flutter 3.44 or newer with Dart 3.12 or newer, and an Android or iOS device/simulator. iOS builds require macOS, Xcode, CocoaPods, and iOS 15 or newer.

```bash
git clone https://github.com/Akshay-vjn/product-explorer-flutter.git
cd product-explorer-flutter
flutter pub get
flutter devices
flutter run
```

If several devices are connected, use `flutter run -d DEVICE_ID` with an ID from `flutter devices`. No API key is needed. The app calls `https://dummyjson.com/products?limit=0` over HTTPS. Prices use the API's dollar denomination. An internet connection is needed for the first load.

## Run checks

```bash
flutter analyze
flutter test
flutter test --coverage
flutter build apk --release
```

The tests use fake repositories and a mocked HTTP client. They cover parsing, cache persistence and offline fallback, loading/empty/error states and retry, search and category filtering, pull to refresh, gallery swiping, navigation, and a compact-screen keyboard layout. **Tests do not require the live API.**

## Architecture

The app uses a small layered architecture with a repository and Riverpod state providers:

- `lib/data/product.dart` parses the product response.
- `lib/data/product_repository.dart` fetches and validates the catalogue, then saves the JSON with `SharedPreferences`. On a failed request, it reads the saved response.
- `lib/main.dart` provides the repository and asynchronous catalogue through Riverpod.
- `lib/ui/` contains the listing, details screen, and reusable cards, images, status panels, and theme.

The selected product is passed from the listing to details, so navigation needs no extra API request. `android/` and `ios/` contain the required mobile project files; generated build output and local settings are excluded from Git.
