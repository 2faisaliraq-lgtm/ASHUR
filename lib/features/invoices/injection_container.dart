import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import '../../../features/customers/domain/repositories/customer_repository.dart';
import '../../../core/permissions/permission_checker.dart';
import '../inventory/data/repositories/product_repository_impl.dart';
import '../inventory/domain/repositories/product_repository.dart';
import 'data/repositories/invoice_repository_impl.dart';
import 'domain/repositories/invoice_repository.dart';
import 'domain/usecases/add_invoice.dart';
import 'domain/usecases/archive_customer_invoices.dart';
import 'domain/usecases/clear_customer_account.dart';
import 'domain/usecases/delete_invoice.dart';
import 'domain/usecases/get_invoice_logs.dart';
import 'domain/usecases/get_invoice_logs_stream.dart';
import 'domain/usecases/get_invoice_stats.dart';
import 'domain/usecases/get_invoice_stats_stream.dart';
import 'domain/usecases/get_invoices.dart';
import 'domain/usecases/get_archived_invoices.dart';
import 'domain/usecases/get_invoices_paginated.dart';
import 'domain/usecases/get_invoices_stream.dart';
import 'domain/usecases/update_invoice.dart';
import 'presentation/bloc/invoice_bloc.dart';

final getIt = GetIt.instance;

Future<void> initInvoices() async {
  // تسجيل ProductRepository أولاً (مطلوب لـ InvoiceBloc)
  if (!getIt.isRegistered<ProductRepository>()) {
    getIt.registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(firestore: getIt<FirebaseFirestore>()),
    );
  }

  // Repository
  if (!getIt.isRegistered<InvoiceRepository>()) {
    getIt.registerLazySingleton<InvoiceRepository>(
      // ✅ ملاحظة للمبرمجين المستقبليين:
      // productRepository مطلوب هنا ولا يُحذف أبداً.
      // السبب: InvoiceRepositoryImpl يجلب به المنتجات
      // داخل runTransaction لتحديث/عكس المخزون وسجلات
      // حركة المنتجات في معاملات الفواتير. بدونه يكون
      // productRepository null فلا يُحدَّث المخزون أبداً.
      () => InvoiceRepositoryImpl(
        firestore: getIt<FirebaseFirestore>(),
        productRepository: getIt<ProductRepository>(),
      ),
    );
  }

  // Use Cases
  if (!getIt.isRegistered<GetInvoices>()) {
    getIt.registerLazySingleton(() => GetInvoices(getIt<InvoiceRepository>()));
  }
  if (!getIt.isRegistered<GetArchivedInvoices>()) {
    getIt.registerLazySingleton(
      () => GetArchivedInvoices(getIt<InvoiceRepository>()),
    );
  }
  if (!getIt.isRegistered<GetInvoicesPaginated>()) {
    getIt.registerLazySingleton(
      () => GetInvoicesPaginated(getIt<InvoiceRepository>()),
    );
  }
  if (!getIt.isRegistered<GetInvoicesStream>()) {
    getIt.registerLazySingleton(() => GetInvoicesStream(getIt<InvoiceRepository>()));
  }
  if (!getIt.isRegistered<GetInvoiceStatsStream>()) {
    getIt.registerLazySingleton(
      () => GetInvoiceStatsStream(getIt<InvoiceRepository>()),
    );
  }
  if (!getIt.isRegistered<AddInvoice>()) {
    getIt.registerLazySingleton(() => AddInvoice(getIt<InvoiceRepository>()));
  }
  if (!getIt.isRegistered<UpdateInvoice>()) {
    getIt.registerLazySingleton(() => UpdateInvoice(getIt<InvoiceRepository>()));
  }
  if (!getIt.isRegistered<DeleteInvoice>()) {
    getIt.registerLazySingleton(() => DeleteInvoice(getIt<InvoiceRepository>()));
  }
  if (!getIt.isRegistered<GetInvoiceStats>()) {
    getIt.registerLazySingleton(() => GetInvoiceStats(getIt<InvoiceRepository>()));
  }
  if (!getIt.isRegistered<GetInvoiceLogs>()) {
    getIt.registerLazySingleton(() => GetInvoiceLogs(getIt<InvoiceRepository>()));
  }
  if (!getIt.isRegistered<GetInvoiceLogsStream>()) {
    getIt.registerLazySingleton(
      () => GetInvoiceLogsStream(getIt<InvoiceRepository>()),
    );
  }
  if (!getIt.isRegistered<ArchiveCustomerInvoices>()) {
    getIt.registerLazySingleton(
      () => ArchiveCustomerInvoices(getIt<InvoiceRepository>()),
    );
  }
  if (!getIt.isRegistered<ClearCustomerAccount>()) {
    getIt.registerLazySingleton(
      () => ClearCustomerAccount(getIt<InvoiceRepository>()),
    );
  }

  // BLoC
  if (!getIt.isRegistered<InvoiceBloc>()) {
    getIt.registerFactory(
      () => InvoiceBloc(
        getInvoices: getIt<GetInvoices>(),
        getInvoicesPaginated: getIt<GetInvoicesPaginated>(),
        getInvoicesStream: getIt<GetInvoicesStream>(),
        getInvoiceStatsStream: getIt<GetInvoiceStatsStream>(),
        addInvoice: getIt<AddInvoice>(),
        updateInvoice: getIt<UpdateInvoice>(),
        deleteInvoice: getIt<DeleteInvoice>(),
        getInvoiceStats: getIt<GetInvoiceStats>(),
        getInvoiceLogs: getIt<GetInvoiceLogs>(),
        getInvoiceLogsStream: getIt<GetInvoiceLogsStream>(),
        getArchivedInvoices: getIt<GetArchivedInvoices>(),
        repository: getIt<InvoiceRepository>(),
        customerRepository: getIt<CustomerRepository>(),
        permissionChecker: PermissionChecker(),
      ),
    );
  }
}
