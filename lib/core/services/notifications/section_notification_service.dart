import 'package:ashur/features/customers/domain/entities/customer_entity.dart';
import 'package:ashur/features/expenses/domain/entities/expense_entity.dart';
import 'package:ashur/features/inventory/domain/entities/product_entity.dart';
import 'package:ashur/features/invoices/domain/entities/invoice_entity.dart';
import 'package:ashur/features/maintenance/domain/entities/maintenance_request_entity.dart';
import 'package:ashur/features/rentals/domain/entities/rental_entity.dart';
import 'package:ashur/features/subscriptions/domain/entities/subscription_entity.dart';

import 'sections/subscription_notification_service.dart';
import 'sections/customer_notification_service.dart';
import 'sections/expense_notification_service.dart';
import 'sections/inventory_notification_service.dart';
import 'sections/invoice_notification_service.dart';
import 'sections/maintenance_notification_service.dart';
import 'sections/rental_notification_service.dart';
import 'sections/section_notification_support.dart';

/// Backwards-compatible facade for callers not yet migrated to section services.
class SectionNotificationService {
  SectionNotificationService._();

  static Future<bool> isSectionNotificationsEnabled(String sectionKey) =>
      SectionNotificationSupport.isSectionEnabled(sectionKey);

  static Future<void> notifyNewInvoice(InvoiceEntity invoice) =>
      InvoiceNotificationService.notifyNew(invoice);

  static Future<void> notifyInvoiceFullyPaid(InvoiceEntity invoice) =>
      InvoiceNotificationService.notifyFullyPaid(invoice);

  static Future<void> notifyInvoiceUpdated(InvoiceEntity invoice) =>
      InvoiceNotificationService.notifyUpdated(invoice);

  static Future<void> notifyCashInvoice(
    InvoiceEntity invoice, {
    required String customerName,
    required String transactionType,
    String? createdBy,
  }) => InvoiceNotificationService.notifyCash(
    invoice,
    customerName: customerName,
    transactionType: transactionType,
    createdBy: createdBy,
  );

  static Future<void> checkAndNotifyInventory(List<ProductEntity> products) =>
      InventoryNotificationService.checkAndNotify(products);

  static Future<void> notifyNewProduct(
    ProductEntity product, {
    String? createdBy,
  }) => InventoryNotificationService.notifyNew(product, createdBy: createdBy);

  static Future<void> notifyOutOfStock(ProductEntity product) =>
      InventoryNotificationService.notifyOutOfStock(product);

  static Future<void> notifyLowStock(ProductEntity product) =>
      InventoryNotificationService.notifyLowStock(product);

  static Future<void> checkAndNotifyCustomers(List<CustomerEntity> customers) =>
      CustomerNotificationService.checkAndNotify(customers);

  static Future<void> notifyNewCustomer(
    CustomerEntity customer, {
    String? createdBy,
  }) => CustomerNotificationService.notifyNew(customer, createdBy: createdBy);

  static Future<void> notifyCustomerZeroBalance(
    CustomerEntity customer, {
    String? createdBy,
  }) => CustomerNotificationService.notifyZeroBalance(
    customer,
    createdBy: createdBy,
  );

  static Future<void> notifyCustomerUpdated(
    CustomerEntity customer, {
    String? createdBy,
  }) =>
      CustomerNotificationService.notifyUpdated(customer, createdBy: createdBy);

  static Future<void> notifyCreditLimitExceeded(
    CustomerEntity customer, {
    String? createdBy,
  }) => CustomerNotificationService.notifyCreditLimitExceeded(
    customer,
    createdBy: createdBy,
  );

  static Future<void> checkAndNotifyMaintenance(
    List<MaintenanceRequestEntity> requests,
  ) => MaintenanceNotificationService.checkAndNotify(requests);

  static Future<void> notifyNewMaintenance(MaintenanceRequestEntity request) =>
      MaintenanceNotificationService.notifyNew(request);

  static Future<void> notifyMaintenanceCompleted(
    MaintenanceRequestEntity request,
  ) => MaintenanceNotificationService.notifyCompleted(request);

  static Future<void> checkAndNotifyRentals(List<RentalEntity> rentals) =>
      RentalSectionNotificationService.checkAndNotify(rentals);

  static Future<void> notifyNewRental(RentalEntity rental) =>
      RentalSectionNotificationService.notifyNew(rental);

  static Future<void> notifyRentalReturned(RentalEntity rental) =>
      RentalSectionNotificationService.notifyReturned(rental);

  static Future<void> checkAndNotifyExpenses(List<ExpenseEntity> expenses) =>
      ExpenseNotificationService.checkAndNotify(expenses);

  static Future<void> notifyNewExpense(ExpenseEntity expense) =>
      ExpenseNotificationService.notifyNew(expense);

  static Future<void> checkAndNotifySubscriptions(
    List<SubscriptionEntity> subscriptions,
  ) =>
      SubscriptionNotificationService.checkAndNotifyExpiringSoon(subscriptions);

  static Future<void> clearSectionNotifications(String sectionKey) =>
      SectionNotificationSupport.clearSectionNotifications(sectionKey);
}
