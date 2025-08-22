import 'package:flutter/material.dart';

class DesktopAreaOutletTable extends StatelessWidget {
  final List<Map<String, dynamic>> areaOutlets;
  final Function(Map<String, dynamic>) onEdit;
  final Function(Map<String, dynamic>) onViewDetails;
  final Function(Map<String, dynamic>) onViewOutlets;
  final VoidCallback onAddNew;

  const DesktopAreaOutletTable({
    super.key,
    required this.areaOutlets,
    required this.onEdit,
    required this.onViewDetails,
    required this.onViewOutlets,
    required this.onAddNew,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: Colors.white,
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Area Outlet',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Manager Area',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Outlet Count',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Actions',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          // Table Body
          Expanded(
            child: ListView.builder(
              itemCount: areaOutlets.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final areaOutlet = areaOutlets[index];
                return DesktopAreaOutletRow(
                  areaOutlet: areaOutlet,
                  onEdit: () => onEdit(areaOutlet),
                  onViewDetails: () => onViewDetails(areaOutlet),
                  onViewOutlets: () => onViewOutlets(areaOutlet),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DesktopAreaOutletRow extends StatelessWidget {
  final Map<String, dynamic> areaOutlet;
  final VoidCallback onEdit;
  final VoidCallback onViewDetails;
  final VoidCallback onViewOutlets;

  const DesktopAreaOutletRow({
    super.key,
    required this.areaOutlet,
    required this.onEdit,
    required this.onViewDetails,
    required this.onViewOutlets,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.2), width: 1),
        ),
      ),
      child: Row(
        children: [
          // Area Outlet Info
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  areaOutlet['name'] ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF111827),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  areaOutlet['code'] ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontFamily: 'monospace',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Manager
          Expanded(
            flex: 2,
            child: Text(
              areaOutlet['manager_area'] ?? 'N/A',
              style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Outlet Count
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.store, size: 14, color: const Color(0xFF3B82F6)),
                  const SizedBox(width: 4),
                  Text(
                    '${areaOutlet['outlet_count'] ?? 0}',
                    style: const TextStyle(
                      color: Color(0xFF3B82F6),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Actions
          Expanded(
            flex: 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onViewOutlets,
                  icon: const Icon(
                    Icons.store,
                    color: Color(0xFF3B82F6),
                    size: 20,
                  ),
                  tooltip: 'View Outlets',
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
                IconButton(
                  onPressed: onViewDetails,
                  icon: const Icon(
                    Icons.info_outline,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                  tooltip: 'Detail',
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit,
                    color: Color(0xFFF59E0B),
                    size: 20,
                  ),
                  tooltip: 'Edit',
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
