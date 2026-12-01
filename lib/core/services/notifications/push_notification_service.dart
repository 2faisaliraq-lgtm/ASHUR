import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../email/email_normalization_service.dart';
import '../session_service.dart';
import 'notification_delivery_service.dart';
import 'notification_queue_service.dart';
import 'one_signal_notification_service.dart';
import '../settings_service.dart';

class PushNotificationService {
  static const String _scheduledOneSignalIdsKey =
      'scheduled_onesignal_notification_ids';

  static void setNavigatorKey(GlobalKey<NavigatorState> navigatorKey) {}

  static Future<void> initialize() async {
    await OneSignalNotificationService.initialize();
  }

  static Future<void> unregisterCurrentUserToken() async {
    // Device subscriptions are maintained by the OneSignal SDK.
  }

  static Future<bool> sendOneSignalToCurrentDevice({
    required String title,
    required String message,
    String type = 'subscription_notify_new',
    int? notificationId,
    DateTime? scheduledDate,
    String? uid,
    String? organizationEmail,
  }) async {
    await OneSignalNotificationService.initialize();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveUid =
        uid ?? (switchedUid?.isNotEmpty == true ? switchedUid! : user.uid);
    final effectiveEmail = organizationEmail ?? user.email;
    if (effectiveEmail == null || effectiveEmail.isEmpty) return false;
    final personalSettings = await SettingsService.getUserNotificationSettings(
      effectiveUid,
      organizationEmail: effectiveEmail,
    );
    if (!(personalSettings['enableNotifications'] as bool? ?? false) ||
        !(personalSettings['enablePushNotifications'] as bool? ?? false)) {
      return false;
    }
    final subscriptionId =
        await OneSignalNotificationService.getCurrentUserPlayerId(
          effectiveUid,
          organizationEmail: effectiveEmail,
        );
    if (subscriptionId == null || subscriptionId.isEmpty) {
      return false;
    }

    final messageId = await OneSignalNotificationService.sendToCurrentDevice(
      title: title,
      body: message,
      type: type,
      subscriptionId: subscriptionId,
      scheduledDate: scheduledDate,
      notificationId: notificationId,
      uid: effectiveUid,
      organizationEmail: effectiveEmail,
    );
    if (scheduledDate != null && messageId == null) return false;
    if (scheduledDate != null && notificationId != null && messageId != null) {
      final key = '${_scheduledOneSignalIdsKey}_$effectiveUid';
      final entries = List<String>.from(
        SettingsService.getStringList(key) ?? const [],
      );
      entries.removeWhere((entry) => entry.startsWith('$notificationId:'));
      entries.add('$notificationId:$messageId');
      await SettingsService.setStringList(key, entries);
    }
    return scheduledDate == null || messageId != null;
  }

  static Future<bool> _isOneSignalAlertEnabled(
    String section, {
    required String type,
    String? uid,
  }) async {
    final effectiveUid = await _effectiveNotificationUid(uid);
    final user = FirebaseAuth.instance.currentUser;
    final userSettings = effectiveUid == null
        ? <String, dynamic>{}
        : await SettingsService.getUserNotificationSettings(
            effectiveUid,
            organizationEmail:
                user?.email ?? await _switchedOrganizationEmail(),
          );
    if (!(userSettings['enableNotifications'] as bool? ?? false) ||
        !(userSettings['enablePushNotifications'] as bool? ?? false)) {
      return false;
    }
    final typeKey = OneSignalNotificationService.notificationKeyForType(type);
    if (!(userSettings[typeKey] as bool? ?? false)) return false;

    final globalSettings = await SettingsService.getNotificationSettings();
    if (!(globalSettings['enableNotifications'] as bool? ?? false) ||
        !(globalSettings['enablePushNotifications'] as bool? ?? false)) {
      return false;
    }

    final sectionSettings = switch (section) {
      'invoices' => await SettingsService.getInvoiceSettings(),
      'inventory' => await SettingsService.getInventorySettings(),
      'customers' => await SettingsService.getCustomerSettings(),
      'maintenance' => await SettingsService.getMaintenanceSettings(),
      'rentals' => await SettingsService.getRentalSettings(),
      'expenses' => await SettingsService.getExpensesSettings(),
      'subscriptions' => await SettingsService.getSubscriptionSettings(),
      _ => null,
    };
    if (sectionSettings == null) return true;

    final masterKey = switch (section) {
      'invoices' => 'invoiceAlertsEnabled',
      'inventory' => 'inventoryAlertsEnabled',
      'customers' => 'customerAlertsEnabled',
      'maintenance' => 'maintenanceAlertsEnabled',
      'rentals' => 'rentalAlertsEnabled',
      'expenses' => 'expensesAlertsEnabled',
      'subscriptions' => 'subscriptionAlertsEnabled',
      _ => '',
    };
    final pushKey = switch (section) {
      'invoices' => 'invoiceAlertPushEnabled',
      'inventory' => 'inventoryAlertPushEnabled',
      'customers' => 'customerAlertPushEnabled',
      'maintenance' => 'maintenanceAlertPushEnabled',
      'rentals' => 'rentalAlertPushEnabled',
      'expenses' => 'expensesAlertPushEnabled',
      'subscriptions' => 'subscriptionAlertPushEnabled',
      _ => '',
    };
    return _sectionAlertEnabled(sectionSettings, masterKey, pushKey);
  }

  static Future<String?> _effectiveNotificationUid(String? uid) async {
    if (uid != null && uid.isNotEmpty) return uid;
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    if (switchedUid?.isNotEmpty == true) return switchedUid;
    return FirebaseAuth.instance.currentUser?.uid;
  }

  static Future<String?> _switchedOrganizationEmail() async {
    final switchedUser = await SessionService.getSwitchedUser();
    final email = switchedUser?['email']?.toString();
    return email?.isNotEmpty == true ? email : null;
  }

  static bool _sectionAlertEnabled(
    Map<String, dynamic> settings,
    String masterKey,
    String pushKey,
  ) =>
      (settings[masterKey] as bool? ?? false) &&
      (settings[pushKey] as bool? ?? false);

  static Future<bool> _isOrganizationPushEnabled(
    String type, {
    String? uid,
  }) async {
    final switchedUid = await _effectiveNotificationUid(uid);
    final user = FirebaseAuth.instance.currentUser;
    final personalSettings = switchedUid == null
        ? <String, dynamic>{}
        : await SettingsService.getUserNotificationSettings(
            switchedUid,
            organizationEmail:
                user?.email ?? await _switchedOrganizationEmail(),
          );
    if (!(personalSettings['enableNotifications'] as bool? ?? false) ||
        !(personalSettings['enablePushNotifications'] as bool? ?? false)) {
      return false;
    }

    final globalSettings = await SettingsService.getNotificationSettings();
    if (!(globalSettings['enableNotifications'] as bool? ?? false) ||
        !(globalSettings['enablePushNotifications'] as bool? ?? false)) {
      return false;
    }

    // ✅ فحص إعدادات النوع الشخصية للمستخدم الفعلي.
    if (switchedUid != null) {
      final userSettings = personalSettings;
      final typeKey = OneSignalNotificationService.notificationKeyForType(type);
      if (!(userSettings[typeKey] as bool? ?? false)) return false;
    }

    final sectionKey = switch (type) {
      'invoice_overdue' ||
      'invoice_unpaid' ||
      'invoice_created' ||
      'invoice_updated' ||
      'invoice_deleted' ||
      'invoice_paid' ||
      'invoice_cash' => 'invoices',
      'inventory_out_of_stock' ||
      'inventory_low_stock' ||
      'inventory_product_created' ||
      'inventory_product_deleted' ||
      'inventory_quantity_updated' => 'inventory',
      'customer_credit_limit' ||
      'customer_high_debt' ||
      'customer_created' ||
      'customer_updated' ||
      'customer_deleted' ||
      'customer_zero_balance' ||
      'customer_cash_invoice' => 'customers',
      'maintenance_urgent' ||
      'maintenance_overdue' ||
      'maintenance_created' ||
      'maintenance_updated' ||
      'maintenance_deleted' ||
      'maintenance_completed' => 'maintenance',
      'rental_expired' ||
      'rental_expiring_soon' ||
      'rental_created' ||
      'rental_updated' ||
      'rental_deleted' ||
      'rental_returned' => 'rentals',
      'expense_pending' ||
      'expense_created' ||
      'expense_updated' ||
      'expense_deleted' => 'expenses',
      'subscription_created' ||
      'subscription_updated' ||
      'subscription_deleted' ||
      'subscription_renewed' => 'subscriptions',
      _ => null,
    };
    if (sectionKey == null) return true;

    final section = switch (sectionKey) {
      'invoices' => await SettingsService.getInvoiceSettings(),
      'inventory' => await SettingsService.getInventorySettings(),
      'customers' => await SettingsService.getCustomerSettings(),
      'maintenance' => await SettingsService.getMaintenanceSettings(),
      'rentals' => await SettingsService.getRentalSettings(),
      'expenses' => await SettingsService.getExpensesSettings(),
      'subscriptions' => await SettingsService.getSubscriptionSettings(),
      _ => null,
    };
    if (section == null) return true;

    final masterKey = switch (sectionKey) {
      'invoices' => 'invoiceAlertsEnabled',
      'inventory' => 'inventoryAlertsEnabled',
      'customers' => 'customerAlertsEnabled',
      'maintenance' => 'maintenanceAlertsEnabled',
      'rentals' => 'rentalAlertsEnabled',
      'expenses' => 'expensesAlertsEnabled',
      'subscriptions' => 'subscriptionAlertsEnabled',
      _ => '',
    };
    final pushKey = switch (sectionKey) {
      'invoices' => 'invoiceAlertPushEnabled',
      'inventory' => 'inventoryAlertPushEnabled',
      'customers' => 'customerAlertPushEnabled',
      'maintenance' => 'maintenanceAlertPushEnabled',
      'rentals' => 'rentalAlertPushEnabled',
      'expenses' => 'expensesAlertPushEnabled',
      'subscriptions' => 'subscriptionAlertPushEnabled',
      _ => '',
    };
    final typeKey = switch (type) {
      'invoice_overdue' => 'invoiceAlertOverdueEnabled',
      'invoice_unpaid' => 'invoiceAlertUnpaidEnabled',
      'customer_credit_limit' => 'customerAlertCreditLimitEnabled',
      'customer_high_debt' => 'customerAlertOverdueCreditEnabled',
      'inventory_out_of_stock' => 'inventoryAlertOutOfStockEnabled',
      'inventory_low_stock' => 'inventoryAlertLowStockEnabled',
      'maintenance_urgent' => 'maintenanceAlertUpcomingEnabled',
      'maintenance_overdue' => 'maintenanceAlertOverdueEnabled',
      'rental_expired' => 'rentalAlertOverdueEnabled',
      'rental_expiring_soon' => 'rentalAlertExpiringEnabled',
      'expense_pending' => 'expenses_alert_pending',
      'invoice_created' => 'invoice_notify_new',
      'invoice_updated' => 'invoice_notify_updated',
      'invoice_deleted' => 'invoice_notify_deleted',
      'invoice_paid' => 'invoice_notify_paid',
      'invoice_cash' => 'invoice_notify_cash',
      'customer_cash_invoice' => 'customer_notify_cash_invoice',
      'inventory_product_created' => 'inventory_notify_new',
      'inventory_product_deleted' => 'inventory_notify_deleted',
      'inventory_quantity_updated' => 'inventory_notify_quantity_update',
      'customer_created' => 'customer_notify_new',
      'customer_updated' => 'customer_notify_updated',
      'customer_deleted' => 'customer_notify_deleted',
      'customer_zero_balance' => 'customer_notify_zero_balance',
      'maintenance_created' => 'maintenance_notify_new',
      'maintenance_updated' => 'maintenance_notify_updated',
      'maintenance_deleted' => 'maintenance_notify_deleted',
      'maintenance_completed' => 'maintenance_notify_completed',
      'rental_created' => 'rental_notify_new',
      'rental_updated' => 'rental_notify_updated',
      'rental_deleted' => 'rental_notify_deleted',
      'rental_returned' => 'rental_notify_returned',
      'expense_created' => 'expenses_notify_new',
      'expense_updated' => 'expenses_notify_updated',
      'expense_deleted' => 'expenses_notify_deleted',
      'subscription_created' => 'subscription_notify_new',
      'subscription_updated' => 'subscription_notify_updated',
      'subscription_deleted' => 'subscription_notify_deleted',
      'subscription_renewed' => 'subscription_notify_renewed',
      _ => null,
    };
    return (section[masterKey] as bool? ?? false) &&
        (section[pushKey] as bool? ?? false) &&
        (typeKey == null ||
            await SettingsService.isNotificationTypeEnabled(typeKey));
  }

  static Future<void> sendOrganizationNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    Map<String, String>? data,
    String? uid,
  }) async {
    if (!await _isOrganizationPushEnabled(type, uid: uid)) return;
    await NotificationDeliveryService.sendToOrganization(
      orgEmail: organizationEmail,
      title: title,
      body: body,
      type: type,
      actorEmail: actorEmail,
      data: data,
      currentUserId: uid ?? await _effectiveNotificationUid(null),
      respectUserSettings: true,
    );
  }

  static Future<void> showLocalSubscriptionAlert({
    required String title,
    required String message,
    String type = 'subscription_notify_new',
    int? notificationId,
    String? payload,
    bool respectSettings = true,
    String? uid,
    String? organizationEmail,
  }) async {
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveNotificationUserId =
        uid ??
        (switchedUid?.isNotEmpty == true
            ? switchedUid
            : FirebaseAuth.instance.currentUser?.uid);
    final user = FirebaseAuth.instance.currentUser;
    final effectiveOrganizationEmail = user?.email ?? organizationEmail;
    final alertType = type;
    if (respectSettings &&
        !await _isOneSignalAlertEnabled(
          'subscriptions',
          type: alertType,
          uid: effectiveNotificationUserId,
        )) {
      return;
    }
    if (user == null || effectiveOrganizationEmail == null) return;
    final effectiveUid = effectiveNotificationUserId ?? user.uid;
    final orgEmail = effectiveOrganizationEmail;
    if (orgEmail.isEmpty) return;
    final deviceId = await _getCurrentDeviceId();
    final notifId = notificationId?.toString() ?? '$title:$message';
    bool alreadySent;
    try {
      alreadySent =
          await NotificationQueueService.hasDeviceReceived(
            orgEmail: orgEmail,
            notificationId: notifId,
            deviceId: deviceId,
          ) ||
          await NotificationQueueService.hasUserReceived(
            orgEmail: orgEmail,
            notificationId: notifId,
            userId: effectiveUid,
          );
    } on FirebaseException catch (error) {
      if (error.code != 'not-found') rethrow;
      alreadySent = false;
    }
    if (alreadySent) return;

    final sent = await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      notificationId: notificationId,
      scheduledDate: DateTime.now().add(const Duration(seconds: 1)),
      uid: effectiveUid,
      organizationEmail: orgEmail,
    );
    if (!sent) return;
    await NotificationQueueService.recordDeviceReceipt(
      orgEmail: orgEmail,
      notificationId: notifId,
      deviceId: deviceId,
      userId: effectiveUid,
    );
    await NotificationQueueService.recordUserReceipt(
      orgEmail: orgEmail,
      notificationId: notifId,
      userId: effectiveUid,
      deviceId: deviceId,
    );
  }

  static Future<bool> scheduleLocalSubscriptionAlert({
    required String title,
    required String message,
    required DateTime scheduledDate,
    String type = 'subscription_alert_expiring_soon',
    int? notificationId,
    String? payload,
    bool respectSettings = true,
    String? uid,
    String? organizationEmail,
  }) async {
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveNotificationUserId =
        uid ??
        (switchedUid?.isNotEmpty == true
            ? switchedUid
            : FirebaseAuth.instance.currentUser?.uid);
    final user = FirebaseAuth.instance.currentUser;
    final effectiveOrganizationEmail = user?.email ?? organizationEmail;
    if (respectSettings &&
        !await _isOneSignalAlertEnabled(
          'subscriptions',
          type: type,
          uid: effectiveNotificationUserId,
        )) {
      return false;
    }
    if (user == null || effectiveOrganizationEmail == null) return false;
    final effectiveUid = effectiveNotificationUserId ?? user.uid;
    final orgEmail = effectiveOrganizationEmail;
    if (orgEmail.isEmpty) return false;
    final deviceId = await _getCurrentDeviceId();
    final id =
        notificationId ??
        ((scheduledDate.millisecondsSinceEpoch ~/ 1000) & 0x7FFFFFFF);
    final notifId = id.toString();
    bool alreadySent;
    try {
      alreadySent =
          await NotificationQueueService.hasDeviceReceived(
            orgEmail: orgEmail,
            notificationId: notifId,
            deviceId: deviceId,
          ) ||
          await NotificationQueueService.hasUserReceived(
            orgEmail: orgEmail,
            notificationId: notifId,
            userId: effectiveUid,
          );
    } on FirebaseException catch (error) {
      if (error.code != 'not-found') rethrow;
      alreadySent = false;
    }
    if (alreadySent) return false;

    final effectiveDate = scheduledDate.isAfter(DateTime.now())
        ? scheduledDate
        : DateTime.now().add(const Duration(seconds: 1));
    final sent = await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      notificationId: id,
      scheduledDate: effectiveDate,
      uid: effectiveUid,
      organizationEmail: orgEmail,
    );
    if (!sent) return false;
    await NotificationQueueService.recordDeviceReceipt(
      orgEmail: orgEmail,
      notificationId: notifId,
      deviceId: deviceId,
      userId: effectiveUid,
    );
    await NotificationQueueService.recordUserReceipt(
      orgEmail: orgEmail,
      notificationId: notifId,
      userId: effectiveUid,
      deviceId: deviceId,
    );
    return true;
  }

  static Future<void> showLocalInventoryAlert({
    required String title,
    required String message,
    String type = 'inventory_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('inventory', type: type, uid: uid)) {
      return;
    }
    await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
    );
  }

  static Future<void> showLocalMaintenanceAlert({
    required String title,
    required String message,
    String type = 'maintenance_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('maintenance', type: type, uid: uid)) {
      return;
    }
    await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
    );
  }

  static Future<void> showLocalRentalAlert({
    required String title,
    required String message,
    String type = 'rental_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('rentals', type: type, uid: uid)) {
      return;
    }
    await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
    );
  }

  static Future<void> showLocalInvoiceAlert({
    required String title,
    required String message,
    String type = 'invoice_notify_new',
    int? notificationId,
    String? payload,
  }) async {
    if (!await _isOneSignalAlertEnabled('invoices', type: type)) return;
    await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
    );
  }

  static Future<void> showLocalExpenseAlert({
    required String title,
    required String message,
    String type = 'expenses_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('expenses', type: type, uid: uid)) {
      return;
    }
    await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
    );
  }

  static Future<void> showLocalCustomerAlert({
    required String title,
    required String message,
    String type = 'customer_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('customers', type: type, uid: uid)) {
      return;
    }
    await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
    );
  }

  static Future<void> cancelScheduledSubscriptionAlert(
    int notificationId,
  ) async {
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveUid = switchedUid?.isNotEmpty == true
        ? switchedUid!
        : FirebaseAuth.instance.currentUser?.uid;
    final key = '${_scheduledOneSignalIdsKey}_${effectiveUid ?? 'default'}';
    final entries = List<String>.from(
      SettingsService.getStringList(key) ?? const [],
    );
    final matching = entries
        .where((entry) => entry.startsWith('$notificationId:'))
        .toList();
    for (final entry in matching) {
      final messageId = entry.substring(notificationId.toString().length + 1);
      try {
        await OneSignalNotificationService.cancelScheduledNotification(
          messageId,
        );
      } on Exception catch (_) {
        // إلغاء الإشعار المجدول لا يوقف تحديث القائمة.
      }
      entries.remove(entry);
    }
    await SettingsService.setStringList(key, entries);
  }

  static Future<List<int>> pendingLocalNotificationIds() async => const <int>[];

  static Future<void> enqueueNotification({
    required String title,
    required String body,
    required String type,
    required DateTime scheduledAt,
    Map<String, String>? data,
    String? uid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final emailService = EmailNormalizationService();
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveUid =
        uid ?? (switchedUid?.isNotEmpty == true ? switchedUid! : user.uid);
    final effectiveEmail = user.email;
    if (effectiveEmail == null || effectiveEmail.isEmpty) return;
    final normalizedEmail = emailService.normalize(effectiveEmail);
    final notificationData = <String, String>{
      for (final entry in (data ?? const <String, String>{}).entries)
        entry.key: entry.value,
      'organization_email': normalizedEmail,
    };

    final typeKey = OneSignalNotificationService.notificationKeyForType(type);
    final notificationSettings =
        await SettingsService.getUserNotificationSettings(
          effectiveUid,
          organizationEmail: normalizedEmail,
        );
    if (!(notificationSettings['enableNotifications'] as bool? ?? false) ||
        !(notificationSettings['enablePushNotifications'] as bool? ?? false) ||
        !(notificationSettings[typeKey] as bool? ?? false)) {
      return;
    }
    final globalSettings = await SettingsService.getNotificationSettings();
    if (!(globalSettings['enableNotifications'] as bool? ?? false) ||
        !(globalSettings['enablePushNotifications'] as bool? ?? false)) {
      return;
    }

    // Subscription expiry reminders are personal reminders, not organization
    // announcements. Deliver them only to this user's registered device; the
    // organization callable does not accept these alert preference keys.
    if (type == 'subscription_alert_expired' ||
        type == 'subscription_alert_expiring_soon') {
      await sendOneSignalToCurrentDevice(
        title: title,
        message: body,
        type: type,
        scheduledDate: scheduledAt.isAfter(DateTime.now()) ? scheduledAt : null,
        uid: effectiveUid,
        organizationEmail: normalizedEmail,
      );
      return;
    }

    // Deliver via the authenticated server callable. The old Firestore queue
    // had no deployed worker, so these reminders stayed pending indefinitely.
    await OneSignalNotificationService.sendOrganizationNotification(
      organizationEmail: normalizedEmail,
      title: title,
      body: body,
      type: type,
      actorEmail: effectiveEmail,
      data: notificationData,
      currentUserId: effectiveUid,
      scheduledDate: scheduledAt.isAfter(DateTime.now()) ? scheduledAt : null,
    );
  }

  static Future<String> _getCurrentDeviceId() async {
    return SettingsService.getDeviceId();
  }
}
