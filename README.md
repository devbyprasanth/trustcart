# TrustCart — Cross-Platform Flutter E-Commerce App

A modern, responsive **E-Commerce application** built with **Flutter** (Android, iOS & Web) using **Feature-First Clean Architecture**, **Riverpod** state management, **Dynamic Server-Driven Home Widgets**, **Firebase Authentication**, **Razorpay Checkout**, and **automated GitHub Actions CI/CD** deploying to **Cloudflare Pages** and **GitHub Releases**.

> **Live Web App:** [trustcart-store.pages.dev](https://trustcart-store.pages.dev)  
> **Latest Android APK (Direct Download):** [Download `app-release.apk`](https://github.com/devbyprasanth/trustcart/releases/download/latest/app-release.apk)  
> **Repository:** [github.com/devbyprasanth/trustcart](https://github.com/devbyprasanth/trustcart)

---

## Highlights & Key Features

- **Dynamic Server-Driven Home UI:** Renders promo banners, categories, horizontal product carousels, and featured product grids dynamically from catalog JSON / API models via reusable widget templates.
- **Full Shopping Flow:** Browse categories, filter products, inspect rich product detail pages with image carousels & full-screen zoomable viewer, manage wishlist & cart, and review orders.
- **Authentication & User Profile:** Firebase Phone OTP verification (`pinput`), Google Sign-In, custom avatar picker (`image_picker`), and local profile persistence (`shared_preferences`).
- **Payments Integration:** Clean repository-abstracted **Razorpay** checkout service (`PaymentRepository` / `RazorpayService`).
- **In-App Notifications:** Dedicated notification center and reactive state provider.
- **Responsive Multi-Platform Shell:** Automatically adapts between a custom animated **Bottom Navigation Bar** (mobile) and **`NavigationRail`** (tablet/desktop), with adaptive grid columns (`2 / 3 / 4`) and live cart badge counters.
- **UI Polish & Performance:** Shimmer & skeleton loading states, smooth micro-animations (`flutter_animate`, `flutter_spinkit`), haptic feedback, double-back exit guard, interactive hotspot footer artwork, and **WebP** optimized assets.
- **Automated CI/CD:** Every push to `main` runs `flutter analyze`, deploys the Flutter Web build to **Cloudflare Pages**, and publishes the newest **Android APK** to a rolling `latest` GitHub Release.

---

## Architecture Overview

TrustCart follows **Feature-First Clean Architecture** with **Riverpod (`flutter_riverpod`)** for reactive state management and dependency injection *(note: Riverpod is used here instead of BLoC)*.

```mermaid
flowchart LR
    UI["Presentation Layer<br/>(Pages & Widgets)"] --> State["State & DI Layer<br/>(Riverpod Providers)"]
    State --> Domain["Domain Layer<br/>(Entities, Use Cases & Repository Contracts)"]
    Domain --> Data["Data Layer<br/>(Models, Remote/Local Sources & Repo Impl)"]
    Data --> External["External Services<br/>(Dio API, Firebase Auth, Razorpay, SharedPreferences)"]
```

### Layer Responsibilities
- **Presentation:** Stateless/Consumer widgets, responsive layouts, animations, and user interactions — no direct API or storage logic.
- **Providers (Riverpod):** Manages async data fetching, cart totals, wishlist toggling, auth session, tab navigation, notifications, and payment state.
- **Domain:** Pure Dart entities (`Product`, `Category`, `CartItem`, `BannerItem`, `HomeWidgetSection`, `UserProfile`, `PaymentResult`, `AppNotification`), repository interfaces, and use cases (`GetCatalogUseCase`).
- **Data:** JSON serialization models, remote/local data sources, and concrete repository implementations (`CatalogRepositoryImpl`, `PaymentRepositoryImpl`, `UserProfileStorage`).

---

## Project Structure

```text
lib/
├── main.dart                                # App bootstrap, Firebase init & ProviderScope
├── core/
│   ├── constants/                           # App, API & payment constants
│   ├── error/                               # Typed Failure hierarchy
│   ├── network/                             # ApiClient abstraction, DioClient & ApiErrorHandler
│   ├── responsive/                          # Breakpoints, adaptive grids, padding & ResponsiveLayout
│   ├── theme/                               # AppTheme color tokens & Material styling
│   ├── utils/                               # Currency formatter & external URL launcher
│   └── widgets/                             # Shared loaders, shimmer, skeleton loaders & ImageViewerPage
└── features/
    ├── auth/                                # Firebase Phone OTP, Google Sign-In & UserProfileStorage
    ├── cart/                                # Cart entity, reactive provider, tiles & summary card
    ├── catalog/                             # Clean Architecture: data / domain / presentation
    │   └── presentation/widgets/templates/  # Server-driven section widgets (category, horizontal, grid)
    ├── navigation/                          # Responsive MainShellPage (BottomNav / NavigationRail)
    ├── notifications/                       # Notification center & state provider
    ├── orders/                              # Orders history page
    ├── payment/                             # PaymentRepository & RazorpayService
    ├── profile/                             # ProfilePage, EditProfilePage, ContactUsSheet & interactive footer
    └── wishlist/                            # Wishlist page & provider
```

---

## Important Concepts & Tech Stack

| Category | Packages / Concepts Used |
| --- | --- |
| **Framework & Language** | Flutter (Android, iOS & Web) · Dart `^3.14.3` · Material UI (`material_ui`) |
| **State Management & DI** | **Riverpod** (`flutter_riverpod`) with `ProviderScope`, overrides for testing, and `.select()` optimizations |
| **Architecture** | Feature-First Clean Architecture (Data / Domain / Presentation), Repository Pattern, Use Cases |
| **Dynamic UI** | Server-driven Home Widget Sections mapped to reusable template widgets |
| **Networking & Errors** | `dio` behind abstract `ApiClient`, centralized `ApiErrorHandler`, typed `Failure` model |
| **Auth & Storage** | `firebase_core`, `firebase_auth` (OTP), `google_sign_in`, `pinput`, `shared_preferences`, `image_picker` |
| **Payments** | `razorpay_flutter` wrapped cleanly behind `PaymentRepository` |
| **UI, Motion & Responsiveness** | `flutter_animate`, `flutter_spinkit`, shimmer/skeleton loaders, `ResponsiveLayout` breakpoints, `url_launcher`, `device_preview` |
| **CI/CD & Hosting** | GitHub Actions · Cloudflare Pages · Rolling GitHub Release (`latest` APK) |
| **Testing** | Widget & flow testing with `flutter_test` using fake `ApiClient` Riverpod overrides |

---

## Automated CI/CD Pipeline

Both workflows live in [`.github/workflows/`](.github/workflows/) and trigger automatically on every push to `main` (and manually via `workflow_dispatch`):

| Workflow | File | What It Does |
| --- | --- | --- |
| **Web Deploy** | [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) | Runs `flutter pub get` → `flutter analyze` → `flutter build web --release` → deploys to **Cloudflare Pages** (`--project-name=trustcart-store`) |
| **Android APK Release** | [`.github/workflows/android-build.yml`](.github/workflows/android-build.yml) | Sets up Java 17 & Flutter → runs `flutter analyze` → `flutter build apk --release` → updates the rolling **`latest` GitHub Release** |

See [DEPLOYMENT.md](DEPLOYMENT.md) for the complete one-time Cloudflare & GitHub Secrets setup guide.

---

## Getting Started

```bash
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run tests
flutter test

# Run the app
flutter run
```

### Production Builds
```bash
# Web release bundle (output: build/web)
flutter build web --release

# Android release APK (output: build/app/outputs/flutter-apk/app-release.apk)
flutter build apk --release
```

---

## Author

**Prasanth K** — Flutter & Mobile App Developer

- **Portfolio:** [prasanth.pages.dev](https://prasanth.pages.dev)
- **GitHub:** [github.com/devbyprasanth](https://github.com/devbyprasanth)
- **LinkedIn:** [linkedin.com/in/prasanth-mca](https://linkedin.com/in/prasanth-mca)
- **Email:** [prasanthvj2222@gmail.com](mailto:prasanthvj2222@gmail.com)
