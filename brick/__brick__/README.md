# {{project_name.titleCase()}}

Generated from [flutter_blueprint](https://github.com/Nikhi55/flutter-blueprint). Clean Architecture + {{state_management}} + GoRouter + Dio/Retrofit.

## Quick start

```bash
flutter pub get
flutter run --dart-define=ENV=dev
```

## What's inside

- **State management**: {{state_management}} (Notifier{{#use_bloc}} → actually Bloc{{/use_bloc}} pattern)
- **Routing**: GoRouter with auth-aware redirects
- **Networking**: Dio + Retrofit, with auth/error/logging interceptors
- **Theming**: Material 3 light/dark with custom color extensions
- **Env config**: `.env.dev`, `.env.staging`, `.env.prod` via `--dart-define=ENV=...`
- **Auth feature**: login, signup, forgot password (with secure token storage){{#include_cache}}
- **Offline cache + sync queue** (`lib/core/cache/`){{/include_cache}}{{#include_responsive}}
- **Responsive layout helpers** (`lib/core/responsive/`){{/include_responsive}}{{#include_debug}}
- **In-app debug overlay** — debug-mode only ({{#include_debug}}`lib/core/debug/`{{/include_debug}}){{/include_debug}}

## Architecture at a glance

```mermaid
flowchart TD
    UI[Page / Widget]
    State[{{#use_riverpod}}Notifier{{/use_riverpod}}{{#use_bloc}}Bloc{{/use_bloc}} - presentation/state]
    UC[Use Case - domain/usecases]
    Repo[Repository Interface - domain/repositories]
    Impl[Repository Impl - data/repositories]
    DS[Data Source - data/datasources]
    Net[Dio + Interceptors - core/network]
    API[Your API]

    UI -->|"watches state, dispatches actions"| State
    State -->|"calls"| UC
    UC -->|"calls"| Repo
    Impl -->|"implements"| Repo
    Impl -->|"delegates"| DS
    DS -->|"sends HTTP"| Net
    Net -->|"HTTPS"| API

    style Repo stroke-dasharray: 5 5
```

The dashed line is the seam — domain only knows the interface; data provides the impl. Swap implementations without touching presentation.

## Where do I put my code?

```
lib/
├── core/                          # Shared infrastructure (not feature-specific)
│   ├── di/                        # Dependency injection
│   ├── env/                       # Environment config
│   ├── error/                     # Failure sealed class, global handler
│   ├── network/                   # Dio client + interceptors
│   ├── router/                    # GoRouter setup
│   └── theme/                     # Material 3 themes
└── features/                      # One folder per feature
    └── auth/                      # Reference implementation
        ├── data/                  # Models, data sources, repo impl
        ├── domain/                # Entities, repo interface, use cases
        └── presentation/          # Pages, widgets, state management
```

**Adding a feature?** See [`docs/ADDING_A_FEATURE.md`](docs/ADDING_A_FEATURE.md) — step-by-step walkthrough.

## Documentation

- 📐 [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — Clean architecture explained, why each layer exists, data flow diagrams
- 🎯 [`docs/ADDING_A_FEATURE.md`](docs/ADDING_A_FEATURE.md) — Step-by-step guide with checklist
- 🔁 [`docs/STATE_MANAGEMENT.md`](docs/STATE_MANAGEMENT.md) — {{state_management}} patterns, conventions, pitfalls

## Daily commands

```bash
# Run in dev mode
flutter run --dart-define=ENV=dev

# Regenerate code after editing @freezed / @JsonSerializable / @RestApi
dart run build_runner build --delete-conflicting-outputs

# Watch mode (regenerates on save)
dart run build_runner watch --delete-conflicting-outputs

# Static analysis
flutter analyze

# Tests
flutter test
```

## Build for release

```bash
# Android
flutter build apk --dart-define=ENV=prod --release
flutter build appbundle --dart-define=ENV=prod --release

# iOS
flutter build ios --dart-define=ENV=prod --release
```

## Environments

Three env files ship with the project:

| File           | Purpose                          |
| -------------- | -------------------------------- |
| `.env.dev`     | Local development                |
| `.env.staging` | Pre-production / QA              |
| `.env.prod`    | Production                       |
| `.env.example` | Template — copy to make your own |

Each defines `BASE_URL` and `API_KEY`. Loaded by `EnvConfig` based on `--dart-define=ENV=...`.

⚠️ Don't commit real secrets to these files. They're for non-sensitive config. For real secrets, use platform-specific secure storage or CI variables injected at build time.

## License

Use this however you want — it was generated for you, you own it.
