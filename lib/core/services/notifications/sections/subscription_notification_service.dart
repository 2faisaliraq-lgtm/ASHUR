import 'package:ashur/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../session_service.dart';
import '../../settings_service.dart';
import '../push_notification_service.dart';
import '../section_notification_service.dart';
import 'section_notification_support.dart';

/// Handles subscription notifications and their expiration reminders in one place.
class SubscriptionSectionNotificationService {
  SubscriptionSectionNotificationService._();

  static const int defaultWarningDays = 7;
  static const String _shownNotificationsKey =
      'shown_subscription_notifications';
  static const String _scheduledNotificationIdsPrefix =
      'scheduled_subscription_notification_ids_';
  static bool _timezonesInitialized = false;

  static Future<void> checkAndNotifyExpiringSoon(
    List<SubscriptionEntity> subscriptions,
  ) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'subscriptions',
      'subscription_notify_new',
      checkUserMaster: false,
    )) {
      return;
    }
    await _checkAndNotifyExpiringSoon(subscriptions);
  }

  static Future<void> notifyNewSubscription(
    SubscriptionEntity subscription, {
    String? actorUid,
  }) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'subscriptions',
      'subscription_notify_new',
    )) {
      return;
    }
    if (actorUid != null &&
        actorUid == FirebaseAuth.instance.currentUser?.uid) {
      return;
    }
    await PushNotificationService.enqueueNotification(
      title: 'اشتراك جديد',
      body:
          'تم إنشاء اشتراك جديد لـ ${subscription.customerName ?? 'المشترك'}.',
      type: 'subscription_notify_new',
      scheduledAt: DateTime.now(),
      data: {'subscription_id': subscription.id},
    );
  }

  static Future<void> notifyRenewedSubscription(
    SubscriptionEntity subscription, {
    String? actorUid,
  }) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'subscriptions',
      'subscription_notify_renewed',
    )) {
      return;
    }
    if (actorUid != null &&
        actorUid == FirebaseAuth.instance.currentUser?.uid) {
      return;
    }
    await PushNotificationService.enqueueNotification(
      title: 'تم تجديد الاشتراك',
      body: 'تم تجديد اشتراك ${subscription.customerName ?? 'المشترك'} بنجاح.',
      type: 'subscription_notify_renewed',
      scheduledAt: DateTime.now(),
      data: {'subscription_id': subscription.id},
    );
  }

  static Future<void> cancelSubscriptionNotifications(String subscriptionId) =>
      _cancelScheduledNotifications(subscriptionId);

  static Future<void> _checkAndNotifyExpiringSoon(
    List<SubscriptionEntity> subscriptions,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    final userSettings = user == null
        ? <String, dynamic>{}
        : await SettingsService.getUserNotificationSettings(user.uid);
    final settings = await SettingsService.getSubscriptionSettings();
    if (!(settings['subscriptionAlertsEnabled'] as bool? ?? false) ||
        !(settings['subscriptionAlertLocalEnabled'] as bool? ?? true) ||
        !(userSettings['enableNotifications'] as bool? ?? true) ||
        !(userSettings['enablePushNotifications'] as bool? ?? true)) {
      await _cancelAllForSubscriptions(subscriptions);
      return;
    }

    final now = _localNow();
    final today = DateTime(now.year, now.month, now.day);
    final deviceKey = await _shownNotificationsStorageKey();
    final userKey = await _userNotificationsStorageKey();
    await SettingsService.ensurePreferencesInitialized();
    final shown = <String>{
      ...?SettingsService.getStringList(deviceKey),
      ...?SettingsService.getStringList(userKey),
    };
    final configuredDays = settings['subscriptionWarningDays'] is List
        ? (settings['subscriptionWarningDays'] as List)
              .map((day) => int.tryParse(day.toString()) ?? 0)
              .where((day) => day > 0)
              .toSet()
        : <int>{1, 2, 3};
    final userWarningDays = userSettings['warningDays'] as List<dynamic>?;
    final warningDays = userWarningDays == null
        ? configuredDays
        : userWarningDays
              .map((day) => int.tryParse(day.toString()) ?? 0)
              .where((day) => day > 0)
              .toSet();

    for (final subscription in subscriptions) {
      if (subscription.status == 'cancelled' ||
          subscription.status == 'suspended' ||
          subscription.status == 'pending') {
        await _cancelScheduledNotifications(subscription.id);
        continue;
      }
      final endDate = _normalizeDate(subscription.endDate);
      final daysRemaining = endDate.difference(today).inDays;
      if (subscription.status == 'expired' || daysRemaining < 0) {
        if (!(settings['subscriptionAlertExpiredEnabled'] as bool? ?? false) ||
            !(settings['subscriptionAlertPushEnabled'] as bool? ?? true) ||
            ((userSettings['subscription_alert_expired'] as bool?) == false)) {
          continue;
        }
        final key = 'expired_${subscription.id}_${_dateKey(endDate)}';
        if (shown.contains(key)) continue;
        await PushNotificationService.enqueueNotification(
          title: 'انتهى الاشتراك',
          body:
              'انتهى اشتراك ${subscription.customerName ?? 'المشترك'} بتاريخ ${_formatDate(endDate)}. يرجى مراجعة التجديد.',
          type: 'subscription_alert_expired',
          scheduledAt: DateTime.now(),
          data: {'subscription_id': subscription.id},
        );
        shown.add(key);
        continue;
      }

      if (subscription.status != 'active' ||
          !(settings['subscriptionAlertRenewalEnabled'] as bool? ?? false) ||
          !(settings['subscriptionAlertPushEnabled'] as bool? ?? true) ||
          ((userSettings['subscription_alert_expiring_soon'] as bool?) ==
              false)) {
        continue;
      }
      for (final daysBefore in warningDays) {
        if (daysRemaining != daysBefore) continue;
        final key =
            'expiring_${subscription.id}_${_dateKey(endDate)}_$daysBefore';
        if (shown.contains(key)) continue;
        final notificationId = _generateNotificationId(subscription.id, key);
        final scheduledAt = DateTime(
          endDate.year,
          endDate.month,
          endDate.day,
          settings['subscriptionDefaultHour'] as int? ?? 9,
          settings['subscriptionDefaultMinute'] as int? ?? 0,
        );
        final scheduled =
            await PushNotificationService.scheduleLocalSubscriptionAlert(
              notificationId: notificationId,
              title: 'اشتراك سينتهي قريباً',
              message:
                  'اشتراك ${subscription.customerName ?? 'المشترك'} سينتهي خلال $daysBefore يوم. يرجى مراجعة التجديد.',
              scheduledDate: scheduledAt.isBefore(DateTime.now())
                  ? DateTime.now().add(const Duration(seconds: 2))
                  : scheduledAt,
            );
        if (!scheduled) continue;
        shown.add(key);
        final idsKey = await _scheduledIdsKey(subscription.id);
        final ids = List<String>.from(
          SettingsService.getStringList(idsKey) ?? const [],
        );
        if (!ids.contains(notificationId.toString())) {
          ids.add(notificationId.toString());
          await SettingsService.setStringList(idsKey, ids);
        }
      }
    }

    await SettingsService.setStringList(deviceKey, shown.toList());
    await SettingsService.setStringList(userKey, shown.toList());
  }

  static void _ensureTimezonesInitialized() {
    if (_timezonesInitialized) return;
    tzdata.initializeTimeZones();
    _timezonesInitialized = true;
  }

  static Future<String> _scheduledIdsKey(String subscriptionId) async =>
      '${await _shownNotificationsStorageKey()}_$_scheduledNotificationIdsPrefix$subscriptionId';

  static Future<void> _cancelScheduledNotifications(
    String subscriptionId,
  ) async {
    final key = await _scheduledIdsKey(subscriptionId);
    final ids = SettingsService.getStringList(key) ?? const <String>[];
    for (final id in ids) {
      final parsed = int.tryParse(id);
      if (parsed != null) {
        await PushNotificationService.cancelScheduledSubscriptionAlert(parsed);
      }
    }
    await SettingsService.setStringList(key, []);
  }

  static Future<void> _cancelAllForSubscriptions(
    Iterable<SubscriptionEntity> subscriptions,
  ) async {
    for (final subscription in subscriptions) {
      await _cancelScheduledNotifications(subscription.id);
    }
  }

  static Future<String> _shownNotificationsStorageKey() async {
    final deviceId = await SettingsService.getDeviceId();
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedId = switchedUser?['id']?.toString();
    final userId =
        FirebaseAuth.instance.currentUser?.uid ??
        (switchedId?.isNotEmpty == true ? switchedId! : 'default');
    return '${_shownNotificationsKey}_${deviceId}_$userId';
  }

  static Future<String> _userNotificationsStorageKey() async {
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedId = switchedUser?['id']?.toString();
    final userId =
        FirebaseAuth.instance.currentUser?.uid ??
        (switchedId?.isNotEmpty == true ? switchedId! : 'default');
    return '${_shownNotificationsKey}_user_$userId';
  }

  static int _generateNotificationId(String targetId, String prefix) {
    final value = '$prefix:$targetId';
    var hash = 0;
    for (final unit in value.codeUnits) {
      hash = ((hash << 5) - hash + unit) & 0x7FFFFFFF;
    }
    return hash;
  }

  static DateTime _normalizeDate(DateTime date) {
    final local = date.isUtc ? date.toLocal() : date;
    return DateTime(local.year, local.month, local.day);
  }

  static DateTime _localNow() {
    _ensureTimezonesInitialized();
    if (kIsWeb) return DateTime.now();
    return tz.TZDateTime.now(tz.local);
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';

  static String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';
}

/// جذر توافق backward للاشتراكات — يُعادل SubscriptionSectionNotificationService.
class SubscriptionNotificationService {
  SubscriptionNotificationService._();

  static Future<void> checkAndNotifyExpiringSoon(
    List<SubscriptionEntity> subscriptions,
  ) =>
      SubscriptionSectionNotificationService.checkAndNotifyExpiringSoon(
        subscriptions,
      );

  static Future<void> notifyNewSubscription(
    SubscriptionEntity subscription, {
    String? actorUid,
  }) =>
      SubscriptionSectionNotificationService.notifyNewSubscription(
        subscription,
        actorUid: actorUid,
      );

  static Future<void> notifyRenewedSubscription(
    SubscriptionEntity subscription, {
    String? actorUid,
  }) =>
      SubscriptionSectionNotificationService.notifyRenewedSubscription(
        subscription,
        actorUid: actorUid,
      );

  static Future<void> cancelSubscriptionNotifications(String subscriptionId) =>
      SubscriptionSectionNotificationService.cancelSubscriptionNotifications(
        subscriptionId,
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
          'subscriptions',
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

  static Future<void> notifySubscriptionCreated(
    SubscriptionEntity subscription, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: subscription.organizationEmail,
      title: '🔄 اشتراك جديد',
      body:
          'تم إنشاء اشتراك جديد للعميل ${subscription.customerName} بخطة ${subscription.name}. البداية: ${subscription.startDate.toString()}، النهاية: ${subscription.endDate.toString()}',
      type: 'subscription_created',
      actorEmail: actorEmail,
      data: {'subscriptionId': subscription.id},
    );
  }

  static Future<void> notifySubscriptionUpdated(
    SubscriptionEntity subscription, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: subscription.organizationEmail,
      title: '✏️ تعديل اشتراك',
      body:
          'تم تحديث اشتراك العميل ${subscription.customerName}. البداية: ${subscription.startDate.toString()}، النهاية: ${subscription.endDate.toString()}',
      type: 'subscription_updated',
      actorEmail: actorEmail,
      data: {'subscriptionId': subscription.id},
    );
  }

  static Future<void> notifySubscriptionRenewed(
    SubscriptionEntity subscription, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: subscription.organizationEmail,
      title: '🔄 تجديد اشتراك',
      body:
          'تم تجديد اشتراك العميل ${subscription.customerName} بخطة ${subscription.name}. البداية: ${subscription.startDate.toString()}، النهاية: ${subscription.endDate.toString()}',
      type: 'subscription_renewed',
      actorEmail: actorEmail,
      data: {'subscriptionId': subscription.id},
    );
  }

  static Future<void> notifySubscriptionDeleted({
    required String organizationEmail,
    required String subscriptionId,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف اشتراك',
      body: 'تم حذف اشتراك من النظام',
      type: 'subscription_deleted',
      actorEmail: actorEmail,
      data: {'subscriptionId': subscriptionId},
    );
  }
}
