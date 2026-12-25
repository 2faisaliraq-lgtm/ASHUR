import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../core/widgets/loading_widget.dart';
import '../../../core/permissions/permission_checker.dart';
import '../../../core/theme/assyrian_theme.dart';

class GenericDrawerSection {
  final String title;
  final List<GenericDrawerItem> items;
  final String? permission;

  const GenericDrawerSection({
    required this.title,
    required this.items,
    this.permission,
  });
}

class GenericDrawerItem {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final String? permission;

  const GenericDrawerItem({
    required this.icon,
    required this.title,
    this.isSelected = false,
    required this.onTap,
    this.permission,
  });
}

class GenericDrawer extends StatefulWidget {
  const GenericDrawer({
    super.key,
    this.currentRoute,
    required this.sections,
    required this.headerTitle,
    required this.headerSubtitle,
  });
  final String? currentRoute;
  final List<GenericDrawerSection> sections;
  final String headerTitle;
  final String headerSubtitle;

  @override
  State<GenericDrawer> createState() => _GenericDrawerState();
}

class _GenericDrawerState extends State<GenericDrawer> {
  final PermissionChecker _permissionChecker = PermissionChecker();
  Map<String, bool> _userPermissions = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserPermissions();
  }

  Future<void> _loadUserPermissions() async {
    final permissions = await _permissionChecker.getUserPermissions();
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

  bool _hasPermission(String? permission) {
    if (permission == null) return true;
    return _userPermissions[permission] ?? false;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Drawer(
        backgroundColor: AssyrianTheme.ivoryWhite,
        child: LoadingWidget(message: 'جاري التحميل...'),
      );
    }

    return Drawer(
      backgroundColor: AssyrianTheme.ivoryWhite,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AssyrianTheme.ivoryWhite,
              AssyrianTheme.ivoryWhite.withValues(alpha: 0.9),
            ],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildDrawerHeader(context),
            ...widget.sections
                .where((section) => _hasPermission(section.permission))
                .map((section) => _buildDrawerSection(
                      context,
                      title: section.title,
                      items: section.items
                          .where((item) => _hasPermission(item.permission))
                          .toList(),
                    )),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return DrawerHeader(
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            flex: 3,
            child: AssyrianTheme.getLamassuForBackground(
              isDarkBackground: true,
            ),
          ),
          SizedBox(height: 4.h),
          Flexible(
            flex: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.headerTitle,
                  style: AssyrianTheme.titleStyle.copyWith(
                    fontSize: 16.sp,
                    color: AssyrianTheme.primaryGold,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 1.h),
                Text(
                  widget.headerSubtitle,
                  style: AssyrianTheme.subtitleStyle.copyWith(
                    fontSize: 9.sp,
                    color: AssyrianTheme.ivoryWhite,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSection(
    BuildContext context, {
    required String title,
    required List<GenericDrawerItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: AssyrianTheme.deepBlue.withValues(alpha: 0.7),
              letterSpacing: 0.5,
            ),
          ),
        ),
        ...items.map((item) => _buildDrawerItem(context, item)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDrawerItem(BuildContext context, GenericDrawerItem item) {
    return ListTile(
      leading: Icon(
        item.icon,
        color: item.isSelected
            ? AssyrianTheme.primaryGold
            : AssyrianTheme.deepBlue,
        size: 20.sp,
      ),
      title: Text(
        item.title,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14.sp,
          color: item.isSelected
              ? AssyrianTheme.primaryGold
              : AssyrianTheme.deepBlue,
          fontWeight: item.isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      selected: item.isSelected,
      selectedTileColor: AssyrianTheme.primaryGold.withValues(alpha: 0.1),
      // Drawer item callbacks close the drawer themselves before navigating.
      // Closing it again here popped the underlying page, which made section
      // settings look like the user had pressed Back.
      onTap: item.onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      dense: true,
    );
  }
}
