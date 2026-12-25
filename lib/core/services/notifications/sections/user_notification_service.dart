import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../features/users/domain/entities/user_management_entity.dart';
import '../../session_service.dart';
import '../../settings_service.dart';
import '../push_notification_service.dart';

/// Sends organization events about user-account changes.
/// Recipient-specific category and event preferences are enforced by the
/// notification callable, not by the actor's personal notification settings.
class UserNotificationService {
  UserNotificationService._();

  static Future<void> notifyCreated(UserManagementEntity user) => _send(
    title: 'مستخدم جديد',
    body: 'تمت إضافة المستخدم ${_displayName(user.name)} إلى المؤسسة.',
    type: 'user_notify_new',
    userId: user.id,
  );

  static Future<void> notifyUpdated(UserManagementEntity user) => _send(
    title: 'تحديث بيانات مستخدم',
    body: 'تم تحديث بيانات المستخدم ${_displayName(user.name)}.',
    type: 'user_notify_updated',
    userId: user.id,
  );

  static Future<void> notifyDeleted({
    required String userId,
    String? userName,
  }) => _send(
    title: 'حذف مستخدم',
    body: 'تم حذف المستخدم ${_displayName(userName)} من المؤسسة.',
    type: 'user_notify_deleted',
    userId: userId,
  );

  static Future<void> notifyStatusChanged({
    required String userId,
    required bool isActive,
    String? userName,
  }) => _send(
    title: isActive ? 'تفعيل مستخدم' : 'تعطيل مستخدم',
    body:
        'تم ${isActive ? 'تفعيل' : 'تعطيل'} حساب المستخدم ${_displayName(userName)}.',
    type: 'user_notify_status',
    userId: userId,
  );

  static Future<void> _send({
    required String title,
    required String body,
    required String type,
    required String userId,
  }) async {
    try {
      final organizationEmail = FirebaseAuth.instance.currentUser?.email;
      if (organizationEmail == null || organizationEmail.isEmpty) return;
      final switchedUser = await SessionService.getSwitchedUser();
      final actorEmail =
          switchedUser?['email']?.toString() ?? organizationEmail;
      final moduleSettings = await SettingsService.getUsersModuleSettings();
      if (!(moduleSettings['enableUserNotifications'] as bool? ?? true)) {
        return;
      }
      await PushNotificationService.sendOrganizationNotification(
        organizationEmail: organizationEmail,
        title: title,
        body: body,
        type: type,
        actorEmail: actorEmail,
        data: {'user_id': userId},
      );
    } on Exception catch (error) {
      debugPrint('User notification failed: $error');
    }
  }

  static String _displayName(String? name) {
    final value = name?.trim();
    return value == null || value.isEmpty ? 'غير معروف' : '"$value"';
  }
}
