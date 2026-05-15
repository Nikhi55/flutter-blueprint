# Flutter Blueprint

[![Brick CI](https://github.com/Nikhi55/flutter-blueprint/actions/workflows/brick.yml/badge.svg)](https://github.com/Nikhi55/flutter-blueprint/actions/workflows/brick.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Mason](https://img.shields.io/badge/Powered%20by-Mason-blue)](https://pub.dev/packages/mason_cli)

A production-ready Flutter starter, available as a **Mason brick**. Generates a project with Clean Architecture, your choice of Riverpod or Bloc, and optional offline cache, responsive layout, and debug overlay.

> **v2.x** ships as a Mason brick (zero IDE errors on first clone). The original CLI-based v1 is preserved at the [`v1.0.0` tag](https://github.com/Nikhi55/flutter-blueprint/releases/tag/v1.0.0).

## Quick Start

### Prerequisites

```bash
dart pub global activate mason_cli
```

### Generate a project

#### Option A — Git URL (recommended)

```bash
mason init                       # one-time, creates mason.yaml
mason add flutter_blueprint \
  --git-url https://github.com/Nikhi55/flutter-blueprint \
  --git-path brick
mason make flutter_blueprint
```

You'll be prompted for `project_name`, `org_name`, `state_management` (Riverpod or Bloc), three feature toggles, and `base_url`.

#### Option B — Local path

```bash
git clone https://github.com/Nikhi55/flutter-blueprint
cd your-project-dir
mason add flutter_blueprint --path /path/to/flutter-blueprint/brick
mason make flutter_blueprint
```

#### Option C — Brickhub (planned)

[brickhub.dev](https://brickhub.dev) is currently invite-only ([closed alpha](https://forms.gle/cG8XoR1wiVxPgyWW9)). Once accepted, this brick will be publishable and the install command becomes:

```bash
mason add flutter_blueprint
mason make flutter_blueprint
```

### Run your generated app

```bash
cd <your_project_name>
flutter run --dart-define=ENV=dev
```

## What you get

### Always included
- **Clean Architecture** — `data/` (models, datasources, repositories), `domain/` (entities, repository interfaces, use cases), `presentation/` (pages, widgets, state)
- **Routing** — GoRouter with auth-based redirects
- **Networking** — Dio + Retrofit with logging, auth+token-refresh, error mapping interceptors
- **Theming** — Material 3 with light/dark, custom color extensions
- **Environment config** — `.env.dev`, `.env.staging`, `.env.prod` loaded via `--dart-define=ENV=...`
- **Auth feature** — Login, Signup, Forgot Password (with secure token storage via `flutter_secure_storage`)
- **Error handling** — Typed `Failure` sealed class, pluggable crash reporter

### Choose your state management
- **Riverpod** (default) — `flutter_riverpod` 3.x with `Notifier` / `NotifierProvider`
- **Bloc** — `flutter_bloc` 9.x with `GetIt` + `Injectable` for DI

### Optional features (toggle during `mason make`)
| Feature | Description |
|---|---|
| `include_cache` | Offline-first caching: `CacheManager`, `CacheInterceptor`, `SyncQueue` with 4 cache policies (cacheFirst, networkFirst, networkOnly, cacheOnly) |
| `include_responsive` | Breakpoint-aware widgets: `ResponsiveBuilder`, `ResponsiveValue`, `AdaptiveLayout`, plus context extensions |
| `include_debug` | In-app debug overlay (debug-mode only): API log viewer, SharedPreferences editor, device info, quick actions |

## Variables

| Name                | Type    | Default                  | Description                                       |
| ------------------- | ------- | ------------------------ | ------------------------------------------------- |
| `project_name`      | string  | `my_app`                 | snake_case package name                           |
| `org_name`          | string  | `com.example`            | reverse-DNS bundle id base                        |
| `state_management`  | enum    | `riverpod`               | `riverpod` or `bloc`                              |
| `include_cache`     | bool    | `true`                   | Offline cache layer + sync queue                  |
| `include_responsive`| bool    | `true`                   | Breakpoints + adaptive layout                     |
| `include_debug`     | bool    | `true`                   | In-app debug overlay (debug-mode only)            |
| `base_url`          | string  | `https://api.example.com`| API base URL written to `.env.*`                  |

## Preview

The [`example/`](./example) directory is a fully generated Flutter project (Riverpod + all features enabled) that you can browse and run directly:

```bash
cd example
flutter run --dart-define=ENV=dev
```

## Repository structure

```
flutter-blueprint/
├── brick/
│   ├── brick.yaml          # Variable schema
│   ├── hooks/              # pre_gen + post_gen Dart scripts
│   └── __brick__/          # Mustache template files
├── example/                # Pre-generated sample project
├── README.md
├── CHANGELOG.md
└── LICENSE
```

## Versioning

| Version | Description |
|---|---|
| `v2.3.0` | Public launch: repo public, topics added, README install order reworked (git URL now recommended; brickhub.dev section explains closed-alpha). **Current.** |
| `v2.2.0` | Generated projects ship with onboarding docs (`ARCHITECTURE.md`, `ADDING_A_FEATURE.md`, `STATE_MANAGEMENT.md`) and inline banner comments. Path bug fix. |
| `v2.1.0` | 16-scenario CI matrix, generated tests (`Validators`, `LoginUsecase`, smoke widget test), CONTRIBUTING/CODE_OF_CONDUCT/templates. |
| `v2.0.0` | Converted to Mason brick (zero IDE errors on first clone). |
| `v1.0.0` | Original `git clone && dart run setup/setup.dart` CLI version. |

The full changelog lives in [`CHANGELOG.md`](CHANGELOG.md). Each release also has notes on [GitHub Releases](https://github.com/Nikhi55/flutter-blueprint/releases).

To use v1 (legacy CLI): `git checkout v1.0.0` and follow the README at that tag.

## License

MIT
