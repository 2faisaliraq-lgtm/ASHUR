import 'package:ashur/features/invoices/domain/entities/invoice_entity.dart';

import '../../settings_service.dart';
import '../push_notification_service.dart';
import '../section_notification_service.dart';
import 'section_notification_support.dart';

class InvoiceSectionNotificationService {
  InvoiceSectionNotificationService._();

  static Future<void> notifyNew(InvoiceEntity invoice) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'invoices',
      'invoice_notify_new',
    )) {
      return;
    }
    await PushNotificationService.showLocalInvoiceAlert(
      title: '📄 فاتورة جديدة',
      message:
          'تم إصدار فاتورة جديدة للعميل ${invoice.customerName} بمبلغ ${invoice.totalAmount.toStringAsFixed(0)} د.ع',
      notificationId: SectionNotificationSupport.generateId(
        invoice.id,
        'new_inv',
      ),
    );
  }

  static Future<void> notifyFullyPaid(InvoiceEntity invoice) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'invoices',
      'invoice_notify_paid',
    )) {
      return;
    }
    await PushNotificationService.showLocalInvoiceAlert(
      title: '✅ تم سداد الفاتورة بالكامل',
      message:
          'تم سداد فاتورة العميل ${invoice.customerName} بالكامل. المبلغ الإجمالي: ${invoice.totalAmount.toStringAsFixed(0)} د.ع',
      notificationId: SectionNotificationSupport.generateId(
        invoice.id,
        'paid_inv',
      ),
    );
  }

  static Future<void> notifyUpdated(InvoiceEntity invoice) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'invoices',
      'invoice_notify_updated',
    )) {
      return;
    }
    await PushNotificationService.showLocalInvoiceAlert(
      title: '✏️ تعديل فاتورة',
      message:
          'تم تحديث بيانات فاتورة العميل ${invoice.customerName}. المتبقي الحالي: ${invoice.remainingAmount.toStringAsFixed(0)} د.ع',
      notificationId: SectionNotificationSupport.generateId(
        invoice.id,
        'upd_inv',
      ),
    );
  }

  static Future<void> notifyCash(
    InvoiceEntity invoice, {
    required String customerName,
    required String transactionType,
    String? createdBy,
  }) async {
    if (!await SectionNotificationSupport.isSectionEnabled('invoices')) return;
    final customerEnabled =
        await SectionNotificationSupport.isNotificationEnabled(
          'customers',
          'customer_notify_cash_invoice',
        );
    final invoiceEnabled =
        await SectionNotificationSupport.isNotificationEnabled(
          'invoices',
          'invoice_notify_cash',
        );
    if (!customerEnabled && !invoiceEnabled) return;

    await PushNotificationService.showLocalInvoiceAlert(
      title: '💵 فاتورة نقدية',
      message:
          'تم إنشاء فاتورة نقدية للعميل $customerName بقيمة ${invoice.totalAmount.toStringAsFixed(0)} د.ع',
      notificationId: SectionNotificationSupport.generateId(
        invoice.id,
        'cash_inv',
      ),
    );
  }
}

/// جذر توافق backward للفواتير — يُعادل InvoiceSectionNotificationService.
class InvoiceNotificationService {
  InvoiceNotificationService._();

  static Future<void> notifyNew(InvoiceEntity invoice) =>
      InvoiceSectionNotificationService.notifyNew(invoice);

  static Future<void> notifyFullyPaid(InvoiceEntity invoice) =>
      InvoiceSectionNotificationService.notifyFullyPaid(invoice);

  static Future<void> notifyUpdated(InvoiceEntity invoice) =>
      InvoiceSectionNotificationService.notifyUpdated(invoice);

  static Future<void> notifyCash(
    InvoiceEntity invoice, {
    required String customerName,
    required String transactionType,
    String? createdBy,
  }) =>
      InvoiceSectionNotificationService.notifyCash(
        invoice,
        customerName: customerName,
        transactionType: transactionType,
        createdBy: createdBy,
      );

  static Future<void> _sendOrgNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    required Map<String, dynamic> data,
  }) async {
    final isSectionEnabled =
        await SectionNotificationService.isSectionNotificationsEnabled(
          'invoices',
        );
    if (!isSectionEnabled) return;
    final isTypeEnabled =
        await SettingsService.isNotificationTypeEnabled(type);
    if (!isTypeEnabled) return;
    await PushNotificationService.sendOrganizationNotification(
      organizationEmail: organizationEmail,
      title: title,
      body: body,
      type: type,
      actorEmail: actorEmail,
      data: data.map((key, value) => MapEntry(key, value.toString())),
    );
  }

  static Future<void> notifyInvoiceCreated(
    InvoiceEntity invoice, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: invoice.organizationEmail,
      title: '📄 فاتورة جديدة (${invoice.invoiceNumber})',
      body:
          'تم إصدار فاتورة جديدة للعميل ${invoice.customerName} بمبلغ إجمالي ${invoice.totalAmount.toStringAsFixed(0)} د.ع',
      type: 'invoice_created',
      actorEmail: actorEmail,
      data: {
        'invoiceId': invoice.id,
        'invoiceNumber': invoice.invoiceNumber,
      },
    );
  }

  static Future<void> notifyInvoiceCash(
    InvoiceEntity invoice, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: invoice.organizationEmail,
      title: '💵 فاتورة نقدية (${invoice.invoiceNumber})',
      body:
          'تم تسجيل فاتورة نقدية للعميل ${invoice.customerName} بمبلغ ${invoice.totalAmount.toStringAsFixed(0)} د.ع',
      type: 'invoice_cash',
      actorEmail: actorEmail,
      data: {
        'invoiceId': invoice.id,
        'invoiceNumber': invoice.invoiceNumber,
      },
    );
  }

  static Future<void> notifyInvoiceUpdated(
    InvoiceEntity invoice, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: invoice.organizationEmail,
      title: '✏️ تعديل فاتورة (${invoice.invoiceNumber})',
      body:
          'تم تحديث بيانات فاتورة العميل ${invoice.customerName}. المتبقي الحالي: ${invoice.remainingAmount.toStringAsFixed(0)} د.ع',
      type: 'invoice_updated',
      actorEmail: actorEmail,
      data: {'invoiceId': invoice.id},
    );
  }

  static Future<void> notifyInvoicePaid(
    InvoiceEntity invoice, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: invoice.organizationEmail,
      title: '✅ تم سداد الفاتورة بالكامل (${invoice.invoiceNumber})',
      body:
          'تم سداد فاتورة العميل ${invoice.customerName} بالكامل. المبلغ الإجمالي: ${invoice.totalAmount.toStringAsFixed(0)} د.ع',
      type: 'invoice_paid',
      actorEmail: actorEmail,
      data: {
        'invoiceId': invoice.id,
        'invoiceNumber': invoice.invoiceNumber,
      },
    );
  }

  static Future<void> notifyInvoiceDeleted({
    required String organizationEmail,
    required String invoiceId,
    required String invoiceNumber,
    required String customerName,
    required double totalAmount,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف فاتورة ($invoiceNumber)',
      body:
          'تم حذف فاتورة العميل $customerName بمبلغ ${totalAmount.toStringAsFixed(0)} د.ع',
      type: 'invoice_deleted',
      actorEmail: actorEmail,
      data: {'invoiceId': invoiceId},
    );
  }
}
