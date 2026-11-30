import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/customer_entity.dart';
import 'customer_card.dart';

class CustomersGrid extends StatelessWidget {
  const CustomersGrid({
    required this.customers,
    required this.onCustomerTap,
    required this.isGridView,
    super.key,
  });
  final List<CustomerEntity> customers;
  final Function(CustomerEntity) onCustomerTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<CustomerEntity>(
      items: customers,
      onItemTap: onCustomerTap,
      isGridView: isGridView,
      emptyIcon: Icons.people_outline,
      emptyTitle: 'لا يوجد عملاء',
      emptyMessage: 'ابدأ بإضافة عميل جديد',
      itemBuilder: (context, customer) {
        if (isGridView) {
          return CustomerCard(
            customer: customer,
            onTap: () => onCustomerTap(customer),
            isListView: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: CustomerCard(
            customer: customer,
            onTap: () => onCustomerTap(customer),
          ),
        );
      },
    );
  }
}

