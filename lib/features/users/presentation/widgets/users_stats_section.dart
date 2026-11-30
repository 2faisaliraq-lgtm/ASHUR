import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/services/formatting_service.dart';
import '../../../../core/widgets/generic_stats_section.dart';

class UsersStatsSection extends StatelessWidget {
  UsersStatsSection({
    required this.users,
    required this.onFilterSelected,
    this.statistics,
    super.key,
  });
  final List<dynamic> users;
  final ValueChanged<String> onFilterSelected;
  final Map<String, int>? statistics;

  final FormattingService _formattingService =
      GetIt.instance<FormattingService>();

  @override
  Widget build(BuildContext context) {
    final totalUsers = statistics?['total'] ?? users.length;
    final activeUsers =
        statistics?['active'] ?? users.where((u) => (u as dynamic).isActive).length;
    final inactiveUsers =
        statistics?['inactive'] ?? (totalUsers - activeUsers);
    final admins =
        statistics?['admins'] ??
        users.where((u) {
          final roleIds = (u as dynamic).roleIds ?? <String>[];
          final roles = (u as dynamic).roles ?? <dynamic>[];
          return roleIds.contains('admin') ||
              roles.any((role) => role.id == 'admin' || role.name == 'admin');
        }).length;

    final items = <GenericStatItem>[
      GenericStatItem(
        title: 'إجمالي المستخدمين',
        value: _formattingService.formatInteger(totalUsers),
        icon: Icons.people_outline,
        color: const Color(0xFF1B365D),
        onTap: () => onFilterSelected('all'),
      ),
      GenericStatItem(
        title: 'نشط',
        value: _formattingService.formatInteger(activeUsers),
        icon: Icons.check_circle_outline,
        color: Colors.green,
        onTap: () => onFilterSelected('active'),
      ),
      GenericStatItem(
        title: 'غير نشط',
        value: _formattingService.formatInteger(inactiveUsers),
        icon: Icons.cancel_outlined,
        color: Colors.orange,
        onTap: () => onFilterSelected('inactive'),
      ),
      GenericStatItem(
        title: 'المدراء',
        value: _formattingService.formatInteger(admins),
        icon: Icons.admin_panel_settings_outlined,
        color: Colors.purple,
        onTap: () => onFilterSelected('admins'),
      ),
    ];

    return GenericStatsSection(
      title: 'نظرة عامة على المستخدمين',
      items: items,
    );
  }
}


