import 'package:flutter/material.dart';
import '../../../../widgets/table_components.dart';
import '../../../../utils/table_utils.dart';
import '../../../../models/material_request.dart';

class MaterialRequestTable extends StatelessWidget {
  final List<MaterialRequest> materialRequests;
  final Function(String)? onDetailPressed;

  const MaterialRequestTable({
    super.key,
    required this.materialRequests,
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
                text:
                    request.createdBy?.storeLocation?['store_name'] ??
                    request.createdBy?.area?['area_name'] ??
                    request.createdBy?.fullName ??
                    'N/A',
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
                    // Detail button only
                    ElevatedButton(
                      onPressed: () {
                        if (onDetailPressed != null) {
                          onDetailPressed!(request.materialRequestId);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E63),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Detail',
                        style: TextStyle(fontSize: 12),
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
