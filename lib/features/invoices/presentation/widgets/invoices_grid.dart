import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/generic_grid.dart';
import '../../domain/entities/invoice_entity.dart';
import 'invoice_card.dart';

class InvoicesGrid extends StatelessWidget {
  const InvoicesGrid({
    required this.invoices,
    required this.onInvoiceTap,
    super.key,
    this.isGridView = false,
  });
  final List<InvoiceEntity> invoices;
  final Function(InvoiceEntity) onInvoiceTap;
  final bool isGridView;

  @override
  Widget build(BuildContext context) {
    return GenericGrid<InvoiceEntity>(
      items: invoices,
      onItemTap: onInvoiceTap,
      isGridView: isGridView,
      emptyIcon: Icons.receipt_long_outlined,
      emptyTitle: 'لا توجد فواتير',
      emptyMessage: 'ابدأ بإضافة فاتورة جديدة',
      itemBuilder: (context, invoice) {
        if (isGridView) {
          return InvoiceCard(
            invoice: invoice,
            onTap: () => onInvoiceTap(invoice),
            isListView: false,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: InvoiceCard(
            invoice: invoice,
            onTap: () => onInvoiceTap(invoice),
          ),
        );
      },
    );
  }
}

