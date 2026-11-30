import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/responsive/responsive_scaffold.dart' as scaffold;
import '../../../core/theme/assyrian_theme.dart';
import '../../../core/permissions/permission_checker.dart';
import '../../../core/navigation/navigation_service.dart';
import './loading_widget.dart';

/// صفحة إعدادات الإجراءات السريعة عامة تُستخدم من قبل جميع الميزات.
/// تزيل التكرار بين 9 صفحات إعدادات مكررة.
class GenericQuickActionsSettingsPage extends StatefulWidget {
  const GenericQuickActionsSettingsPage({
    super.key,
    required this.title,
    required this.prefsKey,
    required this.sectionName,
    required this.actions,
    this.showPermissionCheck = false,
  });

  final String title;
  final String prefsKey;
  final String sectionName;
  final List<GenericQuickActionSetting> actions;
  final bool showPermissionCheck;

  @override
  State<GenericQuickActionsSettingsPage> createState() =>
      _GenericQuickActionsSettingsPageState();
}

class GenericQuickActionSetting {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String? permission;
  final List<String>? alternativePermissions;
  final bool defaultEnabled;

  const GenericQuickActionSetting({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.permission,
    this.alternativePermissions,
    this.defaultEnabled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'icon': icon,
      'color': color.toARGB32(),
      'permission': permission,
      'alternativePermissions': alternativePermissions,
      'defaultEnabled': defaultEnabled,
    };
  }
}

class _GenericQuickActionsSettingsPageState
    extends State<GenericQuickActionsSettingsPage> {
  late List<Map<String, dynamic>> _allActions;
  bool _isLoading = true;
  Map<String, bool> _userPermissions = {};

  @override
  void initState() {
    super.initState();
    _allActions = widget.actions
        .map((a) => {
              'id': a.id,
              'title': a.title,
              'subtitle': a.subtitle,
              'icon': a.icon,
              'color': a.color,
              'permission': a.permission,
              'alternativePermissions': a.alternativePermissions,
              'enabled': a.defaultEnabled,
            })
        .toList();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await _loadUserPermissions();
    await _loadSavedActions();
  }

  Future<void> _loadUserPermissions() async {
    if (!widget.showPermissionCheck) {
      if (mounted) setState(() => _userPermissions = {});
      return;
    }
    final permissions = await PermissionChecker().getUserPermissions();
    final permissionsMap = <String, bool>{};
    for (final permission in permissions) {
      permissionsMap[permission] = true;
    }
    if (mounted) {
      setState(() {
        _userPermissions = permissionsMap;
        _isLoading = false;
      });
    }
  }

  bool _hasPermissionForAction(Map<String, dynamic> action) {
    if (!widget.showPermissionCheck) return true;
    final permission = action['permission'] as String?;
    final alternativePermissions =
        action['alternativePermissions'] as List<String>?;
    if (permission == null) return true;
    if (_userPermissions[permission] == true) return true;
    if (alternativePermissions != null) {
      for (final altPermission in alternativePermissions) {
        if (_userPermissions[altPermission] == true) return true;
      }
    }
    return false;
  }

  Future<void> _loadSavedActions() async {
    final prefs = await SharedPreferences.getInstance();
    final savedActions = prefs.getString(widget.prefsKey);

    if (savedActions != null) {
      final List<dynamic> decoded = jsonDecode(savedActions);
      setState(() {
        for (var action in _allActions) {
          final savedAction =
              decoded.cast<Map<String, dynamic>>().firstWhere(
                    (a) => a['id'] == action['id'],
                    orElse: () => {},
                  );
          if (savedAction.isNotEmpty) {
            action['enabled'] = savedAction['enabled'] ?? false;
          }
        }
      });
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _saveActions() async {
    final enabledCount = _allActions.where((a) => a['enabled'] as bool).length;

    if (enabledCount > 2) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'يمكنك اختيار إجرائين فقط',
              style: TextStyle(fontSize: 14.sp, fontFamily: 'Cairo'),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final actionsData =
        _allActions.map((a) => {'id': a['id'], 'enabled': a['enabled']}).toList();
    await prefs.setString(widget.prefsKey, jsonEncode(actionsData));

    final navService = NavigationService();
    final currentSettings =
        Map<String, bool>.from(navService.quickActionsSettingsNotifier.value);
    for (var a in _allActions) {
      currentSettings['${widget.prefsKey.split('_')[0]}_${a['id']}'] =
          a['enabled'] as bool;
    }
    navService.quickActionsSettingsNotifier.value = currentSettings;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم حفظ الإعدادات بنجاح',
            style: TextStyle(fontSize: 14.sp, fontFamily: 'Cairo'),
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _resetToDefaults() async {
    setState(() {
      for (var action in _allActions) {
        action['enabled'] = false;
      }
    });
    await _saveActions();
  }

  @override
  Widget build(BuildContext context) {
    return scaffold.ResponsiveScaffold(
      appBar: AppBar(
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.title,
                    style: AssyrianTheme.titleStyle.copyWith(
                      fontSize: 18.sp,
                      color: AssyrianTheme.primaryGold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(
                    'اختر الإجراءات التي تريد عرضها',
                    style: AssyrianTheme.subtitleStyle.copyWith(
                      fontSize: 10.sp,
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
          TextButton.icon(
            onPressed: _resetToDefaults,
            icon: Icon(
              Icons.restore,
              color: AssyrianTheme.primaryGold,
              size: 20.sp,
            ),
            label: Text(
              'افتراضي',
              style: TextStyle(
                fontSize: 12.sp,
                fontFamily: 'Cairo',
                color: AssyrianTheme.primaryGold,
              ),
            ),
          ),
          IconButton(
            onPressed: _saveActions,
            icon: Icon(
              Icons.save_outlined,
              color: AssyrianTheme.primaryGold,
              size: 24.sp,
            ),
            tooltip: 'حفظ',
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'جاري التحميل...')
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AssyrianTheme.primaryGold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AssyrianTheme.primaryGold.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AssyrianTheme.primaryGold,
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الإجراءات السريعة',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                          color: AssyrianTheme.deepBlue,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'يمكنك اختيار إجرائين فقط للعرض في صفحة ${widget.sectionName}. قم بتفعيل الإجراءات التي تريدها.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontFamily: 'Cairo',
                          color: AssyrianTheme.deepBlue.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'الإجراءات المتاحة',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
              color: AssyrianTheme.deepBlue,
            ),
          ),
          SizedBox(height: 16.h),
          if (widget.showPermissionCheck) ...[
            if (!_allActions.any(_hasPermissionForAction)) ...[
              Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 48.sp,
                      color: Colors.grey.withValues(alpha: 0.5),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'لا توجد إجراءات متاحة',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                        color: Colors.grey.withValues(alpha: 0.7),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'ليس لديك صلاحية لأي من الإجراءات المتاحة',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: 'Cairo',
                        color: Colors.grey.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else ...[
              ..._allActions
                  .where((action) => _hasPermissionForAction(action))
                  .map((action) => _buildActionTile(action)),
            ],
          ] else ...[
            ..._allActions.map((action) => _buildActionTile(action)),
          ],
          SizedBox(height: 32.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveActions,
              icon: Icon(Icons.save, size: 20.sp),
              label: Text(
                'حفظ التغييرات',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AssyrianTheme.primaryGold,
                foregroundColor: AssyrianTheme.deepBlue,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(Map<String, dynamic> action) {
    final isEnabled = action['enabled'] as bool;
    final enabledCount =
        _allActions.where((a) => a['enabled'] as bool).length;
    final isMaxReached = enabledCount >= 2 && !isEnabled;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isMaxReached
              ? null
              : () {
                  setState(() => action['enabled'] = !isEnabled);
                },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: (action['color'] as Color)
                        .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    action['icon'] as IconData,
                    size: 24.sp,
                    color: action['color'] as Color,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action['title'] as String,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                          color: isEnabled
                              ? AssyrianTheme.deepBlue
                              : Colors.grey,
                          decoration: isEnabled
                              ? null
                              : TextDecoration.lineThrough,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        action['subtitle'] as String,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontFamily: 'Cairo',
                          color: isEnabled
                              ? Colors.grey[600]
                              : Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 0.9,
                  child: Switch(
                    value: isEnabled,
                    onChanged: isMaxReached
                        ? null
                        : (value) {
                            setState(() => action['enabled'] = value);
                          },
                    activeThumbColor: AssyrianTheme.primaryGold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
