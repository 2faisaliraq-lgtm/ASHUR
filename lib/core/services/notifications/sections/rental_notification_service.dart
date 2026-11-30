import 'package:ashur/features/rentals/domain/entities/rental_entity.dart';

import '../push_notification_service.dart';
import '../section_badge_service.dart';
import '../section_notification_service.dart';
import '../../settings_service.dart';
import 'section_notification_support.dart';

class RentalSectionNotificationService {
  RentalSectionNotificationService._();

  static Future<void> checkAndNotify(List<RentalEntity> rentals) async {
    await RentalNotificationService.checkAndNotify(rentals);
  }

  static Future<void> notifyNew(RentalEntity rental) async {
    await RentalNotificationService.notifyNew(rental);
  }

  static Future<void> notifyReturned(RentalEntity rental) async {
    await RentalNotificationService.notifyReturned(rental);
  }

  static Future<void> checkAndNotifyExpiringSoon(List<RentalEntity> rentals) =>
      RentalNotificationService.checkAndNotify(rentals);
}

/// Backwards-compatible rental notification service (merged from lib root).
class RentalNotificationService {
  RentalNotificationService._();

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
          'rentals',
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

  static int _generateNotificationId(String id, String prefix) {
    return ('$prefix:$id'.hashCode.abs()) % 2147483647;
  }

  static Future<void> notifyNew(RentalEntity rental) async {
    await PushNotificationService.showLocalRentalAlert(
      title: '🔑 عقد تأجير جديد',
      message:
          'تم إبرام عقد تأجير جديد للمستأجر "${rental.renterName}" للمادة "${rental.itemName}"',
      notificationId: _generateNotificationId(rental.id, 'new_rent'),
    );
  }

  static Future<void> notifyReturned(RentalEntity rental) async {
    await PushNotificationService.showLocalRentalAlert(
      title: '✅ إرجاع تأجير',
      message:
          'تم تأكيد إرجاع المادة "${rental.itemName}" للمستأجر "${rental.renterName}" بنجاح',
      notificationId: _generateNotificationId(rental.id, 'ret_rent'),
    );
  }

  static Future<void> checkAndNotify(List<RentalEntity> rentals) async {
    if (!await SectionNotificationSupport.isSectionEnabled('rentals')) return;
    final summary = SectionBadgeService.buildRentalSummary(rentals);
    if (!summary.hasUrgentItems) return;
    final shown = await SectionNotificationSupport.getShownList('rentals');
    var changed = false;

    for (final rental in summary.urgentRentals) {
      final days = rental.endDate.difference(DateTime.now()).inDays;
      final expired = days < 0;
      final key = 'rent_${rental.id}_${expired ? 'expired' : 'expiring'}';
      if (!await SectionNotificationSupport.shouldShowReminder(
        'rentals',
        key,
        shown,
      )) {
        continue;
      }
      final enabled = await SectionNotificationSupport.isNotificationEnabled(
        'rentals',
        expired ? 'rental_alert_expired' : 'rental_alert_expiring_soon',
      );
      final settings = await SettingsService.getRentalSettings();
      final sectionEnabled =
          settings[expired
                  ? 'rentalAlertOverdueEnabled'
                  : 'rentalAlertExpiringEnabled']
              as bool? ??
              true;
      if (!enabled || !sectionEnabled) continue;

      final customer = rental.customerName?.trim().isNotEmpty == true
          ? rental.customerName!.trim()
          : 'المستأجر';
      await PushNotificationService.showLocalRentalAlert(
        title: expired ? '⚠️ تأجير متأخر' : '🔑 تنبيه انتهاء تأجير',
        message: expired
            ? 'عقد تأجير $customer متأخر عن موعد الإرجاع (${SectionNotificationSupport.formatDate(rental.endDate)})'
            : 'عقد تأجير $customer سينتهي ${days == 0 ? 'اليوم' : 'خلال $days يوم'}',
        notificationId: SectionNotificationSupport.generateId(
          rental.id,
          'rent_$expired',
        ),
      );
      shown[key] = DateTime.now().millisecondsSinceEpoch;
      changed = true;
    }
    if (changed) {
      await SectionNotificationSupport.saveShownList('rentals', shown);
    }
  }

  static Future<void> notifyRentalCreatedEntity(
    RentalEntity rental, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: rental.organizationEmail,
      title: '🏠 عقد إيجار جديد',
      body:
          'تم إنشاء عقد إيجار جديد: ${rental.itemName} للمستأجر ${rental.renterName}',
      type: 'rental_created',
      actorEmail: actorEmail,
      data: {'rentalId': rental.id},
    );
  }

  static Future<void> notifyRentalUpdatedEntity(
    RentalEntity rental, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: rental.organizationEmail,
      title: '✏️ تعديل عقد إيجار (${rental.itemName})',
      body:
          'تم تحديث عقد إيجار ${rental.itemName} للمستأجر ${rental.renterName}',
      type: 'rental_updated',
      actorEmail: actorEmail,
      data: {'rentalId': rental.id},
    );
  }

  static Future<void> notifyRentalDeletedEntity({
    required String organizationEmail,
    required String rentalId,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف عقد إيجار',
      body: 'تم حذف عقد إيجار من النظام',
      type: 'rental_deleted',
      actorEmail: actorEmail,
      data: {'rentalId': rentalId},
    );
  }

  static Future<void> notifyRentalDeletedOrg({
    required String organizationEmail,
    required String rentalId,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف عقد إيجار',
      body: 'تم حذف عقد إيجار من النظام',
      type: 'rental_deleted',
      actorEmail: actorEmail,
      data: {'rentalId': rentalId},
    );
  }

  static Future<void> notifyRentalReturnedEntity(
    RentalEntity rental, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: rental.organizationEmail,
      title: '↩️ إرجاع عقد إيجار',
      body:
          'تم إرجاع عقد الإيجار: ${rental.itemName} للمستأجر ${rental.renterName}',
      type: 'rental_returned',
      actorEmail: actorEmail,
      data: {'rentalId': rental.id},
    );
  }
}
