import 'package:ashur/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../session_service.dart';
import '../../settings_service.dart';
import '../push_notification_service.dart';
import 'section_notification_support.dart';

class SubscriptionNotificationService {
  SubscriptionNotificationService._();

  static const String _shownNotificationsKey =
      'shown_subscription_notifications';
  static const String _scheduledNotificationIdsPrefix =
      'scheduled_subscription_notification_ids_';

  static Future<void> checkAndNotifyExpiringSoon(
    List<SubscriptionEntity> subscriptions,
  ) async {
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
    if (await _isCurrentActor(actorUid)) {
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
    if (await _isCurrentActor(actorUid)) {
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

  static Future<bool> _isCurrentActor(String? actorUid) async {
    if (actorUid == null || actorUid.isEmpty) return false;
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final authenticatedUid = FirebaseAuth.instance.currentUser?.uid;
    final effectiveUid = switchedUid?.isNotEmpty == true
        ? switchedUid
        : authenticatedUid;
    // Older callers pass the Firebase owner's UID even while operating as a
    // switched member, so accept either identifier for the active session.
    return actorUid == effectiveUid || actorUid == authenticatedUid;
  }

  static Future<void> _checkAndNotifyExpiringSoon(
    List<SubscriptionEntity> subscriptions,
  ) async {
    // The server owns expiry delivery. Keep this hook for cleanup of legacy
    // device schedules created by older app versions.
    await _cancelAllForSubscriptions(subscriptions);
  }

  static Future<String> _scheduledIdsKey(String subscriptionId) async =>
      '${await _shownNotificationsStorageKey()}_$_scheduledNotificationIdsPrefix$subscriptionId';

  static Future<void> _cancelScheduledNotifications(
    String subscriptionId,
  ) async {
    final key = await _scheduledIdsKey(subscriptionId);
    final ids = SettingsService.getStringList(key) ?? const <String>[];
    final failedToCancel = <String>[];
    for (final id in ids) {
      final parsed = int.tryParse(id);
      if (parsed != null) {
        final canceled =
            await PushNotificationService.cancelScheduledSubscriptionAlert(
              parsed,
            );
        if (!canceled) failedToCancel.add(id);
      }
    }
    await SettingsService.setStringList(key, failedToCancel);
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
    final userId = switchedId?.isNotEmpty == true
        ? switchedId!
        : FirebaseAuth.instance.currentUser?.uid ?? 'default';
    return '${_shownNotificationsKey}_${deviceId}_$userId';
  }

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
