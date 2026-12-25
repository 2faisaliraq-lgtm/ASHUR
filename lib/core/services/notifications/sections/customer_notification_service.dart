import 'package:ashur/features/customers/domain/entities/customer_entity.dart';

import '../../settings_service.dart';
import '../push_notification_service.dart';
import '../section_badge_service.dart';
import 'section_notification_support.dart';

class CustomerNotificationService {
  CustomerNotificationService._();

  static Future<void> checkAndNotify(List<CustomerEntity> customers) async {
    if (!await SectionNotificationSupport.isSectionEnabled('customers')) return;
    final summary = SectionBadgeService.buildCustomerSummary(customers);
    if (!summary.hasUrgentItems) return;
    final shown = await SectionNotificationSupport.getShownList('customers');
    var changed = false;

    for (final customer in summary.urgentCustomers) {
      final limit = customer.creditLimit;
      final exceeded = limit != null && limit > 0 && customer.totalDebt > limit;
      final key = 'cust_${customer.id}_${exceeded ? 'exceeded' : 'high'}';
      if (!await SectionNotificationSupport.shouldShowReminder(
        'customers',
        key,
        shown,
      )) {
        continue;
      }
      final enabled = await SectionNotificationSupport.isNotificationEnabled(
        'customers',
        exceeded ? 'customer_alert_credit_limit' : 'customer_alert_high_debt',
      );
      final settings = await SettingsService.getCustomerSettings();
      final sectionEnabled =
          settings[exceeded
                  ? 'customerAlertCreditLimitEnabled'
                  : 'customerAlertOverdueCreditEnabled']
              as bool? ??
          true;
      if (!enabled || !sectionEnabled) continue;
      final sent = await PushNotificationService.showLocalCustomerAlert(
        type: exceeded
            ? 'customer_alert_credit_limit'
            : 'customer_alert_high_debt',
        title: exceeded ? '⚠️ تجاوز حد الائتمان' : '👤 تنبيه ديون عميل',
        message: exceeded
            ? 'العميل "${customer.name}" تجاوز حد الائتمان (${limit.toStringAsFixed(0)}). إجمالي الدين: ${customer.totalDebt.toStringAsFixed(0)} د.ع'
            : 'العميل "${customer.name}" عليه مستحقات مرتفعة بمبلغ ${customer.totalDebt.toStringAsFixed(0)} د.ع',
        payload: customer.id,
        notificationId: SectionNotificationSupport.generateId(
          customer.id,
          'cust_$exceeded',
        ),
      );
      if (!sent) continue;
      shown[key] = DateTime.now().millisecondsSinceEpoch;
      changed = true;
    }

    if (changed) {
      await SectionNotificationSupport.saveShownList('customers', shown);
    }
  }

  static Future<void> notifyNew(
    CustomerEntity customer, {
    String? createdBy,
  }) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'customers',
      'customer_notify_new',
    )) {
      return;
    }
    if (await SectionNotificationSupport.isCurrentUserCreator(createdBy)) {
      return;
    }
    await PushNotificationService.showLocalCustomerAlert(
      type: 'customer_notify_new',
      title: '👤 تسجيل عميل جديد',
      message: 'تمت إضافة العميل "${customer.name}" بنجاح إلى سجل العملاء',
      payload: customer.id,
      notificationId: SectionNotificationSupport.generateId(
        customer.id,
        'new_cust',
      ),
    );
  }

  static Future<void> notifyZeroBalance(
    CustomerEntity customer, {
    String? createdBy,
  }) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'customers',
      'customer_notify_zero_balance',
    )) {
      return;
    }
    if (await SectionNotificationSupport.isCurrentUserCreator(createdBy)) {
      return;
    }
    await PushNotificationService.showLocalCustomerAlert(
      type: 'customer_notify_zero_balance',
      title: '🎉 تصفير حساب عميل',
      message:
          'تم تسديد كامل ديون العميل "${customer.name}" وأصبح رصيد حسابه 0.00 د.ع',
      payload: customer.id,
      notificationId: SectionNotificationSupport.generateId(
        customer.id,
        'zero_cust',
      ),
    );
  }

  static Future<void> notifyUpdated(
    CustomerEntity customer, {
    String? createdBy,
  }) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'customers',
      'customer_notify_updated',
    )) {
      return;
    }
    if (await SectionNotificationSupport.isCurrentUserCreator(createdBy)) {
      return;
    }
    await PushNotificationService.showLocalCustomerAlert(
      type: 'customer_notify_updated',
      title: '✏️ تعديل بيانات عميل',
      message:
          'تم تحديث بيانات العميل "${customer.name}" (الدين الحالي: ${customer.totalDebt.toStringAsFixed(0)} د.ع)',
      payload: customer.id,
      notificationId: SectionNotificationSupport.generateId(
        customer.id,
        'upd_cust',
      ),
    );
  }

  static Future<void> notifyCreditLimitExceeded(
    CustomerEntity customer, {
    String? createdBy,
  }) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'customers',
      'customer_alert_credit_limit',
    )) {
      return;
    }
    final limit = customer.creditLimit ?? 0;
    await PushNotificationService.showLocalCustomerAlert(
      type: 'customer_alert_credit_limit',
      title: '🚨 تجاوز حد الائتمان',
      message:
          'العميل "${customer.name}" تجاوز سقف الائتمان المسموح (${limit.toStringAsFixed(0)} د.ع). الدين الحالي: ${customer.totalDebt.toStringAsFixed(0)} د.ع',
      payload: customer.id,
      notificationId: SectionNotificationSupport.generateId(
        customer.id,
        'limit_cust',
      ),
    );
  }

  static Future<void> _sendOrgNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    required Map<String, dynamic> data,
  }) async {
    // Recipient-specific section and type settings are evaluated server-side.
    await PushNotificationService.sendOrganizationNotification(
      organizationEmail: organizationEmail,
      title: title,
      body: body,
      type: type,
      actorEmail: actorEmail,
      data: data.map((key, value) => MapEntry(key, value.toString())),
    );
  }

  static Future<void> notifyCustomerCreated(
    CustomerEntity customer, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: customer.organizationEmail,
      title: '👤 تسجيل عميل جديد',
      body: 'تمت إضافة العميل "${customer.name}" بنجاح إلى سجل العملاء',
      type: 'customer_notify_new',
      actorEmail: actorEmail,
      data: {'customerId': customer.id, 'customer_id': customer.id},
    );
  }

  static Future<void> notifyCustomerCreatedOrg(
    CustomerEntity customer, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: customer.organizationEmail,
      title: '👤 تسجيل عميل جديد',
      body: 'تمت إضافة العميل "${customer.name}" إلى سجل العملاء',
      type: 'customer_created',
      actorEmail: actorEmail,
      data: {'customerId': customer.id, 'customer_id': customer.id},
    );
  }

  static Future<void> notifyCustomerUpdatedOrg(
    CustomerEntity customer, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: customer.organizationEmail,
      title: '✏️ تعديل بيانات عميل (${customer.name})',
      body:
          'تم تحديث بيانات العميل "${customer.name}" - رقم الهاتف: ${customer.phone}',
      type: 'customer_updated',
      actorEmail: actorEmail,
      data: {'customerId': customer.id, 'customer_id': customer.id},
    );
  }

  static Future<void> notifyCustomerZeroBalanceOrg(
    CustomerEntity customer, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: customer.organizationEmail,
      title: '🎉 تصفير حساب عميل',
      body:
          'تم تسديد كامل ديون العميل "${customer.name}" وأصبح رصيده ${customer.totalDebt.toStringAsFixed(0)} د.ع',
      type: 'customer_zero_balance',
      actorEmail: actorEmail,
      data: {'customerId': customer.id, 'customer_id': customer.id},
    );
  }

  static Future<void> notifyCustomerDeletedOrg({
    required String organizationEmail,
    required String customerId,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف عميل',
      body: 'تم حذف عميل من سجل العملاء',
      type: 'customer_deleted',
      actorEmail: actorEmail,
      data: {'customerId': customerId, 'customer_id': customerId},
    );
  }
}
