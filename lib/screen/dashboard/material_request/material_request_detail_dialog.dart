import 'package:flutter/material.dart';
import 'package:haus/utils/responsive.dart';
import 'package:haus/screen/dashboard/material_request/widgets/index.dart'
    as widgets;

class MaterialRequestDetailDialog extends StatelessWidget {
  final Map<String, dynamic> request;

  const MaterialRequestDetailDialog({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: isMobile ? double.infinity : 800,
        height: isMobile ? double.infinity : 600,
        margin: isMobile ? EdgeInsets.zero : const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: isMobile ? null : BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            widgets.MaterialRequestDialogHeader(
              title: 'Material Request Detail',
              subtitle: request['docNum'] ?? 'MR-000000',
              icon: Icons.inventory_2,
              onClose: () => Navigator.of(context).pop(),
              isMobile: isMobile,
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Request Info Section
                    widgets.MaterialRequestInfoSection(
                      title: 'Request Information',
                      icon: Icons.info_outline,
                      isMobile: isMobile,
                      children: [
                        widgets.MaterialRequestInfoRow(
                          label: 'Request Number',
                          value: request['docNum'] ?? 'MR-000000',
                          isMobile: isMobile,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Request Date',
                          value: request['date'] ?? 'N/A',
                          isMobile: isMobile,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Due Date',
                          value: request['dueDate'] ?? 'N/A',
                          isMobile: isMobile,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Outlet/Store',
                          value: request['outlet'] ?? 'Unknown Outlet',
                          isMobile: isMobile,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Status',
                          value: request['status'] ?? 'Pending',
                          isStatus: true,
                          status: request['status'] ?? 'Pending',
                          isMobile: isMobile,
                        ),
                        if (request['notes']?.toString().isNotEmpty ?? false)
                          widgets.MaterialRequestInfoRow(
                            label: 'Notes',
                            value: request['notes'] ?? '',
                            isMobile: isMobile,
                          ),
                      ],
                    ),
                    // Items Section
                    widgets.MaterialRequestInfoSection(
                      title: 'Requested Items',
                      icon: Icons.list_alt,
                      isMobile: isMobile,
                      children: [
                        if (request['items'] != null) ...[
                          ...(request['items'] as List).asMap().entries.map((
                            entry,
                          ) {
                            int index = entry.key;
                            Map<String, dynamic> item = entry.value;
                            return Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Item ${index + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildItemInfo(
                                          'Code',
                                          item['itemCode'] ?? 'N/A',
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildItemInfo(
                                          'Name',
                                          item['itemName'] ?? 'N/A',
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildItemInfo(
                                          'Qty',
                                          '${item['qty'] ?? 0}',
                                        ),
                                      ),
                                      Expanded(
                                        child: _buildItemInfo(
                                          'Unit',
                                          item['uom'] ?? 'N/A',
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (item['notes']?.toString().isNotEmpty ??
                                      false) ...[
                                    const SizedBox(height: 8),
                                    _buildItemInfo(
                                      'Notes',
                                      item['notes'] ?? '',
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }),
                        ] else ...[
                          const Text(
                            'No items found',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                    // User Info Section
                    widgets.MaterialRequestInfoSection(
                      title: 'User Information',
                      icon: Icons.person_outline,
                      isMobile: isMobile,
                      children: [
                        widgets.MaterialRequestInfoRow(
                          label: 'Created By',
                          value: request['createdBy'] ?? 'Unknown User',
                          isMobile: isMobile,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Created Date',
                          value: request['createdAt'] ?? 'N/A',
                          isMobile: isMobile,
                        ),
                        if (request['approvedBy'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Approved By',
                            value: request['approvedBy'] ?? 'N/A',
                            isMobile: isMobile,
                          ),
                        if (request['approvedAt'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Approved Date',
                            value: request['approvedAt'] ?? 'N/A',
                            isMobile: isMobile,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Actions
            widgets.MaterialRequestDialogActions(
              onClose: () => Navigator.of(context).pop(),
              isMobile: isMobile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
