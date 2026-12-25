import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../email/email_normalization_service.dart';
import '../session_service.dart';
import 'notification_delivery_service.dart';
import 'notification_queue_service.dart';
import 'one_signal_notification_service.dart';
import '../settings_service.dart';
import 'notification_navigation_service.dart';
import '../../../features/subscriptions/domain/entities/subscription_entity.dart';
import '../../../features/subscriptions/subscription_feature.dart';

class PushNotificationService {
  static const String _scheduledOneSignalIdsKey =
      'scheduled_onesignal_notification_ids';
  static GlobalKey<NavigatorState>? _navigatorKey;
  static final List<Map<String, dynamic>> _pendingNotificationClicks = [];
  static StreamSubscription<User?>? _authStateSubscription;
  static bool _handlingNotificationClick = false;
  static bool _navigationReady = false;

  static void setNavigationReady(bool ready) {
    _navigationReady = ready;
    if (ready) unawaited(_processPendingNotificationClicks());
  }

  static void setNavigatorKey(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    unawaited(_processPendingNotificationClicks());
  }

  /// يفتح الصفحة الملائمة للإشعار بعد استعادة الجلسة وجاهزية الملاحة.
  static Future<void> handleNotificationClick(Map<String, dynamic> data) async {
    final type = data['type']?.toString().toLowerCase() ?? '';
    if (!_isRoutableNotificationType(type)) return;

    _pendingNotificationClicks.add(Map<String, dynamic>.from(data));
    _authStateSubscription ??= FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) {
      if (user == null) {
        _navigationReady = false;
      } else {
        unawaited(_processPendingNotificationClicks());
      }
    });
    await _processPendingNotificationClicks();
  }

  static bool _isRoutableNotificationType(String type) =>
      type.startsWith('subscription') ||
      type.startsWith('invoice') ||
      type.startsWith('customer') ||
      type.startsWith('inventory') ||
      type.startsWith('rental') ||
      type.startsWith('maintenance') ||
      type.startsWith('expense') ||
      type.startsWith('user');

  static Future<void> _processPendingNotificationClicks() async {
    if (_handlingNotificationClick ||
        _pendingNotificationClicks.isEmpty ||
        FirebaseAuth.instance.currentUser == null ||
        !_navigationReady ||
        _navigatorKey?.currentState == null) {
      return;
    }

    _handlingNotificationClick = true;
    try {
      while (_pendingNotificationClicks.isNotEmpty &&
          FirebaseAuth.instance.currentUser != null &&
          _navigationReady) {
        final data = _pendingNotificationClicks.removeAt(0);
        final navigator = _navigatorKey?.currentState;
        if (navigator == null || !navigator.mounted) return;
        await NotificationNavigationService.openNotificationTarget(
          navigator,
          data,
        );
      }
    } on Exception catch (_) {
      // فشل تحميل سجل الإشعار لا ينبغي أن يعطّل التطبيق.
    } finally {
      _handlingNotificationClick = false;
      if (_pendingNotificationClicks.isNotEmpty &&
          FirebaseAuth.instance.currentUser != null &&
          _navigationReady &&
          _navigatorKey?.currentState != null) {
        unawaited(_processPendingNotificationClicks());
      }
    }
  }

  static Future<void> initialize() async {
    await OneSignalNotificationService.initialize();
  }

  static Future<void> unregisterCurrentUserToken() async {
    await OneSignalNotificationService.unregisterCurrentDevice();
  }

  static Future<void>
  restoreCurrentUserNotificationsAfterSignOutFailure() async {
    await OneSignalNotificationService.restoreCurrentUserAfterSignOutFailure();
  }

  static Future<bool> sendOneSignalToCurrentDevice({
    required String title,
    required String message,
    String type = 'subscription_notify_new',
    int? notificationId,
    DateTime? scheduledDate,
    Map<String, String>? data,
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
    final typeKey = OneSignalNotificationService.notificationKeyForType(type);
    if (!(personalSettings['enableNotifications'] as bool? ?? false) ||
        !(personalSettings['enablePushNotifications'] as bool? ?? false) ||
        !(personalSettings[typeKey] as bool? ?? false)) {
      return false;
    }
    final globalSettings = await SettingsService.getNotificationSettings();
    if (!(globalSettings['enableNotifications'] as bool? ?? false) ||
        !(globalSettings['enablePushNotifications'] as bool? ?? false)) {
      return false;
    }
    final subscriptionId =
        await OneSignalNotificationService.getCurrentDevicePlayerId();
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
      data: data,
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
    String? organizationEmail,
  }) async {
    final effectiveUid = await _effectiveNotificationUid(uid);
    final user = FirebaseAuth.instance.currentUser;
    final effectiveEmail =
        organizationEmail ?? user?.email ?? await _switchedOrganizationEmail();
    if (effectiveUid == null ||
        effectiveEmail == null ||
        effectiveEmail.isEmpty) {
      return false;
    }
    final userSettings = await SettingsService.getUserNotificationSettings(
      effectiveUid,
      organizationEmail: effectiveEmail,
    );
    if (!(userSettings['enableNotifications'] as bool? ?? false) ||
        !(userSettings['enablePushNotifications'] as bool? ?? false)) {
      return false;
    }
    final categoryMasterKey = switch (section) {
      'customers' => 'enableCustomerEventNotifications',
      'users' => 'enableUserEventNotifications',
      _ => null,
    };
    if (categoryMasterKey != null &&
        !(userSettings[categoryMasterKey] as bool? ?? true)) {
      return false;
    }
    final typeKey = OneSignalNotificationService.notificationKeyForType(type);
    if (!(userSettings[typeKey] as bool? ?? false)) return false;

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
    return (sectionSettings[masterKey] as bool? ?? false) &&
        (sectionSettings[pushKey] as bool? ?? false);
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

  static Future<void> sendOrganizationNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    Map<String, String>? data,
    String? uid,
  }) async {
    final globalSettings = await SettingsService.getNotificationSettings();
    if (!(globalSettings['enableNotifications'] as bool? ?? false) ||
        !(globalSettings['enablePushNotifications'] as bool? ?? false)) {
      return;
    }
    await NotificationDeliveryService.sendToOrganization(
      orgEmail: organizationEmail,
      title: title,
      body: body,
      type: type,
      actorEmail: actorEmail,
      data: data,
      currentUserId: uid ?? await _effectiveNotificationUid(null),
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
          organizationEmail: effectiveOrganizationEmail,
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
          organizationEmail: effectiveOrganizationEmail,
        )) {
      return false;
    }
    if (user == null || effectiveOrganizationEmail == null) return false;
    final effectiveUid = effectiveNotificationUserId ?? user.uid;
    final orgEmail = effectiveOrganizationEmail;
    if (orgEmail.isEmpty) return false;
    final id =
        notificationId ??
        ((scheduledDate.millisecondsSinceEpoch ~/ 1000) & 0x7FFFFFFF);

    final effectiveDate = scheduledDate.isAfter(DateTime.now())
        ? scheduledDate
        : DateTime.now().add(const Duration(seconds: 1));
    final sent = await sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      notificationId: id,
      scheduledDate: effectiveDate,
      data: payload == null ? null : {'subscription_id': payload},
      uid: effectiveUid,
      organizationEmail: orgEmail,
    );
    // لا نسجل الإشعار المجدول كأنه وصل الآن؛ إيصالات التسليم تمنع إعادة
    // الجدولة بعد تعديل المستخدم لأيام التنبيه أو تعطيلها ثم تفعيلها.
    return sent;
  }

  static Future<bool> showLocalInventoryAlert({
    required String title,
    required String message,
    String type = 'inventory_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('inventory', type: type, uid: uid)) {
      return false;
    }
    return sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      data: payload == null ? null : {'product_id': payload},
      uid: uid,
    );
  }

  static Future<bool> showLocalMaintenanceAlert({
    required String title,
    required String message,
    String type = 'maintenance_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('maintenance', type: type, uid: uid)) {
      return false;
    }
    return sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      data: payload == null ? null : {'maintenance_id': payload},
      uid: uid,
    );
  }

  static Future<bool> showLocalRentalAlert({
    required String title,
    required String message,
    String type = 'rental_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('rentals', type: type, uid: uid)) {
      return false;
    }
    return sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      data: payload == null ? null : {'rental_id': payload},
      uid: uid,
    );
  }

  static Future<bool> showLocalInvoiceAlert({
    required String title,
    required String message,
    String type = 'invoice_notify_new',
    int? notificationId,
    String? payload,
  }) async {
    if (!await _isOneSignalAlertEnabled('invoices', type: type)) return false;
    return sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      data: payload == null ? null : {'invoice_id': payload},
    );
  }

  static Future<bool> showLocalExpenseAlert({
    required String title,
    required String message,
    String type = 'expenses_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('expenses', type: type, uid: uid)) {
      return false;
    }
    return sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      data: payload == null ? null : {'expense_id': payload},
      uid: uid,
    );
  }

  static Future<bool> showLocalCustomerAlert({
    required String title,
    required String message,
    String type = 'customer_notify_new',
    int? notificationId,
    String? payload,
    String? uid,
  }) async {
    if (!await _isOneSignalAlertEnabled('customers', type: type, uid: uid)) {
      return false;
    }
    return sendOneSignalToCurrentDevice(
      title: title,
      message: message,
      type: type,
      data: payload == null ? null : {'customer_id': payload},
      uid: uid,
    );
  }

  static Future<bool> cancelScheduledSubscriptionAlert(
    int notificationId,
  ) async {
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final authenticatedUid = FirebaseAuth.instance.currentUser?.uid;
    final candidateUids = <String>{
      if (switchedUid?.isNotEmpty == true) switchedUid!,
      if (authenticatedUid?.isNotEmpty == true) authenticatedUid!,
    };
    var allCanceled = true;
    for (final uid in candidateUids) {
      final key = '${_scheduledOneSignalIdsKey}_$uid';
      final entries = List<String>.from(
        SettingsService.getStringList(key) ?? const [],
      );
      final matching = entries
          .where((entry) => entry.startsWith('$notificationId:'))
          .toList();
      for (final entry in matching) {
        final messageId = entry.substring(notificationId.toString().length + 1);
        final canceled =
            await OneSignalNotificationService.cancelScheduledNotification(
              messageId,
              uid: uid,
            );
        if (canceled) {
          entries.remove(entry);
        } else {
          allCanceled = false;
        }
      }
      if (matching.isNotEmpty) {
        await SettingsService.setStringList(key, entries);
      }
    }
    return allCanceled;
  }

  static Future<List<int>> pendingLocalNotificationIds() async => const <int>[];

  static Future<bool> enqueueNotification({
    required String title,
    required String body,
    required String type,
    required DateTime scheduledAt,
    Map<String, String>? data,
    String? uid,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final emailService = EmailNormalizationService();
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveUid =
        uid ?? (switchedUid?.isNotEmpty == true ? switchedUid! : user.uid);
    final effectiveEmail = user.email;
    if (effectiveEmail == null || effectiveEmail.isEmpty) return false;
    final normalizedEmail = emailService.normalize(effectiveEmail);
    final notificationData = <String, String>{
      for (final entry in (data ?? const <String, String>{}).entries)
        entry.key: entry.value,
      'organization_email': normalizedEmail,
    };

    final typeKey = OneSignalNotificationService.notificationKeyForType(type);
    final isPersonalSubscriptionAlert =
        type == 'subscription_alert_expired' ||
        type == 'subscription_alert_expiring_soon';
    if (isPersonalSubscriptionAlert) {
      final notificationSettings =
          await SettingsService.getUserNotificationSettings(
            effectiveUid,
            organizationEmail: normalizedEmail,
          );
      if (!(notificationSettings['enableNotifications'] as bool? ?? false) ||
          !(notificationSettings['enablePushNotifications'] as bool? ??
              false) ||
          !(notificationSettings[typeKey] as bool? ?? false)) {
        return false;
      }
      final globalSettings = await SettingsService.getNotificationSettings();
      if (!(globalSettings['enableNotifications'] as bool? ?? false) ||
          !(globalSettings['enablePushNotifications'] as bool? ?? false)) {
        return false;
      }
    }

    // Subscription expiry reminders are personal reminders, not organization
    // announcements. Deliver them only to this user's registered device; the
    // organization callable does not accept these alert preference keys.
    if (type == 'subscription_alert_expired' ||
        type == 'subscription_alert_expiring_soon') {
      return sendOneSignalToCurrentDevice(
        title: title,
        message: body,
        type: type,
        scheduledDate: scheduledAt.isAfter(DateTime.now()) ? scheduledAt : null,
        data: notificationData,
        uid: effectiveUid,
        organizationEmail: normalizedEmail,
      );
    }

    // Deliver via the authenticated server callable. The old Firestore queue
    // had no deployed worker, so these reminders stayed pending indefinitely.
    final result =
        await OneSignalNotificationService.sendOrganizationNotification(
          organizationEmail: normalizedEmail,
          title: title,
          body: body,
          type: type,
          actorEmail: effectiveEmail,
          data: notificationData,
          currentUserId: effectiveUid,
          scheduledDate: scheduledAt.isAfter(DateTime.now())
              ? scheduledAt
              : null,
        );
    final sent = result['sent'];
    return sent is num && sent > 0;
  }

  static Future<String> _getCurrentDeviceId() async {
    return SettingsService.getDeviceId();
  }
}
