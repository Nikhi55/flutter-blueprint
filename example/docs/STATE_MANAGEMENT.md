# State management

This project uses **riverpod**. The patterns below are how we use it consistently across the codebase.


## Riverpod patterns

We use **modern Riverpod (3.x)** with the `Notifier` base class (not the deprecated `StateNotifier`).

### State shape: Freezed sealed classes

Every notifier exposes state as a Freezed sealed class with explicit named variants:

```dart
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = AuthInitial;
  const factory AuthState.loading() = AuthLoading;
  const factory AuthState.authenticated(User user) = AuthAuthenticated;
  const factory AuthState.error(String message) = AuthError;
}
```

Why sealed classes instead of a single state class with flags? Because pattern matching forces you to handle every case:

```dart
final state = ref.watch(authNotifierProvider);
return switch (state) {
  AuthInitial() => const SizedBox.shrink(),
  AuthLoading() => const CircularProgressIndicator(),
  AuthAuthenticated(:final user) => HomePage(user: user),
  AuthError(:final message) => ErrorView(message: message),
};
```

The compiler will yell at you if a new variant is added and you forgot a case.

### Notifier pattern

```dart
class AuthNotifier extends Notifier<AuthState> {
  late final LoginUsecase _login;

  @override
  AuthState build() {
    _login = ref.read(loginUsecaseProvider);  // grab dependencies in build()
    return const AuthState.initial();
  }

  Future<void> login(String email, String password) async {
    state = const AuthState.loading();
    final result = await _login(LoginParams(email: email, password: password));
    state = result.fold(
      (failure) => AuthState.error(failure.message),
      (user) => AuthState.authenticated(user),
    );
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
```

Key conventions:

- `build()` returns the initial state and is where you wire dependencies via `ref.read`.
- Use `ref.read` for dependencies fetched once. Use `ref.watch` for things you need to react to.
- Mutate state by assignment: `state = newState`. Never mutate fields of the existing state.
- Async methods follow the pattern: emit `loading` → await use case → fold result into a state.

### Provider organization

All providers live in **one place**: `lib/core/di/providers.dart`. This keeps DI explicit and grep-able.

Layered providers, top-down:

1. **External**: `dioProvider`, `sharedPreferencesProvider`, etc.
2. **Data sources**: `authRemoteDataSourceProvider`
3. **Repositories**: `authRepositoryProvider`
4. **Use cases**: `loginUsecaseProvider`, `signupUsecaseProvider`
5. **Notifiers**: live in their feature's `state/` folder, not here.

Each layer can only depend on the layers above it. Use cases never depend on each other. Notifiers depend on use cases.

### Watching vs reading

In widgets:

```dart
class LoginPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch when the UI should rebuild on changes:
    final state = ref.watch(authNotifierProvider);

    // Read when you just want to fire an action:
    return ElevatedButton(
      onPressed: () => ref.read(authNotifierProvider.notifier).login(...),
      child: const Text('Login'),
    );
  }
}
```

Inside notifiers:

```dart
@override
AuthState build() {
  // ref.read for one-shot dependencies grabbed at construction:
  _loginUsecase = ref.read(loginUsecaseProvider);
  // ref.listen for side-effects on state changes:
  ref.listen(otherProvider, (prev, next) { ... });
  return const AuthState.initial();
}
```

### Common pitfalls

- **Using `ref.watch` for dependencies in `build()`**. This will rebuild the notifier every time the dep changes, which is rarely what you want. Use `ref.read` for stable deps.
- **Mutating state in place**. `state.copyWith()` is fine; `state.someField = x` is not. Riverpod compares states by `==` to decide whether to rebuild listeners; in-place mutation defeats that.
- **Forgetting `const`**. `const AuthState.initial()` is faster than `AuthState.initial()`. Freezed-generated `==` for two `const` instances is a pointer comparison.

### Where the state managers live

- `features/auth/presentation/state/auth_notifier.dart` — auth state
- `features/auth/presentation/state/auth_state.dart` — Freezed state class
- Add new ones in their respective `features/<name>/presentation/state/` folder.



## Testing state

Test files live in `test/features/<feature>/presentation/state/`. Use cases are easier to test than state — start there. When you do want to test the state itself:


```dart
test('login emits loading then authenticated', () async {
  final container = ProviderContainer(
    overrides: [
      loginUsecaseProvider.overrideWithValue(_FakeLogin()),
    ],
  );
  addTearDown(container.dispose);

  final notifier = container.read(authNotifierProvider.notifier);
  await notifier.login('a@b.com', 'pw');

  expect(container.read(authNotifierProvider), isA<AuthAuthenticated>());
});
```



## Where to go next

- **Architecture overview**: [ARCHITECTURE.md](ARCHITECTURE.md)
- **Adding a feature with state**: [ADDING_A_FEATURE.md](ADDING_A_FEATURE.md)
