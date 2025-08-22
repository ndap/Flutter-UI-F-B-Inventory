import 'package:flutter/material.dart';

class DesktopOutletLocationTable extends StatelessWidget {
  final List<Map<String, dynamic>> outletLocations;
  final Function(Map<String, dynamic>) onEdit;
  final Function(Map<String, dynamic>) onViewDetails;
  final VoidCallback onAddNew;

  const DesktopOutletLocationTable({
    super.key,
    required this.outletLocations,
    required this.onEdit,
    required this.onViewDetails,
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
                    'Outlet Name',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Address',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Manager',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Opening Hours',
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
              itemCount: outletLocations.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final outletLocation = outletLocations[index];
                return DesktopOutletLocationRow(
                  outletLocation: outletLocation,
                  onEdit: () => onEdit(outletLocation),
                  onViewDetails: () => onViewDetails(outletLocation),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DesktopOutletLocationRow extends StatelessWidget {
  final Map<String, dynamic> outletLocation;
  final VoidCallback onEdit;
  final VoidCallback onViewDetails;

  const DesktopOutletLocationRow({
    super.key,
    required this.outletLocation,
    required this.onEdit,
    required this.onViewDetails,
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
          // Outlet Name
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  outletLocation['name'] ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF111827),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  outletLocation['phone'] ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Address
          Expanded(
            flex: 3,
            child: Text(
              outletLocation['address'] ?? 'N/A',
              style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Manager
          Expanded(
            flex: 2,
            child: Text(
              outletLocation['manager'] ?? 'N/A',
              style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Opening Hours
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      outletLocation['opening_hours'] ?? 'N/A',
                      style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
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
                  onPressed: onViewDetails,
                  icon: const Icon(
                    Icons.info_outline,
                    color: Color(0xFF3B82F6),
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
