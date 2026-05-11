# Adding a new feature

You're going to add a feature called **`products`**. Replace that name as you go.

## TL;DR — the order

1. Decide the public-facing contract: entity + repository interface + use cases (domain)
2. Implement the contract: models + data sources + repository impl (data)
3. Wire it into DI ({{#use_riverpod}}`core/di/providers.dart`{{/use_riverpod}}{{#use_bloc}}`core/di/injection.dart`{{/use_bloc}})
4. Build the UI: state + pages (presentation)
5. Add a route to `core/router/app_router.dart`
6. Write a test or two
7. `dart run build_runner build --delete-conflicting-outputs`

## Step 1 — Domain (the contract)

Start here. Domain is pure Dart and has no dependencies on anything in your app, which is why it's the safest place to begin — you can shape the API before any UI or networking exists.

### 1a. Create the entity

`lib/features/products/domain/entities/product.dart`:

```dart
class Product {
  const Product({required this.id, required this.name, required this.price});
  final String id;
  final String name;
  final double price;
}
```

Plain Dart class. No `@freezed`, no `fromJson`. Entities are what your app's business logic operates on — not what the API returns.

### 1b. Define the repository interface

`lib/features/products/domain/repositories/product_repository.dart`:

```dart
import 'package:dartz/dartz.dart';
import 'package:{{project_name.snakeCase()}}/core/error/failures.dart';
import 'package:{{project_name.snakeCase()}}/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts();
  Future<Either<Failure, Product>> getProductById(String id);
}
```

This is the only thing the rest of the app sees. Concrete data fetching lives in `data/` and the rest of the app doesn't care.

### 1c. Write the use cases

One file per use case in `lib/features/products/domain/usecases/`:

```dart
// get_products_usecase.dart
import 'package:{{project_name.snakeCase()}}/core/usecase/usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/products/domain/entities/product.dart';
import 'package:{{project_name.snakeCase()}}/features/products/domain/repositories/product_repository.dart';

class GetProductsUsecase implements UseCase<List<Product>, NoParams> {
  GetProductsUsecase(this._repo);
  final ProductRepository _repo;

  @override
  Future<Either<Failure, List<Product>>> call(NoParams params) =>
      _repo.getProducts();
}
```

Use cases are *verbs*. They wrap a single operation. Yes, this feels like overhead for a one-line call — the value shows up when the use case has logic of its own (cache-then-network, polling, retry, etc.).

## Step 2 — Data (the implementation)

### 2a. Create the model (DTO)

`lib/features/products/data/models/product_model.dart`:

```dart
import 'package:{{project_name.snakeCase()}}/features/products/domain/entities/product.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
class ProductModel with _$ProductModel {
  const ProductModel._();
  const factory ProductModel({
    required String id,
    required String name,
    required double price,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  Product toEntity() => Product(id: id, name: name, price: price);
}
```

Run `dart run build_runner build --delete-conflicting-outputs` to generate the `.freezed.dart` and `.g.dart` files.

### 2b. Create the remote data source

`lib/features/products/data/datasources/product_remote_data_source.dart`:

```dart
import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/features/products/data/models/product_model.dart';
import 'package:retrofit/retrofit.dart';

part 'product_remote_data_source.g.dart';

@RestApi()
abstract class ProductRemoteDataSource {
  factory ProductRemoteDataSource(Dio dio) = _ProductRemoteDataSource;

  @GET('/products')
  Future<List<ProductModel>> getProducts();

  @GET('/products/{id}')
  Future<ProductModel> getProductById(@Path('id') String id);
}
```

Retrofit generates the HTTP wiring. You only declare the contract.

### 2c. Implement the repository

`lib/features/products/data/repositories/product_repository_impl.dart`:

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:{{project_name.snakeCase()}}/core/error/failures.dart';
import 'package:{{project_name.snakeCase()}}/features/products/data/datasources/product_remote_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/products/domain/entities/product.dart';
import 'package:{{project_name.snakeCase()}}/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._remote);
  final ProductRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Product>>> getProducts() async {
    try {
      final models = await _remote.getProducts();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(ServerFailure(message: e.message ?? 'Unknown'));
    } on Object catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String id) async {
    // same pattern as above
  }
}
```

The "convert DTO to entity" step (`m.toEntity()`) keeps the rest of your app safe from API changes. If the API renames `price` to `cost`, only the model + this mapper change.

## Step 3 — Wire DI

{{#use_riverpod}}
Edit `lib/core/di/providers.dart`:

```dart
// Product feature
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>(
  (ref) => ProductRemoteDataSource(ref.watch(dioProvider)),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(productRemoteDataSourceProvider)),
);

final getProductsUsecaseProvider = Provider<GetProductsUsecase>(
  (ref) => GetProductsUsecase(ref.watch(productRepositoryProvider)),
);
```
{{/use_riverpod}}
{{#use_bloc}}
Edit `lib/core/di/injection.dart`:

```dart
// Product feature
getIt.registerLazySingleton<ProductRemoteDataSource>(
  () => ProductRemoteDataSource(getIt<Dio>()),
);

getIt.registerLazySingleton<ProductRepository>(
  () => ProductRepositoryImpl(getIt<ProductRemoteDataSource>()),
);

getIt.registerLazySingleton<GetProductsUsecase>(
  () => GetProductsUsecase(getIt<ProductRepository>()),
);
```
{{/use_bloc}}

## Step 4 — Presentation

### 4a. State

{{#use_riverpod}}
`lib/features/products/presentation/state/product_state.dart` (Freezed):

```dart
@freezed
class ProductState with _$ProductState {
  const factory ProductState.initial() = ProductInitial;
  const factory ProductState.loading() = ProductLoading;
  const factory ProductState.loaded(List<Product> products) = ProductLoaded;
  const factory ProductState.error(String message) = ProductError;
}
```

`lib/features/products/presentation/state/product_notifier.dart`:

```dart
class ProductNotifier extends Notifier<ProductState> {
  late final GetProductsUsecase _getProducts;

  @override
  ProductState build() {
    _getProducts = ref.read(getProductsUsecaseProvider);
    return const ProductState.initial();
  }

  Future<void> loadProducts() async {
    state = const ProductState.loading();
    final result = await _getProducts(NoParams());
    state = result.fold(
      (failure) => ProductState.error(failure.message),
      (products) => ProductState.loaded(products),
    );
  }
}

final productNotifierProvider =
    NotifierProvider<ProductNotifier, ProductState>(ProductNotifier.new);
```
{{/use_riverpod}}
{{#use_bloc}}
Create event/state/bloc files following the auth feature's pattern in `lib/features/auth/presentation/state/`.
{{/use_bloc}}

### 4b. Page

`lib/features/products/presentation/pages/products_page.dart`:

```dart
class ProductsPage extends {{#use_riverpod}}ConsumerWidget{{/use_riverpod}}{{#use_bloc}}StatelessWidget{{/use_bloc}} {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context{{#use_riverpod}}, WidgetRef ref{{/use_riverpod}}) {
    // ... render based on state
  }
}
```

## Step 5 — Routing

Edit `lib/core/router/app_router.dart`:

```dart
GoRoute(
  path: '/products',
  builder: (context, state) => const ProductsPage(),
),
```

If the route needs auth, add it to the `redirect:` logic.

## Step 6 — Tests

At minimum, write a use case test (these are trivially testable):

```dart
// test/features/products/domain/usecases/get_products_usecase_test.dart
class _MockRepo extends Mock implements ProductRepository {}

void main() {
  late _MockRepo repo;
  late GetProductsUsecase usecase;

  setUp(() {
    repo = _MockRepo();
    usecase = GetProductsUsecase(repo);
  });

  test('forwards to repository', () async {
    when(() => repo.getProducts()).thenAnswer((_) async => const Right([]));
    final result = await usecase(NoParams());
    expect(result, const Right<Failure, List<Product>>([]));
  });
}
```

Look at `test/features/auth/domain/usecases/login_usecase_test.dart` for a complete reference.

## Step 7 — Build runner

After creating any file with `@freezed`, `@JsonSerializable`, or `@RestApi`:

```bash
dart run build_runner build --delete-conflicting-outputs
```

If you'll be editing models frequently:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

## Common pitfalls

- **Forgetting `toEntity()` mapping.** Don't pass `ProductModel` around your app — pass `Product`. The model is a DTO; the entity is your domain object.
- **Importing from `data/` in `presentation/`.** Hard rule: presentation imports only from `domain/` of its own feature and `core/`. If you find yourself reaching into another feature's `data/`, you're probably missing a shared use case.
- **Skipping the use case for "trivial" calls.** It's tempting, but two weeks later when you want to add caching or analytics to that call, you'll thank yourself.
- **Coupling features.** Features should not import from each other. If they need to share something, that something belongs in `core/`.

## Quick checklist

```
[ ] domain/entities/product.dart
[ ] domain/repositories/product_repository.dart
[ ] domain/usecases/get_products_usecase.dart
[ ] data/models/product_model.dart (+ run build_runner)
[ ] data/datasources/product_remote_data_source.dart (+ run build_runner)
[ ] data/repositories/product_repository_impl.dart
[ ] DI wiring in {{#use_riverpod}}providers.dart{{/use_riverpod}}{{#use_bloc}}injection.dart{{/use_bloc}}
[ ] presentation/state/* ({{state_management}})
[ ] presentation/pages/products_page.dart
[ ] Route added to app_router.dart
[ ] Test for at least one use case
[ ] dart run build_runner build --delete-conflicting-outputs
[ ] flutter analyze
[ ] flutter test
```
