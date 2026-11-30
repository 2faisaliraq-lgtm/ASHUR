import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/assyrian_theme.dart';
import '../../core/responsive/responsive_helper.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.title = '',
    this.subtitle,
    this.actions,
    this.leading,
    this.showCloseButton = false,
    this.showRefreshButton = false,
    this.onClose,
    this.onRefresh,
    this.titleStyle,
    this.subtitleStyle,
    this.lamassu,
  });

  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showCloseButton;
  final bool showRefreshButton;
  final VoidCallback? onClose;
  final VoidCallback? onRefresh;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final Widget? lamassu;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: leading == null,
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
      leading: leading,
      title: Row(
        children: [
          lamassu ??
              AssyrianTheme.getLamassuForBackground(
                isDarkBackground: true,
                hasCircularBackground: false,
              ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: titleStyle ??
                      AssyrianTheme.titleStyle.copyWith(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          mobile: 18,
                        ),
                        color: AssyrianTheme.primaryGold,
                      ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  SizedBox(height: 1.h),
                  Text(
                    subtitle!,
                    style: subtitleStyle ??
                        AssyrianTheme.subtitleStyle.copyWith(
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
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (showCloseButton)
          IconButton(
            onPressed: onClose ?? () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.close,
              color: AssyrianTheme.primaryGold,
              size: 24.sp,
            ),
          ),
        if (showRefreshButton)
          IconButton(
            onPressed: onRefresh,
            icon: Icon(
              Icons.refresh,
              color: AssyrianTheme.primaryGold,
              size: 24.sp,
            ),
            tooltip: 'تحديث',
          ),
        if (actions != null) ...?actions,
      ],
    );
  }
}
