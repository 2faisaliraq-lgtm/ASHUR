import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/expense_entity.dart';
import 'expense_card.dart';

class ExpensesGrid extends StatelessWidget {
  const ExpensesGrid({
    required this.expenses,
    required this.onExpenseTap,
    super.key,
    this.isGridView = false,
  });
  final List<ExpenseEntity> expenses;
  final Function(ExpenseEntity) onExpenseTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<ExpenseEntity>(
      items: expenses,
      onItemTap: onExpenseTap,
      isGridView: isGridView,
      emptyIcon: Icons.receipt_long_outlined,
      emptyTitle: 'لا توجد مصاريف',
      emptyMessage: 'ابدأ بإضافة مصروف جديد',
      itemBuilder: (context, expense) {
        if (isGridView) {
          return ExpenseCard(
            expense: expense,
            onTap: () => onExpenseTap(expense),
            isListView: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ExpenseCard(
            expense: expense,
            onTap: () => onExpenseTap(expense),
          ),
        );
      },
    );
  }
}

