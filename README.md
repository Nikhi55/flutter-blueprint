# Flutter Blueprint

A production-ready Flutter boilerplate with Clean Architecture, swappable state management (Riverpod or Bloc), and a CLI setup tool.

## Quick Start

```bash
# 1. Clone/copy this project
cd flutter_blueprint

# 2. Run the setup CLI
dart run setup/setup.dart

# 3. Run the app
flutter run --dart-define=ENV=dev
```

The setup CLI will:
- Ask you to choose **Riverpod** or **Bloc**
- Ask you to opt-in to premium features:
  - Offline caching + sync queue
  - Responsive layout toolkit
  - Debug overlay (debug-mode only)
- Remove all unselected code
- Update dependencies in pubspec.yaml
- Run `flutter pub get` and `build_runner`

## Premium Features

### 🌐 Offline-First Caching (opt-in)
Every GET request gets automatic caching. Mutations (POST/PUT/DELETE) made offline are queued to SharedPreferences and replayed on reconnect.

```dart
// Default (cacheFirst): serves cache immediately, fetches network on miss
await api.getProducts();

// Per-request policy override
await api.getProducts(
  options: Options(extra: {
    'cachePolicy': CachePolicy.networkFirst,
    'cacheMaxAge': Duration(hours: 1),
  }),
);
```

Policies: `cacheFirst` (default) · `networkFirst` · `networkOnly` · `cacheOnly`

### 📐 Responsive Layout Toolkit (opt-in)
Breakpoint-aware widgets and context helpers.

```dart
// Choose between three layouts
ResponsiveBuilder(
  mobile: (_) => MobileView(),
  tablet: (_) => TabletView(),
  desktop: (_) => DesktopView(),
)

// Per-breakpoint values
final padding = context.responsiveValue(
  mobile: 16.0, tablet: 24.0, desktop: 32.0,
);

// Shortcuts
if (context.isDesktop) { ... }

// Pre-built adaptive nav (bottom bar / rail / drawer)
AdaptiveLayout(
  body: PageView(...),
  destinations: [...],
  selectedIndex: index,
  onDestinationSelected: onTap,
)
```

### 🐛 Debug Overlay (opt-in, debug-mode only)
Draggable floating button unlocks an in-app developer panel with four tabs:
- **API Logs**: live feed of every request/response with duration, status codes, and JSON bodies
- **Prefs**: view/edit/delete SharedPreferences keys on the fly
- **Device**: env, screen size, locale, platform, and more (copy-to-clipboard)
- **Actions**: force logout, clear cache, env switch reminder

Zero overhead in release builds — the entire overlay is guarded by `kDebugMode`.

## Architecture

```
lib/
├── core/
│   ├── constants/      # API and app constants
│   ├── di/             # Dependency injection (GetIt or Riverpod providers)
│   ├── env/            # Environment configuration
│   ├── error/          # Failures, exceptions, crash reporting
│   ├── network/        # Dio client, interceptors
│   ├── router/         # GoRouter configuration
│   ├── theme/          # Theming system (light/dark)
│   ├── usecase/        # Base use case class
│   └── utils/          # Extensions, validators, logger
├── features/
│   ├── auth/
│   │   ├── data/       # Models, data sources, repository impl
│   │   ├── domain/     # Entities, repository interface, use cases
│   │   └── presentation/ # Pages, widgets, state management
│   └── home/
│       └── presentation/
├── app.dart            # MaterialApp.router setup
└── main.dart           # Entry point
```

### Clean Architecture Layers

- **Domain**: Entities, repository interfaces, use cases. No framework dependencies.
- **Data**: Models (Freezed), data sources (Retrofit for remote, SecureStorage for local), repository implementations.
- **Presentation**: Pages, widgets, state management (Riverpod or Bloc).

## Features

### Pre-built
- **Authentication flow**: Login, Signup, Forgot Password pages with full state management
- **API layer**: Dio + Retrofit with interceptors (logging, auth token, error mapping, token refresh)
- **Theming**: Light/dark mode with Material 3, custom color extensions, toggle support
- **Environment config**: `.env.dev`, `.env.staging`, `.env.prod` loaded via `--dart-define=ENV=dev`
- **Error handling**: Typed Failure classes, global error handler, pluggable crash reporter
- **Routing**: GoRouter with auth-based redirects

### Token Refresh
The `AuthInterceptor` uses `QueuedInterceptor` to handle 401 responses:
1. Queues subsequent requests while refreshing
2. Uses a separate Dio instance for refresh (no circular interceptor calls)
3. Prevents race conditions with a `Completer`

## Environment Configuration

```bash
# Run with different environments
flutter run --dart-define=ENV=dev
flutter run --dart-define=ENV=staging
flutter run --dart-define=ENV=prod
```

Edit `.env.dev`, `.env.staging`, `.env.prod` with your API URLs and keys.

## Theming

Customize the theme by editing:
- `lib/core/theme/app_colors.dart` — Change `primarySeed` color
- `lib/core/theme/app_text_styles.dart` — Modify typography
- `lib/core/theme/app_theme.dart` — Override component themes
- `lib/core/theme/color_scheme_extension.dart` — Add custom color tokens

## Adding a New Feature

1. Create the feature directory structure:
```
lib/features/your_feature/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── pages/
    ├── widgets/
    └── state/        # Your state management files
```

2. Define your entity in `domain/entities/`
3. Create the repository interface in `domain/repositories/`
4. Implement use cases in `domain/usecases/`
5. Create Freezed models in `data/models/`
6. Implement data sources and repository
7. Add state management and UI in `presentation/`
8. Register in DI (GetIt `injection.dart` or Riverpod `providers.dart`)
9. Add routes in `core/router/app_router.dart`
10. Run `dart run build_runner build --delete-conflicting-outputs`

## Code Generation

After modifying Freezed models, Retrofit clients, or other annotated files:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Tech Stack

| Category | Library |
|---|---|
| State Management | Riverpod or Bloc (your choice) |
| Routing | GoRouter |
| Networking | Dio + Retrofit |
| Serialization | Freezed + json_serializable |
| DI | GetIt + Injectable (Bloc) or Riverpod providers |
| Storage | flutter_secure_storage, shared_preferences |
| Functional | dartz (Either type) |
| Linting | very_good_analysis |
