import 'package:ashur/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../session_service.dart';
import '../../settings_service.dart';
import '../push_notification_service.dart';
import 'section_notification_support.dart';

class SubscriptionNotificationService {
  SubscriptionNotificationService._();

  static const int defaultWarningDays = 7;
  static const String _shownNotificationsKey =
      'shown_subscription_notifications';
  static const String _scheduledNotificationIdsPrefix =
      'scheduled_subscription_notification_ids_';
  static bool _timezonesInitialized = false;

  static Future<void> checkAndNotifyExpiringSoon(
    List<SubscriptionEntity> subscriptions,
  ) async {
    if (!await SectionNotificationSupport.isSectionEnabled('subscriptions')) {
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
    if (subscriptions.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveUid = switchedUid?.isNotEmpty == true
        ? switchedUid!
        : user?.uid;
    final organizationEmail = user?.email;
    final userSettings = effectiveUid == null || organizationEmail == null
        ? <String, dynamic>{}
        : await SettingsService.getUserNotificationSettings(
            effectiveUid,
            organizationEmail: organizationEmail,
          );
    final settings = await SettingsService.getSubscriptionSettings();
    final personalWarningDays = _readWarningDaysSetting(
      userSettings.containsKey('subscriptionWarningDays')
          ? userSettings['subscriptionWarningDays']
          : userSettings['warningDays'],
    );
    final configuredWarningDays =
        _readWarningDaysSetting(settings['subscriptionWarningDays']) ??
        <int>{1, 2, 3};
    final warningDays = personalWarningDays ?? configuredWarningDays;

    if (!(settings['subscriptionAlertsEnabled'] as bool? ?? false) ||
        !(settings['subscriptionAlertRenewalEnabled'] as bool? ?? false) ||
        !(settings['subscriptionAlertPushEnabled'] as bool? ?? true) ||
        !(settings['subscriptionAlertLocalEnabled'] as bool? ?? true) ||
        !(userSettings['subscription_alert_expiring_soon'] as bool? ?? false) ||
        !(userSettings['enableNotifications'] as bool? ?? false) ||
        !(userSettings['enablePushNotifications'] as bool? ?? false)) {
      await _cancelAllForSubscriptions(subscriptions);
      return;
    }
    if (warningDays.isEmpty) {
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

    for (final subscription in subscriptions) {
      if (subscription.status == 'cancelled' ||
          subscription.status == 'suspended' ||
          subscription.status == 'pending') {
        await _cancelScheduledNotifications(subscription.id);
        continue;
      }
      // ✅ استخدام لحظة الانتهاء الكاملة (بالساعة والدقيقة) بدل تاريخ
      // منتصف الليل، حتى تُحسب الأيام المتبقية والتذكيرات بالساعة
      // الدقيقة المطابقة وقت الانش/الانتهاء الفعلي.
      final endDate = subscription.endDate.isUtc
          ? subscription.endDate.toLocal()
          : subscription.endDate;
      final daysUntilEnd = endDate.difference(today).inDays;
      final subscriptionIsExpired =
          subscription.status == 'expired' || subscription.isExpired;
      if (subscriptionIsExpired) {
        await _cancelScheduledNotifications(subscription.id);
        if (!(settings['subscriptionAlertsEnabled'] as bool? ?? false) ||
            !(settings['subscriptionAlertExpiredEnabled'] as bool? ?? false) ||
            !(settings['subscriptionAlertPushEnabled'] as bool? ?? true) ||
            !(settings['subscriptionAlertLocalEnabled'] as bool? ?? true) ||
            !(userSettings['enableNotifications'] as bool? ?? false) ||
            !(userSettings['enablePushNotifications'] as bool? ?? false) ||
            !(userSettings['subscription_alert_expired'] as bool? ?? false)) {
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
          uid: effectiveUid,
        );
        shown.add(key);
        continue;
      }

      if (daysUntilEnd < 0) {
        await _cancelScheduledNotifications(subscription.id);
        continue;
      }

      // ✅ التذكيرات تُجدول لحظة دقيقة مقابل لحظة الانتهاء نفسها:
      // scheduledAt = وقت الانتهاء - أيام التحذير (نفس الساعة والدقيقة)،
      // بدلاً من اعتماد "وقت الاشتراك الافتراضي" الثابت.
      if (subscription.status != 'active') {
        await _cancelScheduledNotifications(subscription.id);
        continue;
      }

      await _reconcileScheduledNotifications(
        subscription,
        warningDays,
        daysUntilEnd,
        shown,
      );
      final idsKey = await _scheduledIdsKey(subscription.id);
      final scheduledIds = List<String>.from(
        SettingsService.getStringList(idsKey) ?? const [],
      );
      for (final daysBefore in warningDays) {
        final key =
            'expiring_${subscription.id}_${_dateKey(endDate)}_$daysBefore';
        // ✅ لحظة التذكير الدقيقة: وقت الانتهاء - أيام التحذير
        // (نفس الساعة والدقيقة)، لا اعتماداً على وقت افتراضي ثابت.
        final scheduledAt = endDate.subtract(Duration(days: daysBefore));
        final notificationId = _generateNotificationId(
          subscription.id,
          '$key:${scheduledAt.millisecondsSinceEpoch}',
        );
        final notificationIdString = notificationId.toString();
        if (scheduledIds.contains(notificationIdString) ||
            (!scheduledAt.isAfter(DateTime.now()) && shown.contains(key))) {
          continue;
        }
        // جدولة الأيام المحددة مسبقاً؛ وإذا فات موعدها أثناء توقف التطبيق،
        // أرسلها فوراً فقط إن كان اليوم الحالي هو يوم التنبيه المحدد.
        if (!scheduledAt.isAfter(DateTime.now()) &&
            daysUntilEnd != daysBefore) {
          continue;
        }
        final scheduled =
            await PushNotificationService.scheduleLocalSubscriptionAlert(
              type: 'subscription_alert_expiring_soon',
              uid: effectiveUid,
              notificationId: notificationId,
              title: 'اشتراك سينتهي قريباً',
              message:
                  'اشتراك ${subscription.customerName ?? 'المشترك'} سينتهي خلال $daysBefore يوم. يرجى مراجعة التجديد.',
              payload: subscription.id,
              scheduledDate: scheduledAt.isAfter(DateTime.now())
                  ? scheduledAt
                  : DateTime.now().add(const Duration(seconds: 2)),
            );
        if (!scheduled) continue;
        if (!scheduledAt.isAfter(DateTime.now())) {
          shown.add(key);
        }
        scheduledIds.add(notificationIdString);
        await SettingsService.setStringList(idsKey, scheduledIds);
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

  static Future<void> _reconcileScheduledNotifications(
    SubscriptionEntity subscription,
    Set<int> warningDays,
    int daysUntilEnd,
    Set<String> shown,
  ) async {
    final key = await _scheduledIdsKey(subscription.id);
    final scheduledIds = List<String>.from(
      SettingsService.getStringList(key) ?? const <String>[],
    );
    // ✅ لحظة الانتهاء الكاملة (بالساعة والدقيقة) هي المرجع نفسه
    // المستخدم في جدولة التذكيرات، لضمان تطابق المفاتيح والمعرّفات.
    final fullEndDate = subscription.endDate.isUtc
        ? subscription.endDate.toLocal()
        : subscription.endDate;
    final endDateKey = _dateKey(fullEndDate);
    final validShownKeys = warningDays
        .map((day) => 'expiring_${subscription.id}_${endDateKey}_$day')
        .toSet();
    shown.removeWhere(
      (shownKey) =>
          shownKey.startsWith('expiring_${subscription.id}_') &&
          !validShownKeys.contains(shownKey),
    );
    final expectedIds = warningDays
        .where((daysBefore) {
          final scheduledAt = fullEndDate.subtract(
            Duration(days: daysBefore),
          );
          return daysUntilEnd >= 0 &&
              (scheduledAt.isAfter(DateTime.now()) ||
                  daysUntilEnd == daysBefore);
        })
        .map(
          (daysBefore) => _generateNotificationId(
            subscription.id,
            'expiring_${subscription.id}_${endDateKey}_$daysBefore:${fullEndDate.subtract(Duration(days: daysBefore)).millisecondsSinceEpoch}',
          ).toString(),
        )
        .toSet();

    final staleIds = scheduledIds
        .where((id) => !expectedIds.contains(id))
        .toList();
    for (final id in staleIds) {
      final parsed = int.tryParse(id);
      if (parsed != null) {
        await PushNotificationService.cancelScheduledSubscriptionAlert(parsed);
      }
    }

    if (staleIds.isNotEmpty) {
      scheduledIds.removeWhere(staleIds.contains);
      await SettingsService.setStringList(key, scheduledIds);
    }
  }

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

  static DateTime _localNow() {
    _ensureTimezonesInitialized();
    if (kIsWeb) return DateTime.now();
    return tz.TZDateTime.now(tz.local);
  }

  static Set<int>? _readWarningDaysSetting(Object? value) {
    if (value is List) {
      return value
          .map((day) => int.tryParse(day.toString()) ?? 0)
          .where((day) => day > 0)
          .toSet();
    }
    if (value is! String) return null;
    final normalized = value.trim();
    if (normalized.isEmpty) return <int>{};
    final unwrapped = normalized.startsWith('[') && normalized.endsWith(']')
        ? normalized.substring(1, normalized.length - 1)
        : normalized;
    return unwrapped
        .split(',')
        .map((day) => int.tryParse(day.trim()) ?? 0)
        .where((day) => day > 0)
        .toSet();
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';

  static String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  static Future<void> _sendOrgNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    required Map<String, dynamic> data,
  }) async {
    // Recipient-specific section and type preferences are checked server-side.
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
      data: {
        'subscriptionId': subscription.id,
        'subscription_id': subscription.id,
      },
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
      data: {
        'subscriptionId': subscription.id,
        'subscription_id': subscription.id,
      },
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
      data: {
        'subscriptionId': subscription.id,
        'subscription_id': subscription.id,
      },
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
      data: {
        'subscriptionId': subscriptionId,
        'subscription_id': subscriptionId,
      },
    );
  }
}
