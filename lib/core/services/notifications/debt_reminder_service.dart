import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../features/customers/domain/entities/customer_entity.dart';
import '../../../features/invoices/domain/entities/invoice_entity.dart';
import '../../email/email_normalization_service.dart';
import 'notification_service.dart';
import '../pdf/pdf_settings_service.dart';
import '../whatsapp_service.dart';

/// خدمة التذكير بالديون
class DebtReminderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();
  final _emailService = EmailNormalizationService();

  /// إرسال تذكير لجميع العملاء المدينين
  Future<void> sendRemindersToAllDebtors(String organizationEmail) async {
    try {
      // تطبيع البريد الإلكتروني
      final normalizedEmail = _emailService.normalize(organizationEmail);

      // جلب اسم المؤسسة من الإعدادات
      String organizationName = 'شركتنا';
      try {
        final pdfSettingsService = PdfSettingsService();
        final settings = await pdfSettingsService.getSettings(
          organizationEmail,
        );
        if (settings.organizationName.isNotEmpty) {
          organizationName = settings.organizationName;
        }
      } on Exception catch (_) {
        // فشل في جلب اسم المؤسسة
      }

      // جلب إعدادات التذكير
      final settingsDoc = await _firestore
          .collection(normalizedEmail)
          .doc('settings')
          .collection('notifications')
          .doc('settings')
          .get();

      if (!settingsDoc.exists) return;

      final settings = settingsDoc.data();
      final reminderSettings =
          settings?['reminderSettings'] as Map<String, dynamic>?;

      if (reminderSettings == null || !(reminderSettings['enabled'] ?? false)) {
        return; // التذكير معطل
      }

      final minimumDebt = (reminderSettings['minimumDebt'] ?? 100.0).toDouble();

      // جلب جميع العملاء المدينين
      final customersSnapshot = await _firestore
          .collection(normalizedEmail)
          .doc('customers')
          .collection('customers')
          .where('totalDebt', isGreaterThan: minimumDebt)
          .where('status', isEqualTo: 'active')
          .get();

      for (final customerDoc in customersSnapshot.docs) {
        try {
          final customer = _customerFromFirestore(customerDoc);
          await sendReminderToCustomer(
            customer,
            organizationEmail,
            organizationName,
          );
        } on Exception catch (_) {
          // تجاهل أخطاء العملاء الفرديين
        }
      }
    } on Exception catch (_) {
      // تسجيل الخطأ
    }
  }

  /// إرسال تذكير لعميل واحد
  Future<bool> sendReminderToCustomer(
    CustomerEntity customer,
    String organizationEmail,
    String organizationName,
  ) async {
    try {
      final messagingEnabled = await _notificationService
          .isWhatsAppNotificationEnabled(organizationEmail);
      final debtReminderEnabled = await _notificationService
          .isNotificationTypeEnabled(organizationEmail, 'debtReminder');
      if (!messagingEnabled || !debtReminderEnabled || customer.phone.isEmpty) {
        return false;
      }

      // جلب الفواتير المستحقة للعميل
      final normalizedEmail = _emailService.normalize(organizationEmail);
      final invoicesSnapshot = await _firestore
          .collection(normalizedEmail)
          .doc('invoices')
          .collection('invoices')
          .where('customerId', isEqualTo: customer.id)
          .where('status', whereIn: ['unpaid', 'partial'])
          .get();

      if (invoicesSnapshot.docs.isEmpty) return false;

      final overdueInvoices = <String>[];
      for (final doc in invoicesSnapshot.docs) {
        final invoice = _invoiceFromFirestore(doc);
        if (invoice.calculateRemainingAmount() > 0) {
          overdueInvoices.add(
            '${invoice.invoiceNumber} - ${invoice.calculateRemainingAmount().toStringAsFixed(2)} دينار',
          );
        }
      }

      if (overdueInvoices.isEmpty) return false;

      // إرسال رسالة التذكير
      final message = WhatsAppService.createAdvancedReminderMessage(
        customerName: customer.name,
        totalDebt: customer.totalDebt,
        overdueInvoicesCount: overdueInvoices.length,
        organizationName: organizationName,
        overdueInvoices: overdueInvoices,
      );

      return await WhatsAppService.sendMessage(
        phoneNumber: customer.phone,
        message: message,
      );
    } on Exception catch (_) {
      return false;
    }
  }

  /// إرسال تذكير بسيط لعميل واحد (بدون تفاصيل الفواتير)
  Future<bool> sendSimpleReminderToCustomer(
    CustomerEntity customer,
    String organizationEmail,
  ) async {
    try {
      if (customer.totalDebt <= 0) return false;
      if (customer.phone.isEmpty) return false;

      // التحقق من تفعيل الإشعارات
      final isEnabled = await _notificationService
          .isWhatsAppNotificationEnabled(organizationEmail);
      if (!isEnabled) return false;

      final isTypeEnabled = await _notificationService
          .isNotificationTypeEnabled(organizationEmail, 'debtReminder');
      if (!isTypeEnabled) return false;

      // جلب اسم المؤسسة من الإعدادات
      String organizationName = 'شركتنا';
      try {
        final pdfSettingsService = PdfSettingsService();
        final settings = await pdfSettingsService.getSettings(
          organizationEmail,
        );
        if (settings.organizationName.isNotEmpty) {
          organizationName = settings.organizationName;
        }
      } on Exception catch (_) {
        // فشل في جلب اسم المؤسسة
      }

      // إنشاء رسالة التذكير
      final message = WhatsAppService.createDebtReminderMessageSimple(
        customerName: customer.name,
        debtAmount: customer.totalDebt,
        organizationName: organizationName,
      );

      return await WhatsAppService.sendMessage(
        phoneNumber: customer.phone,
        message: message,
      );
    } on Exception catch (_) {
      return false;
    }
  }

  CustomerEntity _customerFromFirestore(DocumentSnapshot doc) {
    final data = doc.data();
    if (data == null) throw Exception('المستند فارغ');
    final mapData = data as Map<String, dynamic>;
    return CustomerEntity(
      id: doc.id,
      organizationEmail: mapData['organizationEmail'] ?? '',
      name: mapData['name'] ?? '',
      email: mapData['email'] ?? '',
      phone: mapData['phone'] ?? '',
      totalPurchases: (mapData['totalPurchases'] ?? 0).toDouble(),
      totalDebt: (mapData['totalDebt'] ?? 0).toDouble(),
      status: mapData['status'] ?? 'active',
      createdAt: _toDate(mapData['createdAt']),
      updatedAt: _toDate(mapData['updatedAt']),
      invoiceIds:
          (mapData['invoiceIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      logIds:
          (mapData['logIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  InvoiceEntity _invoiceFromFirestore(DocumentSnapshot doc) {
    final data = doc.data();
    if (data == null) throw Exception('المستند فارغ');
    final mapData = data as Map<String, dynamic>;
    return InvoiceEntity(
      id: doc.id,
      invoiceNumber: mapData['invoiceNumber'] ?? '',
      customerName: mapData['customerName'] ?? '',
      customerPhone: mapData['customerPhone'] ?? '',
      customerId: mapData['customerId'] ?? '',
      invoiceDate: _toDate(mapData['invoiceDate']),
      totalAmount: (mapData['totalAmount'] ?? 0).toDouble(),
      paidAmount: (mapData['paidAmount'] ?? 0).toDouble(),
      remainingAmount: (mapData['remainingAmount'] ?? 0).toDouble(),
      status: mapData['status'] ?? 'unpaid',
      type: mapData['type'] ?? 'sales',
      items: const [],
      organizationEmail: mapData['organizationEmail'] ?? '',
      createdAt: _toDate(mapData['createdAt']),
      updatedAt: _toDate(mapData['updatedAt']),
      createdBy: mapData['createdBy'] ?? '',
    );
  }

  /// تحويل قيمة Firestore إلى DateTime بشكل آمن
  static DateTime _toDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return DateTime.now();
  }
}
