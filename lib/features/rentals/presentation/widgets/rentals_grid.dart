import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/rental_entity.dart';
import 'rental_card.dart';

class RentalsGrid extends StatelessWidget {
  const RentalsGrid({
    required this.rentals,
    required this.onRentalTap,
    super.key,
    this.isGridView = false,
  });
  final List<RentalEntity> rentals;
  final Function(RentalEntity) onRentalTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<RentalEntity>(
      items: rentals,
      onItemTap: onRentalTap,
      isGridView: isGridView,
      emptyIcon: Icons.home_work_outlined,
      emptyTitle: 'لا توجد إيجارات',
      emptyMessage: 'ابدأ بإضافة عقد إيجار جديد',
      itemBuilder: (context, rental) {
        if (isGridView) {
          return RentalCard(
            rental: rental,
            onTap: () => onRentalTap(rental),
            isListView: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: RentalCard(
            rental: rental,
            onTap: () => onRentalTap(rental),
          ),
        );
      },
    );
  }
}

