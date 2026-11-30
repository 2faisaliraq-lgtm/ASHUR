import 'package:ashur/features/maintenance/domain/entities/maintenance_request_entity.dart';

import '../push_notification_service.dart';
import '../section_badge_service.dart';
import '../section_notification_service.dart';
import '../../settings_service.dart';
import 'section_notification_support.dart';

class MaintenanceSectionNotificationService {
  MaintenanceSectionNotificationService._();

  static Future<void> checkAndNotify(
    List<MaintenanceRequestEntity> requests,
  ) async {
    if (!await SectionNotificationSupport.isSectionEnabled('maintenance')) {
      return;
    }
    final summary = SectionBadgeService.buildMaintenanceSummary(requests);
    if (!summary.hasUrgentItems) return;
    final shown = await SectionNotificationSupport.getShownList('maintenance');
    var changed = false;

    for (final request in summary.urgentRequests) {
      final overdue =
          request.scheduledDate != null &&
          request.scheduledDate!.isBefore(DateTime.now());
      final key = 'maint_${request.id}_${overdue ? 'overdue' : 'urgent'}';
      if (!await SectionNotificationSupport.shouldShowReminder(
        'maintenance',
        key,
        shown,
      )) {
        continue;
      }
      final enabled = await SectionNotificationSupport.isNotificationEnabled(
        'maintenance',
        overdue ? 'maintenance_alert_overdue' : 'maintenance_alert_urgent',
      );
      final settings = await SettingsService.getMaintenanceSettings();
      final sectionEnabled =
          settings[overdue
                  ? 'maintenanceAlertOverdueEnabled'
                  : 'maintenanceAlertUpcomingEnabled']
              as bool? ??
          true;
      if (!enabled || !sectionEnabled) continue;

      await PushNotificationService.showLocalMaintenanceAlert(
        title: overdue ? '⚠️ صيانة متأخرة' : '🛠️ طلب صيانة عاجل',
        message: overdue
            ? 'طلب الصيانة "${request.title}" للعميل ${request.customerName} متأخر عن موعده المجدول'
            : 'طلب الصيانة "${request.title}" للعميل ${request.customerName} بحالة عاجلة وبحاجة للمتابعة',
        notificationId: SectionNotificationSupport.generateId(
          request.id,
          'maint_$overdue',
        ),
      );
      shown[key] = DateTime.now().millisecondsSinceEpoch;
      changed = true;
    }

    if (changed) {
      await SectionNotificationSupport.saveShownList('maintenance', shown);
    }
  }

  static Future<void> notifyNew(MaintenanceRequestEntity request) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'maintenance',
      'maintenance_notify_new',
    )) {
      return;
    }
    await PushNotificationService.showLocalMaintenanceAlert(
      title: '🛠️ طلب صيانة جديد',
      message:
          'تم تسجيل طلب صيانة جديد "${request.title}" للعميل ${request.customerName}',
      notificationId: SectionNotificationSupport.generateId(
        request.id,
        'new_maint',
      ),
    );
  }

  static Future<void> notifyCompleted(MaintenanceRequestEntity request) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'maintenance',
      'maintenance_notify_completed',
    )) {
      return;
    }
    await PushNotificationService.showLocalMaintenanceAlert(
      title: '✅ اكتمال صيانة',
      message:
          'اكتملت أعمال الصيانة لطلب "${request.title}" للعميل ${request.customerName} وجاهز للتسليم',
      notificationId: SectionNotificationSupport.generateId(
        request.id,
        'comp_maint',
      ),
    );
  }
}

/// جذر توافق backward للصيانة — يُعادل MaintenanceSectionNotificationService.
class MaintenanceNotificationService {
  MaintenanceNotificationService._();

  static Future<void> checkAndNotify(
    List<MaintenanceRequestEntity> requests,
  ) =>
      MaintenanceSectionNotificationService.checkAndNotify(requests);

  static Future<void> notifyNew(MaintenanceRequestEntity request) =>
      MaintenanceSectionNotificationService.notifyNew(request);

  static Future<void> notifyCompleted(MaintenanceRequestEntity request) =>
      MaintenanceSectionNotificationService.notifyCompleted(request);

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
          'maintenance',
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

  static Future<void> notifyMaintenanceCreated(
    MaintenanceRequestEntity request, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: request.organizationEmail,
      title: '🛠️ طلب صيانة جديد',
      body:
          'تم تسجيل طلب صيانة جديد "${request.title}" للعميل ${request.customerName}',
      type: 'maintenance_notify_new',
      actorEmail: actorEmail,
      data: {'requestId': request.id},
    );
  }

  static Future<void> notifyMaintenanceCreatedOrg(
    MaintenanceRequestEntity request, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: request.organizationEmail,
      title: '🔧 طلب صيانة جديد',
      body:
          'تم إنشاء طلب صيانة جديد: ${request.title} - ${request.equipmentName}',
      type: 'maintenance_created',
      actorEmail: actorEmail,
      data: {'maintenanceId': request.id},
    );
  }

  static Future<void> notifyMaintenanceUpdatedOrg(
    MaintenanceRequestEntity request, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: request.organizationEmail,
      title: '✏️ تعديل طلب صيانة (${request.title})',
      body:
          'تم تحديث طلب صيانة الجهاز ${request.equipmentName} - الحالة: ${request.status}',
      type: 'maintenance_updated',
      actorEmail: actorEmail,
      data: {'maintenanceId': request.id},
    );
  }

  static Future<void> notifyMaintenanceDeletedOrg({
    required String organizationEmail,
    required String maintenanceId,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف طلب صيانة',
      body: 'تم حذف طلب صيانة من النظام',
      type: 'maintenance_deleted',
      actorEmail: actorEmail,
      data: {'maintenanceId': maintenanceId},
    );
  }
}
