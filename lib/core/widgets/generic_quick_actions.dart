import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/widgets/loading_widget.dart';
import '../../../core/permissions/permission_checker.dart';
import '../../../core/responsive/responsive_helper.dart';
import '../../../core/theme/assyrian_theme.dart';
import '../../../core/navigation/navigation_service.dart';

class GenericQuickActionConfig {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String? permission;
  final String? createPermission;
  final String? viewPermission;
  final VoidCallback? onTap;
  final bool defaultEnabled;

  const GenericQuickActionConfig({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.permission,
    this.createPermission,
    this.viewPermission,
    this.onTap,
    this.defaultEnabled = false,
  });
}

class GenericQuickActions extends StatefulWidget {
  const GenericQuickActions({
    super.key,
    required this.configs,
    required this.prefsKey,
    this.onRefresh,
    this.onSettings,
    this.onAdd,
  });
  final List<GenericQuickActionConfig> configs;
  final String prefsKey;
  final VoidCallback? onRefresh;
  final VoidCallback? onSettings;
  final VoidCallback? onAdd;

  @override
  State<GenericQuickActions> createState() => _GenericQuickActionsState();
}

class _GenericQuickActionsState extends State<GenericQuickActions> {
  final PermissionChecker _permissionChecker = PermissionChecker();
  Map<String, bool> _userPermissions = {};
  Map<String, bool> _savedSettings = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
    NavigationService().quickActionsSettingsNotifier.addListener(
      _onSettingsChanged,
    );
  }

  void _onSettingsChanged() {
    if (mounted) {
      setState(() {
        _loadAllData();
      });
    }
  }

  @override
  void dispose() {
    NavigationService().quickActionsSettingsNotifier
        .removeListener(_onSettingsChanged);
    super.dispose();
  }

  Future<void> _loadAllData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedActions = prefs.getString(widget.prefsKey);

    final settings = <String, bool>{};
    for (final config in widget.configs) {
      settings[config.id] = config.defaultEnabled;
    }

    if (savedActions != null) {
      try {
        final List<dynamic> decoded = jsonDecode(savedActions);
        for (var item in decoded) {
          final id = item['id'] as String?;
          final enabled = item['enabled'] as bool?;
          if (id != null && enabled != null && settings.containsKey(id)) {
            settings[id] = enabled;
          }
        }
      } on FormatException {
        // Invalid cached settings, use defaults
      }
    }

    final permissions = await _permissionChecker.getUserPermissions();
    final permissionsMap = <String, bool>{};
    for (final permission in permissions) {
      permissionsMap[permission] = true;
    }

    if (mounted) {
      setState(() {
        _savedSettings = settings;
        _userPermissions = permissionsMap;
        _isLoading = false;
      });
    }
  }

  bool _hasPermission(String? permission) {
    if (permission == null) return true;
    return _userPermissions[permission] ?? false;
  }

  bool _isActionEnabled(GenericQuickActionConfig config) {
    return _savedSettings[config.id] ?? config.defaultEnabled;
  }

  bool _canShowAction(GenericQuickActionConfig config) {
    if (!hasCreateOrViewPermission(config)) return false;
    return _isActionEnabled(config);
  }

  bool hasCreateOrViewPermission(GenericQuickActionConfig config) {
    if (config.createPermission != null &&
        config.viewPermission != null) {
      return _hasPermission(config.createPermission) ||
          _hasPermission(config.viewPermission);
    }
    if (config.createPermission != null) {
      return _hasPermission(config.createPermission);
    }
    if (config.viewPermission != null) {
      return _hasPermission(config.viewPermission);
    }
    if (config.permission != null) {
      return _hasPermission(config.permission);
    }
    return true;
  }

  int _countAvailableActions() {
    int count = 0;
    for (final config in widget.configs) {
      if (_canShowAction(config)) count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: const LoadingWidget(message: 'جاري التحميل...'),
      );
    }

    final availableActionsCount = _countAvailableActions();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.flash_on_outlined,
                    color: AssyrianTheme.primaryGold,
                    size: 20.sp,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'الإجراءات السريعة',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AssyrianTheme.deepBlue,
                          fontSize: 14.sp,
                        ),
                  ),
                ],
              ),
              if (availableActionsCount > 2 && widget.onSettings != null)
                TextButton.icon(
                  onPressed: widget.onSettings,
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: Text(
                    'عرض جميع الإجراءات',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontFamily: 'Cairo',
                      color: AssyrianTheme.primaryGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AssyrianTheme.primaryGold,
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
          ),
          SizedBox(height: 6.h),
          _buildActionsGrid(context),
        ],
      ),
    );
  }

  Widget _buildActionsGrid(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final childAspectRatio = isMobile ? 3.5 : 5.0;

    final allActions = <Widget>[];

    for (final config in widget.configs) {
      if (!_canShowAction(config)) continue;

      VoidCallback? onTap;
      if (config.id == 'refresh' && widget.onRefresh != null) {
        onTap = widget.onRefresh;
      } else if (config.id == 'add' && widget.onAdd != null) {
        onTap = widget.onAdd;
      } else {
        onTap = config.onTap;
      }

      allActions.add(
        _buildActionCard(
          context,
          icon: config.icon,
          title: config.title,
          subtitle: config.subtitle,
          color: config.color,
          onTap: onTap,
        ),
      );
    }

    if (allActions.isEmpty) return const SizedBox.shrink();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 4.w,
        mainAxisSpacing: 4.h,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: allActions.length,
      itemBuilder: (context, index) => allActions[index],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: AssyrianTheme.deepBlue,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 9.sp, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 4.w),
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16.sp, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
