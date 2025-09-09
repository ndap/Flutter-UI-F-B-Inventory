import 'package:flutter/material.dart';
import '../../../../widgets/table_components.dart';
import '../../../../utils/table_utils.dart';
import '../../../../models/material_request.dart';

class MaterialRequestTable extends StatelessWidget {
  final List<MaterialRequest> materialRequests;
  final Function(String)? onDetailPressed;
  final Function(String)? onEditPressed;

  const MaterialRequestTable({
    super.key,
    required this.materialRequests,
    this.onDetailPressed,
    this.onEditPressed,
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
            BaseTableHeader(text: 'No. Request', flex: 2),
            BaseTableHeader(text: 'Tanggal', flex: 2),
            BaseTableHeader(text: 'Outlet/Store', flex: 2),
            BaseTableHeader(text: 'Qty', flex: 1),
            BaseTableHeader(text: 'Due Date', flex: 2),
            BaseTableHeader(text: 'Status', flex: 2),
            BaseTableHeader(text: 'Actions', flex: 2),
          ],
        ),
        // Table Rows
        ...materialRequests.asMap().entries.map((entry) {
          int index = entry.key;
          MaterialRequest request = entry.value;
          return BaseTableRow(
            isLast: index == materialRequests.length - 1,
            children: [
              // No. Request
              BaseTableCell(text: request.materialRequestId, flex: 2),
              // Tanggal
              BaseTableCell(
                text: TableUtils.formatDate(
                  request.requestedDate?.toIso8601String(),
                ),
                flex: 2,
              ),
              // Outlet/Store
              BaseTableCell(
                text: request.createdBy?.fullName ?? 'N/A',
                flex: 2,
              ),
              // Qty (sum of item quantities)
              BaseTableCell(
                text: request.details
                    .fold<int>(0, (sum, d) => sum + (d.quantity))
                    .toString(),
                flex: 1,
              ),
              // Due Date
              BaseTableCell(
                text: TableUtils.formatDate(request.dueDate?.toIso8601String()),
                flex: 2,
              ),
              // Status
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
              // Actions
              Expanded(
                flex: 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Edit button (only for pending requests)
                    if (request.status.toLowerCase() == 'pending' &&
                        onEditPressed != null)
                      IconButton(
                        onPressed: () =>
                            onEditPressed!(request.materialRequestId),
                        icon: const Icon(
                          Icons.edit,
                          size: 16,
                          color: Colors.blue,
                        ),
                        tooltip: 'Edit',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.blue[50],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    if (request.status.toLowerCase() == 'pending' &&
                        onEditPressed != null)
                      const SizedBox(width: 8),
                    // Detail button
                    IconButton(
                      onPressed: () {
                        if (onDetailPressed != null) {
                          onDetailPressed!(request.materialRequestId);
                        }
                      },
                      icon: const Icon(
                        Icons.visibility,
                        size: 16,
                        color: Colors.green,
                      ),
                      tooltip: 'View Details',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.green[50],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
