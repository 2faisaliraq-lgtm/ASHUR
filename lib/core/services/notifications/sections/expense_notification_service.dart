import 'package:ashur/features/expenses/domain/entities/expense_entity.dart';

import '../push_notification_service.dart';
import '../section_badge_service.dart';
import '../section_notification_service.dart';
import '../../settings_service.dart';
import 'section_notification_support.dart';

class ExpenseSectionNotificationService {
  ExpenseSectionNotificationService._();

  static Future<void> checkAndNotify(List<ExpenseEntity> expenses) async {
    if (!await SectionNotificationSupport.isSectionEnabled('expenses')) return;
    final summary = SectionBadgeService.buildExpenseSummary(expenses);
    if (!summary.hasUrgentItems) return;
    final shown = await SectionNotificationSupport.getShownList('expenses');
    var changed = false;

    for (final expense in summary.urgentExpenses) {
      final key = 'exp_${expense.id}';
      if (!await SectionNotificationSupport.shouldShowReminder(
        'expenses',
        key,
        shown,
      )) {
        continue;
      }
      if (!await SectionNotificationSupport.isNotificationEnabled(
        'expenses',
        'expenses_alert_pending',
      )) {
        continue;
      }
      await PushNotificationService.showLocalExpenseAlert(
        title: '💰 تنبيه مصروفات معلقة',
        message:
            'المصروف "${expense.title}" بمبلغ ${expense.amount.toStringAsFixed(0)} د.ع بانتظار المراجعة والاعتماد',
        notificationId: SectionNotificationSupport.generateId(
          expense.id,
          'exp',
        ),
      );
      shown[key] = DateTime.now().millisecondsSinceEpoch;
      changed = true;
    }
    if (changed) {
      await SectionNotificationSupport.saveShownList('expenses', shown);
    }
  }

  static Future<void> notifyNew(ExpenseEntity expense) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'expenses',
      'expenses_notify_new',
    )) {
      return;
    }
    await PushNotificationService.showLocalExpenseAlert(
      title: '💵 تسجيل سند صرف',
      message:
          'تم تسجيل مصروف جديد "${expense.title}" بمبلغ ${expense.amount.toStringAsFixed(0)} د.ع',
      notificationId: SectionNotificationSupport.generateId(
        expense.id,
        'new_exp',
      ),
    );
  }
}

/// جذر توافق backward للمصروفات — يُعادل ExpenseSectionNotificationService.
class ExpenseNotificationService {
  ExpenseNotificationService._();

  static Future<void> checkAndNotify(List<ExpenseEntity> expenses) =>
      ExpenseSectionNotificationService.checkAndNotify(expenses);

  static Future<void> notifyNew(ExpenseEntity expense) =>
      ExpenseSectionNotificationService.notifyNew(expense);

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
          'expenses',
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

  static Future<void> notifyExpenseCreated(
    ExpenseEntity expense, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: expense.organizationEmail,
      title: '💵 تسجيل سند صرف',
      body:
          'تم تسجيل مصروف جديد "${expense.title}" بمبلغ ${expense.amount.toStringAsFixed(0)} د.ع',
      type: 'expenses_notify_new',
      actorEmail: actorEmail,
      data: {'expenseId': expense.id},
    );
  }

  static Future<void> notifyExpenseCreatedOrg(
    ExpenseEntity expense, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: expense.organizationEmail,
      title: '💰 مصروف جديد',
      body:
          'تم إضافة مصروف جديد: ${expense.title} بمبلغ ${expense.amount.toStringAsFixed(0)} د.ع',
      type: 'expense_created',
      actorEmail: actorEmail,
      data: {'expenseId': expense.id},
    );
  }

  static Future<void> notifyExpenseUpdatedOrg(
    ExpenseEntity expense, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: expense.organizationEmail,
      title: '✏️ تعديل مصروف (${expense.title})',
      body:
          'تم تحديث المصروف "${expense.title}" بمبلغ ${expense.amount.toStringAsFixed(0)} د.ع',
      type: 'expense_updated',
      actorEmail: actorEmail,
      data: {'expenseId': expense.id},
    );
  }

  static Future<void> notifyExpenseDeletedOrg({
    required String organizationEmail,
    required String expenseId,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف مصروف',
      body: 'تم حذف مصروف من النظام',
      type: 'expense_deleted',
      actorEmail: actorEmail,
      data: {'expenseId': expenseId},
    );
  }
}
