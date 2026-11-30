import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/assyrian_theme.dart';

class GenericCard extends StatelessWidget {
  const GenericCard({
    required this.child,
    required this.onTap,
    super.key,
    this.isListView = true,
    this.elevation = 2,
    this.borderRadius = 10.0,
    this.color,
    this.margin,
  });
  final Widget child;
  final VoidCallback onTap;
  final bool isListView;
  final double elevation;
  final double borderRadius;
  final Color? color;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin ?? EdgeInsets.zero,
      elevation: elevation,
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: child,
        ),
      ),
    );
  }

  Widget buildListCard({
    required BuildContext context,
    required Widget statusIcon,
    required Widget middleContent,
    required Widget amountBadge,
    required Widget statusBadge,
    bool showAmountBadge = true,
  }) {
    return GenericCard(
      onTap: () {},
      child: Row(
        children: [
          statusIcon,
          SizedBox(width: 8.w),
          Expanded(child: middleContent),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showAmountBadge) amountBadge,
              SizedBox(height: 4.h),
              statusBadge,
            ],
          ),
        ],
      ),
    );
  }

  Widget buildGridCard({
    required BuildContext context,
    required Widget statusIcon,
    required Widget title,
    required Widget subtitle,
    required Widget amount,
    required Widget statusBadge,
  }) {
    return GenericCard(
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              statusIcon,
              const Spacer(),
              statusBadge,
            ],
          ),
          SizedBox(height: 8.h),
          title,
          SizedBox(height: 4.h),
          subtitle,
          const Spacer(),
          amount,
        ],
      ),
    );
  }

  static Widget statusIconContainer({
    required IconData icon,
    required Color color,
    required double size,
    Widget? badge,
  }) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              icon,
              size: size,
              color: color.withValues(alpha: 0.5),
            ),
          ),
          if (badge != null) ...[badge],
        ],
      ),
    );
  }

  static Widget statusBadge({
    required String label,
    required Color color,
    required double fontSize,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Widget amountBadge({
    required String text,
    required Color color,
    required bool exceedingLimit,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: exceedingLimit
            ? Colors.red.withValues(alpha: 0.1)
            : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
          color: exceedingLimit ? Colors.red : color,
        ),
      ),
    );
  }
}
