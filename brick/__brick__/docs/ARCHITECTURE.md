# Architecture

This project follows **Clean Architecture** with **feature-first** organization. Read this once and you'll know where to put every line of code you write.

## The layers

```
┌─────────────────────────────────────────────────────────┐
│                    presentation                          │
│  Pages, widgets, state management ({{state_management}}) │
│  Knows about: domain                                     │
└──────────────────────────┬──────────────────────────────┘
                           │ depends on
                           ▼
┌─────────────────────────────────────────────────────────┐
│                       domain                             │
│  Entities, repository interfaces, use cases              │
│  Pure Dart — knows about nothing else                    │
└──────────────────────────▲──────────────────────────────┘
                           │ implemented by
                           │
┌─────────────────────────────────────────────────────────┐
│                        data                              │
│  Models (Freezed), data sources, repository impls        │
│  Knows about: domain (implements its interfaces)         │
└─────────────────────────────────────────────────────────┘
```

### Why this matters

- **Domain has zero dependencies.** Pure Dart. You could move it to a server and it'd still work.
- **Data depends on domain.** Repository implementations live here. The interfaces they implement live in domain.
- **Presentation depends on domain.** Pages call use cases. They never reach into data directly.
- **Data and presentation don't know about each other.** They communicate only through domain.

This means you can swap any layer's implementation without touching the others. Switch from Dio to http? Only `data/` changes. Switch from {{state_management}} to something else? Only `presentation/` changes.

## Top-level structure

```
lib/
├── main.dart           # Entry point: load .env, init crash reporting, runApp
├── app.dart            # MaterialApp setup, theme, router wiring
├── core/               # Shared infrastructure (not feature-specific)
└── features/           # One folder per feature, each its own clean arch tree
```

## `lib/core/` — shared infrastructure

These exist once and serve every feature. Editing them affects the whole app.

| Folder            | Purpose                                                            |
| ----------------- | ------------------------------------------------------------------ |
| `constants/`      | API endpoints, app-level strings, magic numbers                    |
| `di/`             | Dependency injection ({{#use_riverpod}}Riverpod `providers.dart`{{/use_riverpod}}{{#use_bloc}}GetIt `injection.dart`{{/use_bloc}})    |
| `env/`            | `EnvConfig` — reads `.env.*` based on `--dart-define=ENV=...`      |
| `error/`          | `Failure` sealed class, exceptions, global error handler           |
| `network/`        | Dio client, interceptors (auth, error, logging)                    |
| `router/`         | GoRouter config + auth-aware redirects                             |
| `theme/`          | Material 3 light/dark themes + custom color extensions             |
| `usecase/`        | Base `UseCase<T, Params>` contract                                 |
| `utils/`          | Extensions, validators, logger                                     |
{{#include_cache}}| `cache/`          | Offline cache + sync queue (CachePolicy, CacheManager)             |
{{/include_cache}}{{#include_responsive}}| `responsive/`     | Breakpoint-aware widgets (ResponsiveBuilder, AdaptiveLayout)       |
{{/include_responsive}}{{#include_debug}}| `debug/`          | In-app debug overlay (only active in `kDebugMode`)                 |
{{/include_debug}}

## `lib/features/` — your features

Each feature is a **mini clean architecture project**:

```
features/auth/
├── data/
│   ├── datasources/    # Retrofit API + local storage
│   ├── models/         # Freezed DTOs (JSON ↔ Dart)
│   └── repositories/   # Implements domain repository interface
├── domain/
│   ├── entities/       # Plain Dart classes (no JSON, no framework)
│   ├── repositories/   # Abstract interfaces
│   └── usecases/       # One file per use case (LoginUsecase, etc.)
└── presentation/
    ├── pages/          # Full-screen widgets
    ├── widgets/        # Feature-specific reusable widgets
    └── state/          # {{state_management}} state management
```

The auth feature is your **reference implementation**. Copy its structure for new features.

## Data flow example: "User taps login"

```
LoginPage (presentation)
    │
    │  reads {{#use_riverpod}}authNotifierProvider{{/use_riverpod}}{{#use_bloc}}AuthBloc via context.read{{/use_bloc}}
    ▼
{{#use_riverpod}}AuthNotifier (presentation/state){{/use_riverpod}}{{#use_bloc}}AuthBloc (presentation/state){{/use_bloc}}
    │
    │  calls
    ▼
LoginUsecase (domain/usecases)
    │
    │  calls
    ▼
AuthRepository interface (domain/repositories)
    │
    │  implemented by
    ▼
AuthRepositoryImpl (data/repositories)
    │
    │  delegates to
    ▼
AuthRemoteDataSource (data/datasources)  — Retrofit-generated HTTP client
    │
    ▼
Dio with interceptors (core/network)
    │
    ▼
Your API
```

State flows back up the same path, wrapped in `Either<Failure, User>` (from `dartz`). The presentation layer maps Success/Failure to UI states.

## Why `Either<Failure, T>` instead of try/catch?

Look at any use case:

```dart
class LoginUsecase implements UseCase<User, LoginParams> {
  @override
  Future<Either<Failure, User>> call(LoginParams params) {
    return _repository.login(...);
  }
}
```

`Either<Failure, T>` forces callers to handle the failure case at the type level. You can't accidentally forget error handling — the compiler won't let you. Compare:

```dart
// Bad (try/catch easy to forget):
final user = await loginUsecase(params);  // throws if API fails

// Good (Either forces you to handle both branches):
final result = await loginUsecase(params);
result.fold(
  (failure) => showError(failure),
  (user) => navigateHome(user),
);
```

This is a hard-won pattern. Resist the urge to "simplify" by removing it.

## Error handling

A typed `Failure` sealed class lives in `core/error/failures.dart`:

```dart
sealed class Failure { ... }
class NetworkFailure extends Failure { ... }
class ServerFailure extends Failure { ... }
class AuthFailure extends Failure { ... }
class ValidationFailure extends Failure { ... }
```

Data sources throw `Exception`. Repositories catch them and convert to `Failure`. Presentation only ever sees `Failure`. This means UI code never deals with raw `DioException` or `FormatException` — it deals with semantic, app-level failures.

To add a new failure type: add a case to the sealed class and update the conversion in `auth_repository_impl.dart` (or your own repository).

## When clean architecture is overkill

Honest answer: for a "tap counter" app, this is overkill. The structure pays off when:

- You have more than one screen calling the same logic
- You want to write unit tests (use cases test trivially, presentation tests cleanly)
- You'll swap implementations later (API → mock for testing, REST → GraphQL, etc.)
- More than one person works on the codebase

If you genuinely have a 3-screen app you'll throw away in a week, feel free to flatten this. For anything else, the structure pays for itself within a month.

## Where to go next

- **Adding a feature?** Read [ADDING_A_FEATURE.md](ADDING_A_FEATURE.md).
- **State management questions?** Read [STATE_MANAGEMENT.md](STATE_MANAGEMENT.md).
- **Want to swap a dependency?** The interfaces in `core/network/`, `core/cache/`, and each feature's `domain/repositories/` are the seams.
