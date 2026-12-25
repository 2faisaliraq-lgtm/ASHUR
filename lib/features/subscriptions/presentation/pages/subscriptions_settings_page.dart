import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/permissions/permission_checker.dart';
import '../../../../core/responsive/responsive_helper.dart';
import '../../../../core/responsive/responsive_scaffold.dart' as scaffold;
import '../../../../core/services/formatting_service.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/theme/assyrian_theme.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/module_enable_toggle.dart';

/// صفحة إعدادات قسم الاشتراكات
class SubscriptionsSettingsPage extends StatefulWidget {
  const SubscriptionsSettingsPage({super.key});

  @override
  State<SubscriptionsSettingsPage> createState() =>
      _SubscriptionsSettingsPageState();
}

class _SubscriptionsSettingsPageState extends State<SubscriptionsSettingsPage> {
  final ScrollController _scrollController = ScrollController();
  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();
  final PermissionChecker _permissionChecker = PermissionChecker();
  bool _canManageSettings = false;
  bool _isSaving = false;
  bool _settingsLoaded = false;

  // إعدادات الاشتراكات العامة
  bool _enableAutoRenewal = true;
  bool _requirePaymentConfirmation = true;
  bool _enableTrialPeriods = true;
  bool _allowSubscriptionUpgrade = true;
  bool _enableProrationCalculation = true;
  bool _sendRenewalReminders = true;
  int _reminderDaysBefore = 7;
  int _defaultTrialDays = 14;
  int _subscriptionDefaultHour = 0;
  int _subscriptionDefaultMinute = 0;

  // إعدادات الفواتير والدفع
  bool _enableAutomaticBilling = true;
  bool _allowPartialPayments = false;
  bool _enableRefunds = true;
  String _defaultPaymentMethod = 'credit_card';
  int _gracePeriodDays = 3;
  double _lateFeePercentage = 5;

  // إعدادات الإشعارات (معطلة افتراضياً: false)
  bool _subscriptionAlertsEnabled = false;
  bool _subscriptionAlertRenewalEnabled = true;
  bool _subscriptionAlertExpiredEnabled = true;
  bool _enableEmailNotifications = true;
  bool _enableSMSNotifications = false;
  bool _sendWelcomeEmails = true;
  bool _sendCancellationEmails = true;
  bool _sendUpgradeNotifications = true;
  bool _subscriptionAlertNewEnabled = false;
  bool _subscriptionAlertLocalEnabled = true;
  bool _subscriptionAlertPushEnabled = true;

  // حالة تنبيه انتهاء الاشتراك: disabled, once, daily, weekly, monthly
  String _subscriptionExpiryAlertMode = 'disabled';
  final List<int> _warningDays = [1, 2, 3];

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    final canManageSettings = await _permissionChecker.hasPermission(
      'subscriptions_settings_manage',
    );

    if (mounted) {
      setState(() {
        _canManageSettings = canManageSettings;
      });
    }
  }

  Future<void> _loadSettings() async {
    if (mounted) setState(() => _settingsLoaded = false);
    try {
      final settings = await SettingsService.getSubscriptionSettings(
        rethrowOnError: true,
      );
      final warningDays = settings['subscriptionWarningDays'] is List
          ? ((settings['subscriptionWarningDays'] as List)
                .map((day) => int.tryParse(day.toString()) ?? 1)
                .toSet()
                .toList()
              ..sort())
          : [1, 2, 3, 7];

      setState(() {
        _subscriptionAlertsEnabled =
            settings['subscriptionAlertsEnabled'] ?? false;
        _subscriptionAlertRenewalEnabled =
            settings['subscriptionAlertRenewalEnabled'] as bool? ?? true;
        _subscriptionAlertExpiredEnabled =
            settings['subscriptionAlertExpiredEnabled'] as bool? ?? true;
        _enableAutoRenewal = settings['enableAutoRenewal'] ?? true;
        _requirePaymentConfirmation =
            settings['requirePaymentConfirmation'] ?? true;
        _enableTrialPeriods = settings['enableTrialPeriods'] ?? true;
        _allowSubscriptionUpgrade =
            settings['allowSubscriptionUpgrade'] ?? true;
        _enableProrationCalculation =
            settings['enableProrationCalculation'] ?? true;
        _sendRenewalReminders = settings['sendRenewalReminders'] ?? true;
        _reminderDaysBefore = settings['reminderDaysBefore'] ?? 7;
        _defaultTrialDays = settings['defaultTrialDays'] ?? 14;
        _subscriptionDefaultHour = settings['subscriptionDefaultHour'] ?? 0;
        _subscriptionDefaultMinute = settings['subscriptionDefaultMinute'] ?? 0;
      });

      // تحميل تفضيلات إشعارات الاشتراكات من إعدادات المستخدم الشخصية (معطلة افتراضياً: false)
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw Exception('يجب تسجيل الدخول لتحميل التفضيلات');
      final userSettings = await SettingsService.getUserNotificationSettings(
        uid,
        rethrowOnError: true,
      );
      if (mounted) {
        setState(() {
          _subscriptionAlertNewEnabled =
              userSettings['subscription_notify_new'] as bool? ?? false;
          _subscriptionExpiryAlertMode =
              userSettings['subscription_alert_expired_mode'] as String? ??
              'disabled';
          _subscriptionAlertLocalEnabled =
              userSettings['enablePushNotifications'] as bool? ?? true;
          _subscriptionAlertPushEnabled =
              userSettings['enablePushNotifications'] as bool? ?? true;

          // تفضيل المفتاح الخاص بالاشتراكات، مع دعم القيمة القديمة للترحيل.
          final personalWarningDays = _readWarningDaysSetting(
            userSettings.containsKey('subscriptionWarningDays')
                ? userSettings['subscriptionWarningDays']
                : userSettings['warningDays'],
          )?.toList();
          _warningDays
            ..clear()
            ..addAll(
              (personalWarningDays ?? warningDays)
                  .map((day) => int.tryParse(day.toString()) ?? 0)
                  .where((day) => day > 0)
                  .toSet()
                  .toList()
                ..sort(),
            );

          // ✅ قراءة reminderDaysBefore من الإعدادات الشخصية إذا كانت موجودة
          final personalReminderDays =
              userSettings['reminderDaysBefore'] as int?;
          if (personalReminderDays != null) {
            _reminderDaysBefore = personalReminderDays;
          }
        });
      }
      if (mounted) setState(() => _settingsLoaded = true);
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل الإعدادات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    if (_isSaving || !_settingsLoaded) return;
    setState(() => _isSaving = true);

    // عرض نافذة التحميل فوراً
    if (mounted) {
      LoadingWidget.showLoadingDialog(
        context,
        message: 'جاري حفظ الإعدادات...',
        subtitle: 'الرجاء الانتظار...',
        icon: Icons.save,
      );
    }

    try {
      final settings = {
        'enableAutoRenewal': _enableAutoRenewal,
        'requirePaymentConfirmation': _requirePaymentConfirmation,
        'enableTrialPeriods': _enableTrialPeriods,
        'allowSubscriptionUpgrade': _allowSubscriptionUpgrade,
        'enableProrationCalculation': _enableProrationCalculation,
        'sendRenewalReminders': _sendRenewalReminders,
        'reminderDaysBefore': _reminderDaysBefore,
        'defaultTrialDays': _defaultTrialDays,
        'subscriptionDefaultHour': _subscriptionDefaultHour,
        'subscriptionDefaultMinute': _subscriptionDefaultMinute,
        'enableAutomaticBilling': _enableAutomaticBilling,
        'allowPartialPayments': _allowPartialPayments,
        'enableRefunds': _enableRefunds,
        'defaultPaymentMethod': _defaultPaymentMethod,
        'gracePeriodDays': _gracePeriodDays,
        'lateFeePercentage': _lateFeePercentage,
        'subscriptionAlertsEnabled': _subscriptionAlertsEnabled,
        'subscriptionAlertRenewalEnabled': _subscriptionAlertRenewalEnabled,
        'subscriptionAlertExpiredEnabled': _subscriptionAlertExpiredEnabled,
        'subscriptionWarningDays': _warningDays,
        'subscriptionAlertNewEnabled': _subscriptionAlertNewEnabled,
        'subscriptionAlertLocalEnabled': _subscriptionAlertLocalEnabled,
        'subscriptionAlertPushEnabled': _subscriptionAlertPushEnabled,
        'enableEmailNotifications': _enableEmailNotifications,
        'enableSMSNotifications': _enableSMSNotifications,
        'sendWelcomeEmails': _sendWelcomeEmails,
        'sendCancellationEmails': _sendCancellationEmails,
        'sendUpgradeNotifications': _sendUpgradeNotifications,
        'enableSectionBadges': _subscriptionAlertsEnabled,
      };

      // ⚠️ ملاحظات إعدادات توثيقية للمبرمجين المستقبليين (مدمجة):
      // [إعدادات] 'enableSectionBadges' يُضبط بقيمة _subscriptionAlertsEnabled
      // (تفعيل التنبيهات) وليس بمفتاح مستقل لأيقونات القسم → توصيف خاطئ محتمل.
      // [إعدادات] هناك ازدواجية في مصادر إعدادات الإشعارات: getSubscriptionSettings()
      // يحفظ مفاتيح مثل subscriptionAlertsEnabled/subscriptionWarningDays بينما
      // setNotificationType_enabled يستخدم مفاتيح منفصلة
      // (subscription_notify_new، subscription_alert_expired،
      // subscription_alert_expiring_soon). يُنصح بتوحيد المصدر لتجنب الخلط.
      // [إعدادات] عند الحفظ: المفتاح 'subscription_alert_expiring_soon' يُحفظ بقيمة
      await SettingsService.saveSubscriptionSettings(settings);
      await SettingsService.setNotificationTypeEnabled(
        'subscription_notify_new',
        _subscriptionAlertNewEnabled,
      );

      // حفظ حالة تنبيه انتهاء الاشتراك في الإعدادات الشخصية
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await SettingsService.saveUserNotificationSettings(uid, {
          'subscription_alert_expired_mode': _subscriptionExpiryAlertMode,
          'subscriptionWarningDays': _warningDays,
        }, rethrowOnError: true);
      }

      if (mounted) {
        // إغلاق نافذة التحميل
        try {
          Navigator.of(context).pop();
        } on Exception {
          // تجاهل الأخطاء
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الإعدادات بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        // إغلاق نافذة التحميل
        try {
          Navigator.of(context).pop();
        } on Exception {
          // تجاهل الأخطاء
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في حفظ الإعدادات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return scaffold.ResponsiveScaffold(
      appBar: _buildResponsiveAppBar(context),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: AssyrianTheme.backgroundGradient,
              ),
              child: Text(
                'إعدادات الاشتراكات',
                style: TextStyle(
                  color: AssyrianTheme.primaryGold,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('الإعدادات العامة'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      body: _buildSettingsContent(context),
      floatingActionButton: _canManageSettings
          ? FloatingActionButton(
              heroTag: 'subscriptions_settings_save_fab',
              onPressed: _settingsLoaded && !_isSaving ? _saveSettings : null,
              backgroundColor: _settingsLoaded && !_isSaving
                  ? AssyrianTheme.primaryGold
                  : Colors.grey,
              foregroundColor: AssyrianTheme.deepBlue,
              child: Icon(Icons.save, size: 28.sp),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildSettingsContent(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _loadSettings(),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // زر تمكين/إيقاف القسم
          const SliverToBoxAdapter(
            child: ModuleEnableToggle(
              moduleId: 'subscriptions_view',
              moduleName: 'قسم الاشتراكات',
              moduleIcon: Icons.subscriptions,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: _buildQuickActions(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
              child: Text(
                'إعدادات الاشتراكات',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AssyrianTheme.deepBlue,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('الإعدادات العامة للاشتراكات'),
                  _buildGeneralSettings(),
                  const SizedBox(height: 16),

                  _buildSectionHeader('إعدادات الفواتير والدفع'),
                  _buildBillingSettings(),
                  const SizedBox(height: 16),

                  _buildSectionHeader('إعدادات الإشعارات'),
                  _buildNotificationSettings(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AssyrianTheme.ivoryWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AssyrianTheme.primaryGold.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildQuickActionButton(
            icon: Icons.save,
            label: 'حفظ الإعدادات',
            onTap: _saveSettings,
            color: AssyrianTheme.primaryGold,
          ),
          _buildQuickActionButton(
            icon: Icons.refresh,
            label: 'إعادة تحميل',
            onTap: _loadSettings,
            color: AssyrianTheme.deepBlue,
          ),
          _buildQuickActionButton(
            icon: Icons.restore,
            label: 'الإعدادات الافتراضية',
            onTap: _resetToDefaults,
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 22.sp),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.sp,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _resetToDefaults() {
    setState(() {
      _enableAutoRenewal = true;
      _requirePaymentConfirmation = true;
      _enableTrialPeriods = true;
      _allowSubscriptionUpgrade = true;
      _enableProrationCalculation = true;
      _sendRenewalReminders = true;
      _reminderDaysBefore = 7;
      _defaultTrialDays = 14;
      _enableAutomaticBilling = true;
      _allowPartialPayments = false;
      _enableRefunds = true;
      _defaultPaymentMethod = 'credit_card';
      _gracePeriodDays = 3;
      _lateFeePercentage = 5.0;
      _subscriptionAlertsEnabled = false;
      _subscriptionAlertRenewalEnabled = true;
      _subscriptionAlertExpiredEnabled = true;
      _enableEmailNotifications = true;
      _enableSMSNotifications = false;
      _sendWelcomeEmails = true;
      _sendCancellationEmails = true;
      _sendUpgradeNotifications = true;
      _subscriptionAlertNewEnabled = true;
      _subscriptionAlertLocalEnabled = true;
      _subscriptionAlertPushEnabled = true;
      _subscriptionExpiryAlertMode = 'disabled';
      _warningDays
        ..clear()
        ..addAll([1, 2, 3, 7]);
      _subscriptionDefaultHour = 0;
      _subscriptionDefaultMinute = 0;
    });
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: AssyrianTheme.backgroundGradient,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AssyrianTheme.primaryGold.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        title,
        style: AssyrianTheme.titleStyle.copyWith(
          fontSize: 16.sp,
          color: AssyrianTheme.primaryGold,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildGeneralSettings() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildSwitchTile(
                'تفعيل التجديد التلقائي',
                'تجديد الاشتراكات تلقائياً عند انتهائها',
                _enableAutoRenewal,
                (value) => setState(() => _enableAutoRenewal = value),
                Icons.autorenew,
              ),
              _buildSwitchTile(
                'تطلب تأكيد الدفع',
                'يجب تأكيد الدفع قبل تجديد الاشتراك',
                _requirePaymentConfirmation,
                (value) => setState(() => _requirePaymentConfirmation = value),
                Icons.payment,
              ),
              _buildSwitchTile(
                'تفعيل فترات التجربة',
                'السماح بفترات تجربة مجانية للاشتراكات',
                _enableTrialPeriods,
                (value) => setState(() => _enableTrialPeriods = value),
                Icons.free_breakfast,
              ),
              _buildSwitchTile(
                'السماح بترقية الاشتراك',
                'يمكن للعملاء ترقية اشتراكاتهم',
                _allowSubscriptionUpgrade,
                (value) => setState(() => _allowSubscriptionUpgrade = value),
                Icons.upgrade,
              ),
              _buildSwitchTile(
                'تفعيل حساب التناسب',
                'حساب المبلغ المتناسب عند التغيير',
                _enableProrationCalculation,
                (value) => setState(() => _enableProrationCalculation = value),
                Icons.calculate,
              ),
              _buildSliderTile(
                'أيام فترة التجربة الافتراضية',
                'عدد أيام التجربة المجانية',
                _defaultTrialDays.toDouble(),
                7,
                30,
                (value) => setState(() => _defaultTrialDays = value.round()),
                Icons.schedule,
              ),
              _buildTimeTile(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillingSettings() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildSwitchTile(
                'تفعيل الفوترة التلقائية',
                'إنشاء فواتير تلقائياً للاشتراكات',
                _enableAutomaticBilling,
                (value) => setState(() => _enableAutomaticBilling = value),
                Icons.receipt_long,
              ),
              _buildSwitchTile(
                'السماح بالدفعات الجزئية',
                'يمكن دفع الاشتراك على دفعات',
                _allowPartialPayments,
                (value) => setState(() => _allowPartialPayments = value),
                Icons.payments,
              ),
              _buildSwitchTile(
                'تفعيل المبالغ المستردة',
                'السماح باسترداد مبالغ الاشتراكات',
                _enableRefunds,
                (value) => setState(() => _enableRefunds = value),
                Icons.money_off,
              ),
              _buildSliderTile(
                'أيام فترة السماح',
                'عدد الأيام بعد انتهاء الاشتراك قبل الإيقاف',
                _gracePeriodDays.toDouble(),
                1,
                14,
                (value) => setState(() => _gracePeriodDays = value.round()),
                Icons.schedule,
              ),
              _buildSliderTile(
                'نسبة رسوم التأخير (%)',
                'نسبة الرسوم الإضافية للدفع المتأخر',
                _lateFeePercentage,
                0,
                20,
                (value) => setState(() => _lateFeePercentage = value),
                Icons.percent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildSwitchTile(
                'إشعار تسجيل اشتراك جديد',
                'تنبيه فوري عند إضافة اشتراك جديد لمشترك',
                _subscriptionAlertNewEnabled,
                (value) => setState(() => _subscriptionAlertNewEnabled = value),
                Icons.add_circle_outline,
              ),
              // بطاقة موحدة لإعدادات تنبيه انتهاء الاشتراك (تكرار + أيام)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AssyrianTheme.ivoryWhite.withValues(alpha: 0.5),
                  border: Border.all(
                    color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notification_important,
                            color: AssyrianTheme.deepBlue,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'إعدادات تنبيه انتهاء الاشتراك',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    color: AssyrianTheme.deepBlue,
                                  ),
                                ),
                                Text(
                                  'التحكم في توقيت وتكرار إرسال تنبيهات انتهاء الصلاحية',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 14.h),
                      // تكرار التنبيه (معطل / مرة واحدة / يومي / أسبوعي / شهري)
                      _buildExpiryAlertModeTile(
                        'تنبيه انتهاء الاشتراك',
                        'اختر كيفية إرسال تنبيه انتهاء الاشتراك',
                      ),
                      SizedBox(height: 24.h),
                      // أيام التنبيه والتذكير قبل الانتهاء - يظهر دائماً
                      Text(
                        'تنبيه قريب من الانتهاء',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                          color: AssyrianTheme.deepBlue,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'حدد الأيام التي ترغب في إرسال تنبيهات فيها قبل تاريخ انتهاء الاشتراك',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 10.h),
                      _buildDaysDropdownTile(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<int>? _readWarningDaysSetting(Object? value) {
    if (value is List) {
      return value
          .map((day) => int.tryParse(day.toString()) ?? 0)
          .where((day) => day > 0)
          .toSet()
          .toList()
        ..sort();
    }
    if (value is! String) return null;
    final normalized = value.trim();
    if (normalized.isEmpty) return <int>[];
    final unwrapped = normalized.startsWith('[') && normalized.endsWith(']')
        ? normalized.substring(1, normalized.length - 1)
        : normalized;
    return unwrapped
        .split(',')
        .map((day) => int.tryParse(day.trim()) ?? 0)
        .where((day) => day > 0)
        .toSet()
        .toList()
      ..sort();
  }

  Widget _buildDaysDropdownTile() {
    const availableDays = [1, 2, 3, 5, 7, 14, 30];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AssyrianTheme.ivoryWhite.withValues(alpha: 0.5),
        border: Border.all(
          color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: availableDays.map((day) {
              final selected = _warningDays.contains(day);
              final label =
                  '$day ${day == 1 ? 'يوم' : (day == 2 ? 'يومان' : 'أيام')}';
              return FilterChip(
                label: Text(label),
                selected: selected,
                onSelected: (isSelected) {
                  setState(() {
                    if (isSelected) {
                      _warningDays.add(day);
                    } else {
                      _warningDays.remove(day);
                    }
                    _warningDays.sort();
                  });
                },
              );
            }).toList(),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: _warningDays.isEmpty
                  ? null
                  : () => setState(_warningDays.clear),
              icon: const Icon(Icons.clear_all),
              label: const Text('إلغاء تحديد الكل'),
            ),
          ),
          Text(
            _warningDays.isEmpty
                ? 'لن يتم إرسال تنبيه اقتراب الانتهاء.'
                : 'سيتم إرسال تنبيه قبل الانتهاء بـ: ${_warningDays.join('، ')} يوم.',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AssyrianTheme.ivoryWhite.withValues(alpha: 0.5),
          border: Border.all(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 2,
            ),
            title: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
                color: AssyrianTheme.deepBlue,
              ),
            ),
            subtitle: Text(
              subtitle,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
            ),
            value: value,
            onChanged: onChanged,
            activeThumbColor: AssyrianTheme.primaryGold,
            activeTrackColor: AssyrianTheme.primaryGold.withValues(alpha: 0.3),
            secondary: Icon(icon, color: AssyrianTheme.deepBlue, size: 20.sp),
          ),
        ),
      ),
    );
  }

  Widget _buildSliderTile(
    String title,
    String subtitle,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AssyrianTheme.ivoryWhite.withValues(alpha: 0.5),
        border: Border.all(
          color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AssyrianTheme.deepBlue, size: 18.sp),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.sp,
                        color: AssyrianTheme.deepBlue,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AssyrianTheme.primaryGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: AssyrianTheme.primaryGold.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  _formattingService.formatInteger(value.round()),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AssyrianTheme.deepBlue,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AssyrianTheme.primaryGold,
              inactiveTrackColor: AssyrianTheme.primaryGold.withValues(
                alpha: 0.25,
              ),
              thumbColor: AssyrianTheme.primaryGold,
              overlayColor: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
              trackHeight: 3,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeTile() {
    final timeString =
        '${_subscriptionDefaultHour.toString().padLeft(2, '0')}:${_subscriptionDefaultMinute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AssyrianTheme.ivoryWhite.withValues(alpha: 0.5),
        border: Border.all(
          color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time, color: AssyrianTheme.deepBlue, size: 20.sp),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'وقت الاشتراك الافتراضي',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                    color: AssyrianTheme.deepBlue,
                  ),
                ),
                Text(
                  'قيمة ابتدائية عند اختيار تاريخ البداية يدوياً؛ '
                  'الإنشاء والتجديد يأخذان وقت الوقت الحالي دائماً',
                  style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: _subscriptionDefaultHour,
                  minute: _subscriptionDefaultMinute,
                ),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: AssyrianTheme.primaryGold,
                        onSurface: AssyrianTheme.deepBlue,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null && mounted) {
                setState(() {
                  _subscriptionDefaultHour = picked.hour;
                  _subscriptionDefaultMinute = picked.minute;
                });
              }
            },
            style: TextButton.styleFrom(
              backgroundColor: AssyrianTheme.primaryGold.withValues(alpha: 0.1),
              foregroundColor: AssyrianTheme.deepBlue,
            ),
            child: Text(
              timeString,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiryAlertModeTile(String title, String subtitle) {
    final current = _subscriptionExpiryAlertMode;
    final items = const [
      {'label': 'معطل', 'value': 'disabled'},
      {'label': 'مرة واحدة فقط', 'value': 'once'},
      {'label': 'يومياً', 'value': 'daily'},
      {'label': 'أسبوعياً', 'value': 'weekly'},
      {'label': 'شهراً', 'value': 'monthly'},
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: AssyrianTheme.ivoryWhite.withValues(alpha: 0.5),
        border: Border.all(
          color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: current,
        decoration: InputDecoration(
          labelText: title,
          hintText: subtitle,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        ),
        items: items
            .map(
              (e) => DropdownMenuItem<String>(
                value: e['value'],
                child: Text(
                  e['label'] as String,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            )
            .toList(),
        onChanged: (val) =>
            setState(() => _subscriptionExpiryAlertMode = val ?? 'disabled'),
      ),
    );
  }

  PreferredSizeWidget _buildResponsiveAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: AssyrianTheme.backgroundGradient,
          boxShadow: [
            BoxShadow(
              color: AssyrianTheme.primaryGold.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
      title: Row(
        children: [
          AssyrianTheme.getLamassuForBackground(
            isDarkBackground: true,
            hasCircularBackground: false,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إعدادات الاشتراكات',
                  style: AssyrianTheme.titleStyle.copyWith(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      mobile: 18,
                    ),
                    color: AssyrianTheme.primaryGold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                Text(
                  'نظام إدارة المتاجر الآشوري',
                  style: AssyrianTheme.subtitleStyle.copyWith(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      mobile: 10,
                    ),
                    color: AssyrianTheme.ivoryWhite,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: _settingsLoaded && !_isSaving ? _saveSettings : null,
          icon: Icon(Icons.save, color: AssyrianTheme.primaryGold, size: 24.sp),
          tooltip: 'حفظ الإعدادات',
        ),
        IconButton(
          onPressed: _loadSettings,
          icon: Icon(
            Icons.refresh,
            color: AssyrianTheme.primaryGold,
            size: 24.sp,
          ),
          tooltip: 'تحديث',
        ),
      ],
    );
  }
}
