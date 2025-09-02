import 'package:flutter/material.dart';
import '../../../../widgets/table_components.dart';
import '../../../../utils/table_utils.dart';
import '../../../../models/waste.dart';

class WasteTable extends StatelessWidget {
  final List<Waste> wastes;
  final bool isMobile;
  final bool isTablet;
  final Function(int)? onDetailPressed;

  const WasteTable({
    super.key,
    required this.wastes,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (wastes.isEmpty) {
      return const BaseEmptyState(
        title: 'Tidak ada data',
        subtitle: 'Belum ada waste yang dibuat',
        icon: Icons.delete_outline,
      );
    }

    return BaseTableContainer(
      children: [
        // Table Header
        BaseTableHeaderRow(
          children: [
            BaseTableHeader(text: 'Waste Number', flex: 2),
            BaseTableHeader(text: 'Date', flex: 2),
            BaseTableHeader(text: 'Outlet', flex: 2),
            BaseTableHeader(text: 'Waste Type', flex: 2),
            BaseTableHeader(text: 'Total Items', flex: 1),
            BaseTableHeader(text: 'Total Amount', flex: 2),
            BaseTableHeader(text: 'Status', flex: 2),
            BaseTableHeader(text: 'Action', flex: 1),
          ],
        ),
        // Table Rows
        ...wastes.asMap().entries.map((entry) {
          int index = entry.key;
          Waste waste = entry.value;
          return BaseTableRow(
            isLast: index == wastes.length - 1,
            children: [
              BaseTableCell(text: waste.wasteNumber, flex: 2),
              BaseTableCell(
                text: TableUtils.formatDate(waste.wasteDate),
                flex: 2,
              ),
              BaseTableCell(
                text: TableUtils.truncateText(waste.outletName, maxLength: 25),
                flex: 2,
              ),
              BaseTableCell(
                text: TableUtils.capitalizeWords(waste.wasteType),
                flex: 2,
              ),
              BaseTableCell(
                text: TableUtils.formatNumber(waste.totalItems),
                flex: 1,
                textAlign: TextAlign.center,
              ),
              BaseTableCell(
                text: TableUtils.formatCurrency(waste.totalAmount),
                flex: 2,
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BaseStatusBadge(status: waste.status, isCompact: true),
                ),
              ),
              BaseActionCell(
                flex: 1,
                onPressed: () {
                  if (onDetailPressed != null) {
                    onDetailPressed!(waste.id);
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
