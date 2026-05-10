# flutter_blueprint

A production-ready Flutter starter brick. Generates a project with:

- **Clean Architecture** (data / domain / presentation)
- **State management**: your choice of Riverpod or Bloc
- **Routing**: GoRouter with auth-based redirects
- **Networking**: Dio + Retrofit with logging, auth, error mapping, and token refresh
- **Theming**: Material 3 with light/dark + custom color extensions
- **Environment config**: `.env.dev` / `.env.staging` / `.env.prod` via `--dart-define=ENV=...`
- **Auth feature**: login, signup, forgot password (with secure token storage)
- **Optional**: offline cache + sync queue, responsive layout helpers, in-app debug overlay

## Install

```sh
mason add flutter_blueprint
mason make flutter_blueprint
```

## Variables

| Variable             | Type    | Default                  | Description                                       |
| -------------------- | ------- | ------------------------ | ------------------------------------------------- |
| `project_name`       | string  | `my_app`                 | snake_case package name                            |
| `org_name`           | string  | `com.example`            | reverse-DNS bundle id base                         |
| `state_management`   | enum    | `riverpod`               | `riverpod` or `bloc`                               |
| `include_cache`      | bool    | `true`                   | Offline cache layer + sync queue                   |
| `include_responsive` | bool    | `true`                   | Breakpoints + adaptive layout                      |
| `include_debug`      | bool    | `true`                   | In-app debug overlay (debug-mode only)             |
| `base_url`           | string  | `https://api.example.com`| API base URL written to `.env.*`                   |

## After generation

The brick's `post_gen` hook runs:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format .
```

Then:

```sh
cd <project_name>
flutter run --dart-define=ENV=dev
```
