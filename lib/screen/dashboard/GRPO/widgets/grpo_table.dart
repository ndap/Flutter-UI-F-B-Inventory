import 'package:flutter/material.dart';
import '../../../../widgets/table_components.dart';
import '../../../../utils/table_utils.dart';
import '../../../../models/grpo.dart';

class GRPOTable extends StatelessWidget {
  final List<PurchaseOrder> grpoItems;
  final bool isMobile;
  final bool isTablet;
  final Function(int)? onDetailPressed;

  const GRPOTable({
    super.key,
    required this.grpoItems,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (grpoItems.isEmpty) {
      return const BaseEmptyState(
        title: 'Tidak ada data',
        subtitle: 'Belum ada GRPO yang dibuat',
        icon: Icons.receipt_long,
      );
    }

    return BaseTableContainer(
      children: [
        // Table Header
        BaseTableHeaderRow(
          children: [
            BaseTableHeader(text: 'PO Number', flex: 2),
            BaseTableHeader(text: 'Date', flex: 2),
            BaseTableHeader(text: 'Supplier', flex: 2),
            BaseTableHeader(text: 'Shipper', flex: 2),
            BaseTableHeader(text: 'Status', flex: 2),
            BaseTableHeader(text: 'Action', flex: 1),
          ],
        ),
        // Table Rows
        ...grpoItems.asMap().entries.map((entry) {
          int index = entry.key;
          PurchaseOrder grpo = entry.value;
          return BaseTableRow(
            isLast: index == grpoItems.length - 1,
            children: [
              BaseTableCell(text: grpo.noPo, flex: 2),
              BaseTableCell(text: TableUtils.formatDate(grpo.date), flex: 2),
              BaseTableCell(
                text: TableUtils.truncateText(grpo.supplier, maxLength: 25),
                flex: 2,
              ),
              BaseTableCell(text: grpo.shipper ?? 'N/A', flex: 2),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BaseStatusBadge(status: grpo.status, isCompact: true),
                ),
              ),
              BaseActionCell(
                flex: 1,
                onPressed: () {
                  if (onDetailPressed != null) {
                    onDetailPressed!(grpo.id);
                  }
                },
              ),
            ],
          );
        }),
      ],
    );
  }
}
