# Product Catalog

A Flutter frontend for the API based assignment.

## Features

- Fetches products from `https://dummyjson.com/products`
- Shows product image, title, category, rating, and price
- Search products by title
- Filter by category and price range
- Infinite scroll pagination
- Product detail page with image, description, price, and rating
- Wishlist stored locally
- Last fetched products cached locally for basic offline viewing

## Project Structure

```text
lib/
  app/
    product_catalog_app.dart
  models/
    product.dart
    product_response.dart
  screens/
    product_detail_screen.dart
    product_list_screen.dart
  services/
    product_service.dart
  storage/
    wishlist_store.dart
  utils/
    category_formatter.dart
  widgets/
    product_card.dart
    search_filter_panel.dart
  main.dart
```

## Setup

### Prerequisites

Install the following before running the project locally:

- Flutter SDK `3.3.0` or newer
- Dart SDK, included with Flutter
- Android Studio or Xcode, depending on the device/simulator you want to use
- A connected device, emulator, simulator, or Chrome for web

Check your Flutter installation with:

```bash
flutter doctor
```

### Install the project

Clone or download this repository, then open the project folder:

```bash
cd "Flutter Assignment"
```

If this folder does not already have platform folders like `android`, `ios`, or `web`, generate them with:

```bash
flutter create .
```

Install dependencies:

```bash
flutter pub get
```

### Run the app

Start the app on an available device:

```bash
flutter run
```

To run specifically on Chrome:

```bash
flutter run -d chrome
```

### Verify the project

Run static analysis:

```bash
flutter analyze
```

Run tests if a `test/` folder is added:

```bash
flutter test
```

## Notes

- The app fetches live product data from `https://dummyjson.com/products`, so an internet connection is required for the first load.
- Wishlist items and cached products are stored locally using `shared_preferences`.
