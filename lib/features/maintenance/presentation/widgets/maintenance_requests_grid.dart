import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/maintenance_request_entity.dart';
import 'maintenance_card.dart';

class MaintenanceRequestsGrid extends StatelessWidget {
  const MaintenanceRequestsGrid({
    required this.requests,
    required this.onRequestTap,
    super.key,
    this.isGridView = false,
  });
  final List<MaintenanceRequestEntity> requests;
  final Function(MaintenanceRequestEntity) onRequestTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<MaintenanceRequestEntity>(
      items: requests,
      onItemTap: onRequestTap,
      isGridView: isGridView,
      emptyIcon: Icons.build_outlined,
      emptyTitle: 'لا توجد طلبات صيانة',
      emptyMessage: 'ابدأ بإضافة طلب صيانة جديد',
      itemBuilder: (context, request) {
        if (isGridView) {
          return MaintenanceCard(
            request: request,
            onTap: () => onRequestTap(request),
            isListView: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: MaintenanceCard(
            request: request,
            onTap: () => onRequestTap(request),
          ),
        );
      },
    );
  }
}

