import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

// Data
import 'data/repositories/product_repository_impl.dart';
import 'data/repositories/shelf_repository_impl.dart';
import 'data/repositories/inventory_movement_repository_impl.dart';
// Domain
import 'domain/repositories/product_repository.dart';
import 'domain/repositories/shelf_repository.dart';
import 'domain/repositories/inventory_movement_repository.dart';
import 'domain/usecases/create_category.dart' as create_category_usecase;
import 'domain/usecases/create_product.dart';
import 'domain/usecases/delete_product.dart';
import 'domain/usecases/get_categories_simple.dart';
import 'domain/usecases/get_categories_stream.dart';
import 'domain/usecases/get_inventory_stats_simple.dart';
import 'domain/usecases/get_products.dart';
import 'domain/usecases/get_products_paginated.dart';
import 'domain/usecases/get_products_stats_stream.dart';
import 'domain/usecases/get_products_stream.dart';
import 'domain/usecases/get_shelves_simple.dart';
import 'domain/usecases/get_shelves_stream.dart';
import 'domain/usecases/update_product_prices.dart'
    as update_product_prices_usecase;
import 'domain/usecases/update_product_quantity.dart';
// Presentation
import 'presentation/bloc/inventory_bloc.dart';

final sl = GetIt.instance;

/// إعداد حقن التبعيات لميزة المخزون
Future<void> initInventoryDependencies() async {
  // External
  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton<FirebaseFirestore>(
      () => FirebaseFirestore.instance,
    );
  }

  // Repositories - تسجيل مع التحقق
  if (!sl.isRegistered<ProductRepository>()) {
    sl.registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(firestore: sl<FirebaseFirestore>()),
    );
  }

  if (!sl.isRegistered<ShelfRepository>()) {
    sl.registerLazySingleton<ShelfRepository>(
      () => ShelfRepositoryImpl(firestore: sl<FirebaseFirestore>()),
    );
  }

  if (!sl.isRegistered<InventoryMovementRepository>()) {
    sl.registerLazySingleton<InventoryMovementRepository>(
      () => InventoryMovementRepositoryImpl(firestore: sl<FirebaseFirestore>()),
    );
  }

  // Use cases - تسجيل مع التحقق
  if (!sl.isRegistered<GetProducts>()) {
    sl.registerLazySingleton(() => GetProducts(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<GetProductsPaginated>()) {
    sl.registerLazySingleton(() => GetProductsPaginated(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<GetProductsStream>()) {
    sl.registerLazySingleton(() => GetProductsStream(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<GetProductsStatsStream>()) {
    sl.registerLazySingleton(
      () => GetProductsStatsStream(sl<ProductRepository>()),
    );
  }
  if (!sl.isRegistered<CreateProduct>()) {
    sl.registerLazySingleton(() => CreateProduct(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<DeleteProduct>()) {
    sl.registerLazySingleton(() => DeleteProduct(sl<ProductRepository>()));
  }

  // Use cases - تحديث كمية المنتج (ذري)
  if (!sl.isRegistered<UpdateProductQuantity>()) {
    sl.registerLazySingleton(
      () => UpdateProductQuantity(
        productRepository: sl<ProductRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<update_product_prices_usecase.UpdateProductPrices>()) {
    sl.registerLazySingleton(
      () => update_product_prices_usecase.UpdateProductPrices(
        productRepository: sl<ProductRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GetCategoriesSimple>()) {
    sl.registerLazySingleton(() => GetCategoriesSimple(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<GetCategoriesStream>()) {
    sl.registerLazySingleton(() => GetCategoriesStream(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<GetShelvesSimple>()) {
    sl.registerLazySingleton(() => GetShelvesSimple(sl<ShelfRepository>()));
  }
  if (!sl.isRegistered<GetShelvesStream>()) {
    sl.registerLazySingleton(() => GetShelvesStream(sl<ShelfRepository>()));
  }
  if (!sl.isRegistered<GetInventoryStatsSimple>()) {
    sl.registerLazySingleton(
      () => GetInventoryStatsSimple(sl<ProductRepository>()),
    );
  }
  if (!sl.isRegistered<create_category_usecase.CreateCategory>()) {
    sl.registerLazySingleton(
      () => create_category_usecase.CreateCategory(sl<ProductRepository>()),
    );
  }

  // BLoC - تسجيل مع التحقق
  if (!sl.isRegistered<InventoryBloc>()) {
    sl.registerFactory(
      () => InventoryBloc(
        getProducts: sl<GetProducts>(),
        getProductsPaginated: sl<GetProductsPaginated>(),
        getProductsStream: sl<GetProductsStream>(),
        getProductsStatsStream: sl<GetProductsStatsStream>(),
        createProduct: sl<CreateProduct>(),
        deleteProduct: sl<DeleteProduct>(),
        updateProductQuantity: sl<UpdateProductQuantity>(),
        updateProductPrices: sl<update_product_prices_usecase.UpdateProductPrices>(),
        getCategories: sl<GetCategoriesSimple>(),
        getShelves: sl<GetShelvesSimple>(),
        getShelvesStream: sl<GetShelvesStream>(),
        getInventoryStats: sl<GetInventoryStatsSimple>(),
        createCategory: sl<create_category_usecase.CreateCategory>(),
        repository: sl<ProductRepository>(),
        shelfRepository: sl<ShelfRepository>(),
      ),
    );
  }
}
