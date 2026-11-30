import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/user_management_entity.dart';
import 'user_card.dart';

class UsersGrid extends StatelessWidget {
  const UsersGrid({
    required this.users,
    required this.onUserTap,
    super.key,
    this.isGridView = false,
  });
  final List<UserManagementEntity> users;
  final Function(UserManagementEntity) onUserTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<UserManagementEntity>(
      items: users,
      onItemTap: onUserTap,
      isGridView: isGridView,
      emptyIcon: Icons.people_outline,
      emptyTitle: 'لا يوجد مستخدمين',
      emptyMessage: 'ابدأ بإضافة مستخدم جديد',
      itemBuilder: (context, user) {
        if (isGridView) {
          return UserCard(
            user: user,
            onTap: () => onUserTap(user),
            isListView: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: UserCard(
            user: user,
            onTap: () => onUserTap(user),
          ),
        );
      },
    );
  }
}

