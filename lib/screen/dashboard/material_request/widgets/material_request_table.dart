import 'package:flutter/material.dart';
import '../../../../widgets/table_components.dart';
import '../../../../utils/table_utils.dart';
import '../../../../models/material_request.dart';

class MaterialRequestTable extends StatelessWidget {
  final List<MaterialRequest> materialRequests;
  final bool isMobile;
  final bool isTablet;
  final Function(int)? onDetailPressed;

  const MaterialRequestTable({
    super.key,
    required this.materialRequests,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (materialRequests.isEmpty) {
      return const BaseEmptyState(
        title: 'Tidak ada data',
        subtitle: 'Belum ada material request yang dibuat',
        icon: Icons.inventory_2,
      );
    }

    return BaseTableContainer(
      children: [
        // Table Header
        BaseTableHeaderRow(
          children: [
            BaseTableHeader(text: 'Request Number', flex: 2),
            BaseTableHeader(text: 'Requested Date', flex: 2),
            BaseTableHeader(text: 'Due Date', flex: 2),
            BaseTableHeader(text: 'Created By', flex: 2),
            BaseTableHeader(text: 'Status', flex: 2),
            BaseTableHeader(text: 'Action', flex: 1),
          ],
        ),
        // Table Rows
        ...materialRequests.asMap().entries.map((entry) {
          int index = entry.key;
          MaterialRequest request = entry.value;
          return BaseTableRow(
            isLast: index == materialRequests.length - 1,
            children: [
              BaseTableCell(text: request.requestNumber, flex: 2),
              BaseTableCell(
                text: TableUtils.formatDate(request.requestedDate),
                flex: 2,
              ),
              BaseTableCell(
                text: TableUtils.formatDate(request.dueDate),
                flex: 2,
              ),
              BaseTableCell(
                text: request.createdBy?.fullName ?? 'N/A',
                flex: 2,
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BaseStatusBadge(
                    status: request.status,
                    isCompact: true,
                  ),
                ),
              ),
              BaseActionCell(
                flex: 1,
                onPressed: () {
                  if (onDetailPressed != null) {
                    onDetailPressed!(request.id);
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
