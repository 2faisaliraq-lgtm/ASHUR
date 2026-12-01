import 'package:firebase_auth/firebase_auth.dart';

import '../../session_service.dart';
import '../../settings_service.dart';

/// Shared gates and reminder persistence used by section-specific services.
class SectionNotificationSupport {
  SectionNotificationSupport._();

  static const String _shownNotificationsPrefix =
      'shown_section_notifications_';

  static int generateId(String targetId, String prefix) {
    final input = '$prefix:$targetId';
    var hash = 0;
    for (final codeUnit in input.codeUnits) {
      hash = ((hash << 5) - hash + codeUnit) & 0x7FFFFFFF;
    }
    return hash;
  }

  static bool isCurrentUserCreator(String? createdBy) {
    if (createdBy == null || createdBy.isEmpty) return false;
    final currentUser = FirebaseAuth.instance.currentUser;
    return currentUser != null && currentUser.uid == createdBy;
  }

  static String formatDate(DateTime date) {
    const monthNames = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }

  static Future<String> _userId() async {
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUserId = switchedUser?['id']?.toString();
    final user = FirebaseAuth.instance.currentUser;
    return switchedUserId?.isNotEmpty == true
        ? switchedUserId!
        : user?.uid ?? user?.email ?? 'default';
  }

  static Future<String?> _effectiveUserId() async {
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUserId = switchedUser?['id']?.toString();
    return switchedUserId?.isNotEmpty == true
        ? switchedUserId
        : FirebaseAuth.instance.currentUser?.uid;
  }

  static Future<Map<String, dynamic>> _effectiveUserSettings(String uid) async {
    final user = FirebaseAuth.instance.currentUser;
    return SettingsService.getUserNotificationSettings(
      uid,
      organizationEmail: user?.email,
    );
  }

  static Future<String> _deviceKey(String sectionKey) async =>
      '$_shownNotificationsPrefix${await SettingsService.getDeviceId()}_$sectionKey';

  static Future<String> _userKey(String sectionKey) async =>
      '$_shownNotificationsPrefix${await _userId()}_$sectionKey';

  static Future<Map<String, int>> getShownList(String sectionKey) async {
    await SettingsService.ensurePreferencesInitialized();
    final deviceShown =
        SettingsService.getStringList(await _deviceKey(sectionKey)) ?? [];
    final userShown =
        SettingsService.getStringList(await _userKey(sectionKey)) ?? [];

    final shown = <String, int>{};
    for (final entry in [...deviceShown, ...userShown]) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        shown[parts[0]] = int.tryParse(parts[1]) ?? 0;
      }
    }
    return shown;
  }

  static Future<void> saveShownList(
    String sectionKey,
    Map<String, int> shown,
  ) async {
    await SettingsService.ensurePreferencesInitialized();
    for (final key in [
      await _deviceKey(sectionKey),
      await _userKey(sectionKey),
    ]) {
      final merged = <String, int>{};
      for (final entry in SettingsService.getStringList(key) ?? <String>[]) {
        final parts = entry.split(':');
        if (parts.length == 2) {
          merged[parts[0]] = int.tryParse(parts[1]) ?? 0;
        }
      }
      merged.addAll(shown);
      final entries = merged.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      await SettingsService.setStringList(
        key,
        entries
            .take(200)
            .map((entry) => '${entry.key}:${entry.value}')
            .toList(),
      );
    }
  }

  static Future<bool> shouldShowReminder(
    String sectionKey,
    String notificationKey,
    Map<String, int> shown,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    final effectiveUid = await _effectiveUserId();
    if (effectiveUid != null) {
      final userSettings = await _effectiveUserSettings(effectiveUid);
      // ⚠️ الإشعارات الشخصية معطلة افتراضياً للمستخدم الجديد.
      // إذا احتاج المستخدم تفعيل أي إشعار يقوم بتفعيله بنفسه من الإعدادات.
      if (!(userSettings['enableNotifications'] as bool? ?? false) ||
          !(userSettings['enablePushNotifications'] as bool? ?? false)) {
        return false;
      }
    }
    if (!await _isOrganizationPushEnabled()) return false;
    final lastShown = shown[notificationKey];
    if (lastShown == null) return true;

    final frequencyKey = switch (sectionKey) {
      'customers' => 'customer_debt_reminder',
      'inventory' => 'inventory_low_stock_reminder',
      'maintenance' => 'maintenance_overdue_reminder',
      'rentals' => 'rental_expired_reminder',
      'expenses' => 'expenses_pending_reminder',
      _ => sectionKey,
    };
    final frequency = await SettingsService.getReminderFrequency(
      effectiveUid ?? user?.email ?? 'default',
      frequencyKey,
    );
    if (frequency == 'none') return false;

    final elapsed = DateTime.now().millisecondsSinceEpoch - lastShown;
    final interval = switch (frequency) {
      'daily' => const Duration(days: 1),
      'weekly' => const Duration(days: 7),
      'monthly' => const Duration(days: 30),
      _ => Duration.zero,
    };
    return elapsed >= interval.inMilliseconds;
  }

  static Future<bool> isNotificationEnabled(
    String sectionKey,
    String notificationType, {
    bool checkUserMaster = true,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final effectiveUid = await _effectiveUserId();
    if (effectiveUid != null) {
      final settings = await _effectiveUserSettings(effectiveUid);
      final notificationsEnabled =
          settings['enableNotifications'] as bool? ?? false;
      if (checkUserMaster && !notificationsEnabled) return false;
      final pushEnabled = settings['enablePushNotifications'] as bool? ?? false;
      if (checkUserMaster && !pushEnabled) return false;
      final typeEnabled = settings[notificationType] as bool?;
      if (typeEnabled == false) return false;
    }
    if (!await isSectionEnabled(sectionKey)) return false;
    return SettingsService.isNotificationTypeEnabled(notificationType);
  }

  static Future<bool> isSectionEnabled(
    String sectionKey, {
    bool checkUserMaster = true,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final effectiveUid = await _effectiveUserId();
      if (checkUserMaster && effectiveUid != null) {
        final userSettings = await _effectiveUserSettings(effectiveUid);
        // ⚠️ الإشعارات الشخصية معطلة افتراضياً للمستخدم الجديد.
        if (!(userSettings['enableNotifications'] as bool? ?? false) ||
            !(userSettings['enablePushNotifications'] as bool? ?? false)) {
          return false;
        }
      }
      final settings = switch (sectionKey) {
        'invoices' => await SettingsService.getInvoiceSettings(),
        'inventory' => await SettingsService.getInventorySettings(),
        'customers' => await SettingsService.getCustomerSettings(),
        'maintenance' => await SettingsService.getMaintenanceSettings(),
        'rentals' => await SettingsService.getRentalSettings(),
        'expenses' => await SettingsService.getExpensesSettings(),
        'subscriptions' => await SettingsService.getSubscriptionSettings(),
        _ => <String, dynamic>{},
      };
      final enabledKey = switch (sectionKey) {
        'invoices' => 'invoiceAlertsEnabled',
        'inventory' => 'inventoryAlertsEnabled',
        'customers' => 'customerAlertsEnabled',
        'maintenance' => 'maintenanceAlertsEnabled',
        'rentals' => 'rentalAlertsEnabled',
        'expenses' => 'expensesAlertsEnabled',
        'subscriptions' => 'subscriptionAlertsEnabled',
        _ => '',
      };
      return settings[enabledKey] as bool? ?? false;
    } on Exception {
      return false;
    }
  }

  static Future<bool> _isOrganizationPushEnabled() async {
    final settings = await SettingsService.getNotificationSettings();
    final organizationPushEnabled =
        (settings['enableNotifications'] as bool? ?? false) &&
        (settings['enablePushNotifications'] as bool? ?? false);
    if (!organizationPushEnabled) return false;

    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final userId = switchedUid?.isNotEmpty == true
        ? switchedUid
        : FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return false;

    final userSettings = await _effectiveUserSettings(userId);
    return (userSettings['enableNotifications'] as bool? ?? false) &&
        (userSettings['enablePushNotifications'] as bool? ?? false);
  }

  static Future<void> clearSectionNotifications(String sectionKey) async {
    await SettingsService.ensurePreferencesInitialized();
    await SettingsService.setStringList(await _deviceKey(sectionKey), []);
    await SettingsService.setStringList(await _userKey(sectionKey), []);
  }
}
