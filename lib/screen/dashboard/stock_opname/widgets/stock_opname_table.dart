import 'package:flutter/material.dart';
import '../../../../widgets/table_components.dart';
import '../../../../utils/table_utils.dart';
import '../../../../models/stock_opname.dart';

class StockOpnameTable extends StatelessWidget {
  final List<StockOpname> stockOpnames;
  final bool isMobile;
  final bool isTablet;
  final Function(int)? onDetailPressed;

  const StockOpnameTable({
    super.key,
    required this.stockOpnames,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (stockOpnames.isEmpty) {
      return const BaseEmptyState(
        title: 'Tidak ada data',
        subtitle: 'Belum ada stock opname yang dibuat',
        icon: Icons.inventory,
      );
    }

    return BaseTableContainer(
      children: [
        // Table Header
        BaseTableHeaderRow(
          children: [
            BaseTableHeader(text: 'Opname Number', flex: 2),
            BaseTableHeader(text: 'Date', flex: 2),
            BaseTableHeader(text: 'Outlet', flex: 2),
            BaseTableHeader(text: 'Total Items', flex: 1),
            BaseTableHeader(text: 'Variance', flex: 1),
            BaseTableHeader(text: 'Status', flex: 2),
            BaseTableHeader(text: 'Action', flex: 1),
          ],
        ),
        // Table Rows
        ...stockOpnames.asMap().entries.map((entry) {
          int index = entry.key;
          StockOpname opname = entry.value;
          return BaseTableRow(
            isLast: index == stockOpnames.length - 1,
            children: [
              BaseTableCell(text: opname.opnameNumber, flex: 2),
              BaseTableCell(
                text: TableUtils.formatDate(opname.opnameDate),
                flex: 2,
              ),
              BaseTableCell(
                text: TableUtils.truncateText(opname.outletName, maxLength: 25),
                flex: 2,
              ),
              BaseTableCell(
                text: TableUtils.formatNumber(opname.totalItems),
                flex: 1,
                textAlign: TextAlign.center,
              ),
              BaseTableCell(
                text: TableUtils.formatNumber(opname.totalVariance),
                flex: 1,
                textAlign: TextAlign.center,
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BaseStatusBadge(
                    status: opname.status,
                    isCompact: true,
                  ),
                ),
              ),
              BaseActionCell(
                flex: 1,
                onPressed: () {
                  if (onDetailPressed != null) {
                    onDetailPressed!(opname.id);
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
