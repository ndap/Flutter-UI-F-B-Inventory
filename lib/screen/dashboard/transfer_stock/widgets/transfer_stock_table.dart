import 'package:flutter/material.dart';
import '../../../../widgets/components/table.dart';
import '../../../../utils/table_utils.dart';
import '../../../../utils/number_utils.dart';
import '../../../../models/transfer.dart';

class TransferStockTable extends StatelessWidget {
  final List<Transfer> transfers;
  final bool isMobile;
  final bool isTablet;
  final Function(int)? onDetailPressed;
  final String transferType; // 'in' atau 'out'

  const TransferStockTable({
    super.key,
    required this.transfers,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
    required this.transferType,
  });

  @override
  Widget build(BuildContext context) {
    if (transfers.isEmpty) {
      final typeText = transferType.toLowerCase() == 'in' ? 'masuk' : 'keluar';
      return BaseEmptyState(
        title: 'Tidak ada data',
        subtitle: 'Belum ada transfer stock $typeText yang dibuat',
        icon: transferType.toLowerCase() == 'in' ? Icons.input : Icons.output,
      );
    }

    return BaseTableContainer(
      children: [
        BaseTableHeaderRow(
          children: [
            BaseTableHeader(text: 'Transfer Number', flex: 2),
            BaseTableHeader(text: 'Date', flex: 2),
            BaseTableHeader(
              text: transferType.toLowerCase() == 'in'
                  ? 'From Outlet'
                  : 'To Outlet',
              flex: 2,
            ),
            BaseTableHeader(text: 'Total Items', flex: 1),
            BaseTableHeader(text: 'Total Amount', flex: 2),
            BaseTableHeader(text: 'Status', flex: 2),
            BaseTableHeader(text: 'Action', flex: 1),
          ],
        ),
        ...transfers.asMap().entries.map((entry) {
          int index = entry.key;
          Transfer transfer = entry.value;
          return BaseTableRow(
            isLast: index == transfers.length - 1,
            children: [
              BaseTableCell(text: transfer.transferNumber, flex: 2),
              BaseTableCell(
                text: TableUtils.formatDate(transfer.transferDate),
                flex: 2,
              ),
              BaseTableCell(
                text: transferType.toLowerCase() == 'in'
                    ? TableUtils.truncateText(
                        transfer.fromOutlet,
                        maxLength: 25,
                      )
                    : TableUtils.truncateText(transfer.toOutlet, maxLength: 25),
                flex: 2,
              ),
              BaseTableCell(
                text: TableUtils.formatNumber(transfer.totalItems),
                flex: 1,
                textAlign: TextAlign.center,
              ),
              BaseTableCell(
                text: NumberUtils.formatCurrency(transfer.totalAmount),
                flex: 2,
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BaseStatusBadge(
                    status: transfer.status,
                    isCompact: true,
                  ),
                ),
              ),
              BaseActionCell(
                flex: 1,
                onPressed: () {
                  if (onDetailPressed != null) {
                    onDetailPressed!(transfer.id);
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
