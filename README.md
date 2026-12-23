# Product Explorer

A Flutter mobile app that browses the live [DummyJSON Products API](https://dummyjson.com/docs/products). The catalogue is not hardcoded. The app shows product details and saves the last successful catalogue for offline use.

## Run the app

You need Flutter 3.44+ (Dart 3.12.2+) and an Android or iOS device/simulator. iOS also requires macOS, Xcode, CocoaPods, and iOS 15+.

```bash
git clone https://github.com/Akshay-vjn/product-explorer-flutter.git
cd product-explorer-flutter
flutter pub get
flutter run
```

If Flutter asks you to choose a device, select one from the list. You can also run `flutter devices` and then `flutter run -d DEVICE_ID`. The first launch needs internet access; no API key is required.

In Android Studio, open the repository root (the folder containing `pubspec.yaml`), not the `android/` subfolder. Select the `main.dart` Flutter configuration and a device, then choose **Run** or **Debug**.

## Run the tests

```bash
flutter test
flutter analyze
```

Tests use fake repositories and mocked HTTP responses, so they **do not need the live API**. To generate a coverage report, run `flutter test --coverage`.

## Quick manual check

1. Launch the app online. Confirm the listing shows images, titles, prices, categories, and ratings.
2. Search for a product, choose a category, and pull down to refresh.
3. Open a product. Check its gallery, description, price, discount, rating, brand, category, stock, and other available details.
4. Relaunch after a successful online load with internet disabled. Confirm saved products appear with the offline label. Images may be missing offline if the device has not cached them.

Loading, empty, error, retry, search, gallery, navigation, offline, and compact-screen behavior are also covered by automated tests. For a build check, run `flutter build apk --release` for Android or `flutter build ios --simulator` on macOS for iOS.

## Screenshots

| Listing | Details |
| --- | --- |
| ![Product listing](screenshots/product-listing.png) | ![Product details](screenshots/product-details.png) |

## Architecture

The app uses a repository for API and local cache access, with Riverpod providers for asynchronous catalogue state. `lib/data/` contains parsing and repository code; `lib/ui/` contains the listing, details, and reusable components. Tests override the repository, keeping them independent of network availability.

The app fetches `https://dummyjson.com/products?limit=0` and passes the selected product to the details screen without another request. Generated build output and local settings are excluded from Git.
