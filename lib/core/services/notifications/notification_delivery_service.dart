import 'notification_queue_service.dart';
import 'one_signal_notification_service.dart';

/// خدمة تسليم الإشعارات للمستخدمين المفعلين في المؤسسة
class NotificationDeliveryService {
  static Future<Map<String, dynamic>> sendToOrganization({
    required String orgEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    String? deviceId,
    String? currentUserId,
    Map<String, String>? data,
    bool respectUserSettings = true,
  }) async {
    final delivery =
        await OneSignalNotificationService.sendOrganizationNotification(
          organizationEmail: orgEmail,
          title: title,
          body: body,
          type: type,
          actorEmail: actorEmail,
          data: data,
          respectUserSettings: respectUserSettings,
          currentUserId: currentUserId,
        );
    final sent = delivery['sent'] is num
        ? (delivery['sent'] as num).toInt()
        : 0;
    if (sent <= 0) {
      return {
        'notificationId': null,
        'sent': 0,
        'skipped': 1,
        if (delivery['error'] != null) 'error': delivery['error'],
      };
    }

    final notificationId = await NotificationQueueService.addNotification(
      orgEmail: orgEmail,
      title: title,
      body: body,
      type: type,
      actorEmail: actorEmail,
      data: data,
    );
    return {'notificationId': notificationId, 'sent': sent, 'skipped': 0};
  }
}
