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

Brickhub.dev is currently invite-only (closed alpha), so use the git URL until this brick is published there:

```sh
mason add flutter_blueprint \
  --git-url https://github.com/Nikhi55/flutter-blueprint \
  --git-path brick
mason make flutter_blueprint
```

Once brickhub.dev access is granted, the install will simplify to:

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

## Docs that ship with every generated project

Each generated project includes:

- `README.md` — quick start, architecture diagram, daily commands
- `docs/ARCHITECTURE.md` — the clean architecture layers explained
- `docs/ADDING_A_FEATURE.md` — step-by-step walkthrough with checklist
- `docs/STATE_MANAGEMENT.md` — patterns and conventions for your chosen state mgmt

Every key file (`main.dart`, `app.dart`, DI, theme, router, env, error) has a
banner comment explaining what it does and what to edit when you need to
change it. Open the generated project in your IDE and start reading from
`main.dart` — you'll find your way.
