import 'package:flutter/material.dart';
import 'material_request_card.dart';
import 'table_components.dart';
import 'empty_state.dart';

class MaterialRequestTable extends StatelessWidget {
  final List<Map<String, dynamic>> materialRequests;
  final bool isMobile;
  final bool isTablet;
  final void Function(int)? onDetailPressed;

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
      return MaterialRequestGenericEmptyState(
        message: 'No material requests found',
        isMobile: isMobile,
      );
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: materialRequests.length,
        itemBuilder: (context, index) {
          final materialRequest = materialRequests[index];
          return MaterialRequestCard(
            materialRequest: materialRequest,
            onTap: () {
              if (onDetailPressed != null) {
                // Extract ID from docNum (assuming format like 'MR-2024-001')
                final docNum = materialRequest['docNum'] as String;
                final idMatch = RegExp(r'MR-\d{4}-(\d+)').firstMatch(docNum);
                final id = idMatch != null ? int.parse(idMatch.group(1)!) : 1;
                onDetailPressed!(id);
              }
            },
          );
        },
      );
    } else {
      return SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              // Table Header
              _buildTableHeader(),
              // Table Rows
              ...materialRequests.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> materialRequest = entry.value;
                return _buildTableRow(
                  materialRequest,
                  index,
                  materialRequests.length,
                  onDetailPressed,
                );
              }),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          MaterialRequestTableHeader(text: 'DocNum', flex: 2),
          MaterialRequestTableHeader(text: 'Date', flex: 2),
          MaterialRequestTableHeader(text: 'Outlet', flex: 2),
          MaterialRequestTableHeader(text: 'Items', flex: 1),
          MaterialRequestTableHeader(text: 'Status', flex: 2),
          MaterialRequestTableHeader(text: 'Action', flex: 1),
        ],
      ),
    );
  }

  Widget _buildTableRow(
    Map<String, dynamic> materialRequest,
    int index,
    int totalLength,
    void Function(int)? onDetailPressed,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: index == totalLength - 1
                ? Colors.transparent
                : const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          MaterialRequestTableCell(
            text: materialRequest['docNum'] ?? 'MR-000000',
            flex: 2,
          ),
          MaterialRequestTableCell(
            text: materialRequest['date'] ?? 'N/A',
            flex: 2,
          ),
          MaterialRequestTableCell(
            text: materialRequest['outlet'] ?? 'Unknown Outlet',
            flex: 2,
          ),
          MaterialRequestTableCell(
            text: (materialRequest['itemsCount'] ?? 0).toString(),
            flex: 1,
          ),
          MaterialRequestStatusCell(
            status: materialRequest['status'] ?? 'Pending',
            flex: 2,
          ),
          MaterialRequestActionCell(
            flex: 1,
            onDetailPressed: onDetailPressed,
            materialRequest: materialRequest,
          ),
        ],
      ),
    );
  }
}
