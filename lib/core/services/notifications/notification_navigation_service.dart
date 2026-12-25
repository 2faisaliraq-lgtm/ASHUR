import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../email/email_normalization_service.dart';
import '../../../app/routes/route_paths.dart';
import '../../../features/customers/customer_feature.dart';
import '../../../features/customers/domain/repositories/customer_repository.dart';
import '../../../features/customers/injection_container.dart' as customer_di;
import '../../../features/expenses/domain/repositories/expense_repository.dart';
import '../../../features/expenses/expense_feature.dart';
import '../../../features/expenses/injection_container.dart' as expense_di;
import '../../../features/inventory/domain/repositories/product_repository.dart';
import '../../../features/inventory/injection_container.dart' as inventory_di;
import '../../../features/inventory/inventory_feature.dart';
import '../../../features/invoices/domain/repositories/invoice_repository.dart';
import '../../../features/invoices/injection_container.dart' as invoice_di;
import '../../../features/invoices/invoice_feature.dart';
import '../../../features/maintenance/domain/repositories/maintenance_repository.dart';
import '../../../features/maintenance/maintenance_feature.dart';
import '../../../features/rentals/domain/repositories/rental_repository.dart';
import '../../../features/rentals/rental_feature.dart';
import '../../../features/subscriptions/domain/repositories/subscription_repository.dart';
import '../../../features/subscriptions/injection_container.dart'
    as subscription_di;
import '../../../features/subscriptions/subscription_feature.dart';

/// Resolves notification payloads to the corresponding feature detail page.
class NotificationNavigationService {
  NotificationNavigationService._();

  static Future<bool> openNotificationTarget(
    NavigatorState navigator,
    Map<String, dynamic> data,
  ) async {
    final currentOrganizationEmail = FirebaseAuth.instance.currentUser?.email;
    final notificationOrganizationEmail = data['organization_email']
        ?.toString()
        .trim();
    if (currentOrganizationEmail == null ||
        currentOrganizationEmail.trim().isEmpty ||
        notificationOrganizationEmail == null ||
        notificationOrganizationEmail.isEmpty ||
        !EmailNormalizationService().areEqual(
          currentOrganizationEmail,
          notificationOrganizationEmail,
        )) {
      return false;
    }
    final type = (data['type'] ?? '').toString().toLowerCase();
    if (type.startsWith('user_') || type == 'user') {
      _openRoute(navigator, RoutePaths.usersList);
      return true;
    }
    final target = _targetFromPayload(data, type);
    if (target == null) return false;

    if (type.contains('deleted')) {
      _openRoute(navigator, target.listRoute);
      return true;
    }

    switch (target.kind) {
      case _NotificationEntityKind.subscription:
        await SubscriptionFeature.ensureInitialized();
        break;
      case _NotificationEntityKind.invoice:
        await InvoiceFeature.ensureInitialized();
        break;
      case _NotificationEntityKind.customer:
        await CustomerFeature.ensureInitialized();
        break;
      case _NotificationEntityKind.product:
        await InventoryFeature.ensureInitialized();
        break;
      case _NotificationEntityKind.rental:
        await RentalFeature.ensureInitialized();
        break;
      case _NotificationEntityKind.maintenance:
        await MaintenanceFeature.ensureInitialized();
        break;
      case _NotificationEntityKind.expense:
        await ExpenseFeature.ensureInitialized();
        break;
    }

    final id = target.id;
    if (id == null || id.isEmpty) {
      _openRoute(navigator, target.listRoute);
      return true;
    }

    final organizationEmail = FirebaseAuth.instance.currentUser?.email ?? '';
    Object? entity;
    switch (target.kind) {
      case _NotificationEntityKind.subscription:
        final result = await subscription_di
            .sl<SubscriptionRepository>()
            .getSubscriptionById(id);
        result.fold((_) {}, (value) => entity = value);
        break;
      case _NotificationEntityKind.invoice:
        final result = await invoice_di
            .getIt<InvoiceRepository>()
            .getInvoiceById(id, organizationEmail);
        result.fold((_) {}, (value) => entity = value);
        break;
      case _NotificationEntityKind.customer:
        final result = await customer_di
            .getIt<CustomerRepository>()
            .getCustomerById(id, forceRefresh: true);
        result.fold((_) {}, (value) => entity = value);
        break;
      case _NotificationEntityKind.product:
        final result = await inventory_di
            .sl<ProductRepository>()
            .getProductById(id: id, organizationEmail: organizationEmail);
        result.fold((_) {}, (value) => entity = value);
        break;
      case _NotificationEntityKind.rental:
        final result = await GetIt.instance<RentalRepository>().getRentalById(
          id,
          organizationEmail,
        );
        result.fold((_) {}, (value) => entity = value);
        break;
      case _NotificationEntityKind.maintenance:
        final result = await GetIt.instance<MaintenanceRepository>()
            .getMaintenanceRequestById(id, organizationEmail);
        result.fold((_) {}, (value) => entity = value);
        break;
      case _NotificationEntityKind.expense:
        final result = await expense_di.getIt<ExpenseRepository>().getExpenses(
          organizationEmail,
        );
        result.fold((_) {}, (expenses) {
          for (final expense in expenses) {
            if (expense.id == id) {
              entity = expense;
              break;
            }
          }
        });
        break;
    }

    if (!navigator.mounted) return false;
    if (entity == null) {
      _openRoute(navigator, target.listRoute);
      return true;
    }
    _openRoute(navigator, target.detailsRoute, arguments: entity);
    return true;
  }

  static void _openRoute(
    NavigatorState navigator,
    String route, {
    Object? arguments,
  }) {
    unawaited(
      navigator.pushNamedAndRemoveUntil(
        route,
        (currentRoute) => false,
        arguments: arguments,
      ),
    );
  }

  static _NotificationTarget? _targetFromPayload(
    Map<String, dynamic> data,
    String type,
  ) {
    if (type.startsWith('subscription_') || type == 'subscription') {
      return _NotificationTarget(
        kind: _NotificationEntityKind.subscription,
        id: _readId(data, const ['subscription_id', 'subscriptionId']),
        detailsRoute: RoutePaths.subscriptionDetails,
        listRoute: RoutePaths.subscriptionsList,
      );
    }
    if (type.startsWith('invoice_') || type.startsWith('invoice')) {
      return _NotificationTarget(
        kind: _NotificationEntityKind.invoice,
        id: _readId(data, const ['invoice_id', 'invoiceId']),
        detailsRoute: RoutePaths.invoiceDetails,
        listRoute: RoutePaths.invoicesList,
      );
    }
    if (type.startsWith('customer_') || type.startsWith('customer')) {
      return _NotificationTarget(
        kind: _NotificationEntityKind.customer,
        id: _readId(data, const ['customer_id', 'customerId']),
        detailsRoute: RoutePaths.customerDetails,
        listRoute: RoutePaths.customersList,
      );
    }
    if (type.startsWith('inventory_') || type.startsWith('inventory')) {
      return _NotificationTarget(
        kind: _NotificationEntityKind.product,
        id: _readId(data, const ['product_id', 'productId']),
        detailsRoute: RoutePaths.productDetails,
        listRoute: RoutePaths.productsList,
      );
    }
    if (type.startsWith('rental_') || type.startsWith('rental')) {
      return _NotificationTarget(
        kind: _NotificationEntityKind.rental,
        id: _readId(data, const ['rental_id', 'rentalId']),
        detailsRoute: RoutePaths.rentalDetails,
        listRoute: RoutePaths.rentalsList,
      );
    }
    if (type.startsWith('maintenance_') || type.startsWith('maintenance')) {
      return _NotificationTarget(
        kind: _NotificationEntityKind.maintenance,
        id: _readId(data, const [
          'maintenance_id',
          'maintenanceId',
          'request_id',
          'requestId',
        ]),
        detailsRoute: RoutePaths.maintenanceDetails,
        listRoute: RoutePaths.maintenanceList,
      );
    }
    if (type.startsWith('expense_') || type.startsWith('expenses_')) {
      return _NotificationTarget(
        kind: _NotificationEntityKind.expense,
        id: _readId(data, const ['expense_id', 'expenseId']),
        detailsRoute: RoutePaths.expenseDetails,
        listRoute: RoutePaths.expensesList,
      );
    }
    return null;
  }

  static String? _readId(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }
}

enum _NotificationEntityKind {
  subscription,
  invoice,
  customer,
  product,
  rental,
  maintenance,
  expense,
}

class _NotificationTarget {
  const _NotificationTarget({
    required this.kind,
    required this.id,
    required this.detailsRoute,
    required this.listRoute,
  });

  final _NotificationEntityKind kind;
  final String? id;
  final String detailsRoute;
  final String listRoute;
}
