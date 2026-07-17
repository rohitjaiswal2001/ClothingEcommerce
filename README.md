# La Fetch — Flutter E-Commerce App

**La Fetch** is a responsive, feature-rich e-commerce application built with Flutter and powered by the [Fake Store API](https://fakestoreapi.com). It showcases premium UI/UX patterns — shimmer loading, infinite scroll, hero image transitions, category filtering, cart management, and a complete checkout flow — across mobile and web viewports.

---

## 🔗 Quick Links

| | Link |
|---|---|
| 🌐 **Live Web App** | [web-six-kappa-o38a74u7w7.vercel.app](https://web-six-kappa-o38a74u7w7.vercel.app) |
| 📱 **Download APK** | [app-release.apk](assets/screenshots/app-release.apk) |
| 🎬 **Demo Video** | [Watch full walkthrough ▶](https://github.com/rohitjaiswal2001/ClothingEcommerce/releases/download/v1.0.0/Lafetchapprecording.mp4) |

---

## 🎬 Demo Video

> 1 min 49 sec walkthrough — splash screen · product catalogue · category filtering · product details · full-screen image viewer · size warning · add to cart · checkout flow · order confirmation

Click the thumbnail below to watch the full recording:

[![La Fetch App Demo](assets/screenshots/demo_thumbnail.png)](https://github.com/rohitjaiswal2001/ClothingEcommerce/releases/download/v1.0.0/Lafetchapprecording.mp4)

https://github.com/rohitjaiswal2001/ClothingEcommerce/releases/download/v1.0.0/Lafetchapprecording.mp4

---

## 🏗️ Architecture

Feature-first modular structure with layered data flow:

```
UI (Screen) → Provider (State) → Repository (Mapping) → ApiClient (Network)
```

```
lib/
├── main.dart                        # Entry point; kIsWeb routing
├── core/
│   ├── constants/api_constants.dart # Base URL & endpoints
│   ├── network/api_client.dart      # HTTP wrapper + error handling
│   ├── navigation/                  # FadeSlideRoute transitions
│   ├── state/load_status.dart       # LoadStatus sealed enum
│   └── theme/                       # AppColors + AppTheme
│
├── features/
│   ├── splash/                      # Full-screen lightning splash (mobile)
│   ├── products/
│   │   ├── models/product.dart
│   │   ├── providers/product_provider.dart          # Catalogue + category + pagination
│   │   ├── providers/product_details_provider.dart  # PDP scoped state
│   │   ├── repositories/product_repository.dart
│   │   ├── screens/                 # PLP, PDP, ImageViewer
│   │   └── widgets/                 # ProductCard, Gallery, Shimmer, etc.
│   ├── cart/
│   │   ├── models/cart_item.dart
│   │   ├── providers/cart_provider.dart             # In-memory bag state
│   │   ├── screens/cart_screen.dart
│   │   └── widgets/
│   └── checkout/
│       ├── models/                  # ShippingAddress, PaymentMethod
│       ├── screens/                 # CheckoutScreen, OrderConfirmationScreen
│       └── widgets/PaymentMethodTile
│
└── shared/widgets/
    ├── shimmer_image.dart           # Network image with shimmer placeholder
    ├── warning_snackbar.dart        # OverlayEntry top warning banner
    ├── pressable.dart               # Tap + hover scale wrapper
    ├── cart_icon_button.dart        # Badged cart icon
    ├── lafetch_wordmark.dart        # Brand wordmark
    └── empty_state.dart             # Reusable empty/error state
```

---

## 📸 Screenshots (Mobile Emulator)

<table>
  <tr>
    <td align="center">
      <img src="assets/screenshots/01_splash.png" width="200" alt="Splash Screen"/>
      <br/><b>Splash Screen</b>
    </td>
    <td align="center">
      <img src="assets/screenshots/02_home.png" width="200" alt="Home / Product Listing"/>
      <br/><b>Product Catalogue</b>
    </td>
    <td align="center">
      <img src="assets/screenshots/mobile_view.png" width="200" alt="Web View — Category Filter"/>
      <br/><b>Web — Category Filter</b>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="assets/screenshots/03_product_details.png" width="200" alt="Product Details"/>
      <br/><b>Product Details</b>
    </td>
    <td align="center">
      <img src="assets/screenshots/04_image_viewer.png" width="200" alt="Image Viewer"/>
      <br/><b>Full-Screen Image Viewer</b>
    </td>
    <td align="center">
      <img src="assets/screenshots/05_size_warning.png" width="200" alt="Size Warning"/>
      <br/><b>Top Warning SnackBar</b>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="assets/screenshots/06_cart.png" width="200" alt="Cart"/>
      <br/><b>Cart</b>
    </td>
    <td align="center">
      <img src="assets/screenshots/07_checkout.png" width="200" alt="Checkout"/>
      <br/><b>Checkout</b>
    </td>
    <td align="center">
      <img src="assets/screenshots/mobile_success.png" width="200" alt="Order Confirmation"/>
      <br/><b>Order Confirmed</b>
    </td>
  </tr>
</table>

---

## ✨ Features

- **Splash Screen** — Full-screen lightning sale graphic with logo shimmer (mobile only; web skips directly to catalogue)
- **Product Catalogue** — 2-column responsive grid with staggered entry animations
- **Category Filtering** — Pinned sticky chip rail with on-demand network fetching and local cache
- **Infinite Scroll** — Lazy pagination (6 items per batch) triggered by scroll notifications
- **Shimmer Loading** — Border-radius-matched skeleton placeholders on every image
- **Product Details** — Hero-animated images, gallery thumbnail strip, size selector, rating, description
- **Full-Screen Image Viewer** — Swipeable zoomable viewer with translucent overlay controls
- **Top Warning SnackBar** — `OverlayEntry`-based charcoal/crimson card that slides in from the top (no Scaffold constraints)
- **Shopping Cart** — Per-size line items, quantity stepper, subtotal, proceeds to checkout
- **Checkout Flow** — Address + payment form with inline `autovalidateMode: onUserInteraction` validation
- **Order Confirmation** — Scale-in success animation, order ID, delivery estimate, address summary
- **Web Hover Effects** — Click-cursor pointer + subtle 1.025 scale on all `Pressable` interactive items
- **Responsive Layouts** — Two-column desktop split panels (>800px) for Details, Cart, and Checkout

---

## 📱 APK Download

> Pre-built release APK for Android — no Play Store required.

**[⬇ Download app-release.apk](assets/screenshots/app-release.apk)** (50 MB)

Install steps:
1. Download the APK to your Android device
2. Enable **Settings → Install unknown apps** for your browser/Files app
3. Tap the downloaded file to install

---

## 🌐 Live Web App

The app is deployed on **Vercel** and accessible at:

**[https://web-six-kappa-o38a74u7w7.vercel.app](https://web-six-kappa-o38a74u7w7.vercel.app)**

> The web version skips the splash screen (`kIsWeb` guard) and loads the product catalogue directly. Hover effects and responsive two-column layouts are active on desktop browsers.

To redeploy after changes:
```bash
flutter build web --release
cd build/web && vercel deploy --prod --yes
```

---

## 🛠️ How to Run Locally

### Prerequisites
```bash
flutter doctor      # Verify environment
flutter pub get     # Fetch dependencies
```

### Android (Emulator or Physical Device)
```bash
flutter devices                      # List connected devices
flutter run -d <android-device-id>   # Run on Android
```

To install the pre-built APK directly:
```bash
adb install app-release.apk
```

### iOS (Simulator — macOS + Xcode required)
```bash
open -a Simulator                    # Launch iOS Simulator
flutter devices                      # Find simulator ID
flutter run -d <ios-device-id>       # Run on iOS
```

### Web (Chrome)
```bash
flutter run -d chrome --web-port=8080
# Opens at http://localhost:8080
# Splash screen is skipped (kIsWeb); lands directly on catalogue
```

### Run Tests & Analyse
```bash
flutter test
flutter analyze
```

---

## 📦 Packages

| Package | Version | Purpose |
|---|---|---|
| `provider` | `^6.1.2` | State management & dependency injection |
| `http` | `^1.2.2` | HTTP network requests |
| `google_fonts` | `^6.2.1` | Space Grotesk & Playfair Display typography |
| `shimmer` | `^3.0.0` | Skeleton loading shimmer animations |
| `flutter_staggered_animations` | `^1.1.1` | Staggered grid entry animations |
| `cupertino_icons` | `^1.0.8` | Cupertino icon set |
| `flutter_launcher_icons` | `^0.14.3` | Launcher icon generation (Android, iOS, web) |

---

## 📡 API

Powered by the public **[Fake Store API](https://fakestoreapi.com)** (no auth required).

| Endpoint | Method | Used For |
|---|---|---|
| `/products` | GET | Initial catalogue load & total count |
| `/products/categories` | GET | Category chip list |
| `/products/category/{name}` | GET | On-demand category filtering |
| `/products/{id}` | GET | Product details page |

**Caching**: Category results are cached in-memory on first fetch. Switching chips reuses the cache without any new network call.

---

## ⚡ State Management — Provider

La Fetch uses the **[Provider](https://pub.dev/packages/provider)** package (the officially recommended solution by the Flutter team) for all state management. Every provider extends `ChangeNotifier`, and the full provider tree is declared at app root inside a `MultiProvider` in `main.dart` so every screen and widget can access state without passing data down manually.

---

### 🤔 Why Provider?

| Consideration | Reason chosen |
|---|---|
| **Flutter-native** | Built on `InheritedWidget` — zero abstraction overhead, no extra runtime |
| **Right-sized** | For an e-commerce catalogue + cart, Provider is perfectly sufficient — no need for BLoC/Riverpod complexity |
| **Testable** | Each `ChangeNotifier` is a plain Dart class — unit-testable without any UI scaffolding |
| **Scoped lifecycle** | Screen-level providers (e.g. `ProductDetailsProvider`) are created on navigation push and auto-disposed on pop via `ChangeNotifierProvider` inside the route |
| **Granular rebuilds** | `context.watch<T>()` rebuilds only the widgets that actually depend on changed state — not the whole tree |
| **Separation of concerns** | UI never touches the network; screens only call provider methods; providers call repositories; repositories call `ApiClient` |

---

### 🗂️ Provider Breakdown

#### `ProductProvider` *(app-global)*
Owns the entire product catalogue and category state.

```
main.dart MultiProvider
    └── ProductProvider
            ├── _allProducts         (full list from API)
            ├── _displayedProducts   (paginated slice shown on screen)
            ├── _selectedCategory    (currently active chip)
            ├── _categoryCache       (Map<String, List<Product>> — avoids re-fetching)
            └── _page                (pagination cursor; +6 per loadMore() call)
```

Key behaviours:
- Fetches **all products on app start** once and stores them; subsequent category switches hit the in-memory cache
- `loadMore()` adds 6 more items to `_displayedProducts` with a 500ms delay to let the shimmer animate
- `selectCategory(name)` fetches from cache or network, resets pagination, and calls `notifyListeners()`

#### `CartProvider` *(app-global)*
Manages the shopping bag across every screen.

```
main.dart MultiProvider
    └── CartProvider
            └── _items   Map<String, CartItem>   key = "$productId-$size"
```

Key behaviours:
- Keyed by `productId + size` — the same product in size S and size M are **separate line items**
- `decrement()` auto-removes the line when quantity reaches 0
- `subtotal` and `totalQuantity` are computed getters — no redundant stored state
- `clear()` is called automatically after a successful order confirmation

#### `ProductDetailsProvider` *(screen-scoped)*
Fetches and holds a single product for the Product Detail Page.

```
Navigator.push(
  ChangeNotifierProvider(
    create: (_) => ProductDetailsProvider()..load(productId),
    child: ProductDetailsScreen(),
  )
)
```

Key behaviours:
- Created fresh on every PDP push and **auto-disposed** on pop — no stale data leaks
- Exposes `LoadStatus` (`idle | loading | loaded | error`) so the UI can show shimmer, content, or retry

---

### 🔄 Data Flow

```
User Interaction
      │
      ▼
  Screen / Widget
  (context.read<T>().method())   ← one-shot, no rebuild
      │
      ▼
  ChangeNotifier (Provider)
  ├── calls Repository
  │       └── calls ApiClient (http)
  ├── updates internal state
  └── notifyListeners()
              │
              ▼
        Widgets that called
        context.watch<T>()
        rebuild automatically
```

---

### ✅ Best Practices Applied

```dart
// ✅ context.watch — subscribe to changes, rebuilds on notifyListeners()
final cart = context.watch<CartProvider>();
Text('${cart.totalQuantity} items');

// ✅ context.read — one-shot action, does NOT cause a rebuild
context.read<CartProvider>().add(product, size: 'M');

// ✅ context.select — subscribe to a single field, minimises rebuild scope
final count = context.select<CartProvider, int>((c) => c.totalQuantity);

// ❌ Avoided — Provider.of with listen:true inside callbacks (causes unnecessary rebuilds)
// Provider.of<CartProvider>(context).add(product);
```

| Pattern | Usage in La Fetch |
|---|---|
| `context.watch<T>()` | Reading state in `build()` to render UI |
| `context.read<T>()` | Calling methods in `onPressed`, `onTap`, scroll listeners |
| `context.select<T, R>()` | Cart badge count in `CartIconButton` (subscribes only to `totalQuantity`) |
| Screen-scoped `ChangeNotifierProvider` | `ProductDetailsProvider` — created and disposed per PDP route |
| `MultiProvider` at root | `ProductProvider` + `CartProvider` — available to the entire widget tree |

---

### 📋 Form Validation

The checkout form uses `AutovalidateMode.onUserInteraction` — validation errors appear only after the user has touched a field, and **clear immediately** as soon as the correct value is entered. No submit-and-see-all-errors pattern.

```dart
TextFormField(
  autovalidateMode: AutovalidateMode.onUserInteraction,
  validator: (v) => v!.isEmpty ? 'Required' : null,
)
```

