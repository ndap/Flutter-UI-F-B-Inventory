import 'package:flutter/material.dart';
import 'package:haus/screen/dashboard/material_request/widgets/index.dart'
    as widgets;

class MaterialRequestDetailDialog extends StatelessWidget {
  final Map<String, dynamic> request;

  const MaterialRequestDetailDialog({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 800,
        height: 600,
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            widgets.MaterialRequestDialogHeader(
              title: 'Material Request Detail',
              subtitle: request['docNum'] ?? 'MR-000000',
              icon: Icons.inventory_2,
              onClose: () => Navigator.of(context).pop(),
              isMobile: false,
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Request Info Section
                    widgets.MaterialRequestInfoSection(
                      title: 'Request Information',
                      icon: Icons.info_outline,
                      isMobile: false,
                      children: [
                        widgets.MaterialRequestInfoRow(
                          label: 'Request Number',
                          value: request['docNum'] ?? 'MR-000000',
                          isMobile: false,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Request Date',
                          value: request['date'] ?? 'N/A',
                          isMobile: false,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Due Date',
                          value: request['dueDate'] ?? 'N/A',
                          isMobile: false,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Outlet/Store',
                          value: request['outlet'] ?? 'Unknown Outlet',
                          isMobile: false,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Status',
                          value: request['status'] ?? 'Pending',
                          isStatus: true,
                          status: request['status'] ?? 'Pending',
                          isMobile: false,
                        ),
                        if (request['notes']?.toString().isNotEmpty ?? false)
                          widgets.MaterialRequestInfoRow(
                            label: 'Notes',
                            value: request['notes'] ?? '',
                            isMobile: false,
                          ),
                      ],
                    ),
                    // Items Section
                    widgets.MaterialRequestInfoSection(
                      title: 'Requested Items',
                      icon: Icons.list_alt,
                      isMobile: false,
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
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFE91E63,
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${index + 1}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFE91E63),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['itemName'] ?? 'Unknown Item',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Code: ${item['itemCode'] ?? 'N/A'}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${item['qty'] ?? '0'} ${item['uom'] ?? 'PCS'}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF111827),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Quantity',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        ] else ...[
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No items found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    // User Info Section
                    widgets.MaterialRequestInfoSection(
                      title: 'User Information',
                      icon: Icons.person_outline,
                      isMobile: false,
                      children: [
                        widgets.MaterialRequestInfoRow(
                          label: 'Created By',
                          value: request['createdBy'] ?? 'Unknown User',
                          isMobile: false,
                        ),
                        widgets.MaterialRequestInfoRow(
                          label: 'Created Date',
                          value: request['createdAt'] ?? 'N/A',
                          isMobile: false,
                        ),
                        if (request['approvedBy'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Approved By',
                            value: request['approvedBy'] ?? 'N/A',
                            isMobile: false,
                          ),
                        if (request['approvedAt'] != null)
                          widgets.MaterialRequestInfoRow(
                            label: 'Approved Date',
                            value: request['approvedAt'] ?? 'N/A',
                            isMobile: false,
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
              onSave: null,
              onCancel: () => Navigator.of(context).pop(),
              isSaving: false,
              showActionButtons: false,
              isMobile: false,
            ),
          ],
        ),
      ),
    );
  }
}
