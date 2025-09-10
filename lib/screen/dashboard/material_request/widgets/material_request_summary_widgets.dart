import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';
import '../../../../models/material_request_summary.dart';
import '../../../../utils/table_utils.dart';
import '../../../../widgets/table_components.dart';

// Header Widget
class MaterialRequestSummaryHeader extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onAddPressed;
  final VoidCallback onFilterPressed;
  final VoidCallback onRefreshPressed;
  final VoidCallback onSummarizePressed;
  final bool isRefreshing;

  const MaterialRequestSummaryHeader({
    super.key,
    required this.searchController,
    required this.onAddPressed,
    required this.onFilterPressed,
    required this.onRefreshPressed,
    required this.onSummarizePressed,
    this.isRefreshing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: MaterialRequestSummarySearchBar(
              controller: searchController,
            ),
          ),
          const SizedBox(width: 16),
          MaterialRequestSummaryRefreshButton(
            onPressed: onRefreshPressed,
            isLoading: isRefreshing,
          ),
          const SizedBox(width: 16),
          MaterialRequestSummaryFilterButton(onPressed: onFilterPressed),
          const SizedBox(width: 16),
          MaterialRequestSummarySummarizeButton(onPressed: onSummarizePressed),
          const SizedBox(width: 16),
          MaterialRequestSummaryAddButton(onPressed: onAddPressed),
        ],
      ),
    );
  }
}

// Search Bar Widget
class MaterialRequestSummarySearchBar extends StatelessWidget {
  final TextEditingController controller;

  const MaterialRequestSummarySearchBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: 'Search by summary ID, creator, or status...',
          hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
          prefixIcon: Icon(Icons.search, color: Color(0xFF6B7280)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

// Tabs Widget
class MaterialRequestSummaryTabs extends StatelessWidget {
  final TabController tabController;
  final int pendingCount;
  final int approvedCount;
  final int rejectedCount;

  const MaterialRequestSummaryTabs({
    super.key,
    required this.tabController,
    required this.pendingCount,
    required this.approvedCount,
    required this.rejectedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: AppTheme.primaryColor,
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: AppTheme.primaryColor,
        indicatorWeight: 3,
        tabs: [
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.pending, size: 18),
                const SizedBox(width: 8),
                Text('Pending ($pendingCount)'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 18),
                const SizedBox(width: 8),
                Text('Approved ($approvedCount)'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cancel, size: 18),
                const SizedBox(width: 8),
                Text('Rejected ($rejectedCount)'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Table Widget
class MaterialRequestSummaryTable extends StatelessWidget {
  final List<MaterialRequestSummary> summaries;
  final Function(String)? onDetailPressed;

  const MaterialRequestSummaryTable({
    super.key,
    required this.summaries,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (summaries.isEmpty) {
      return const BaseEmptyState(
        title: 'Tidak ada data',
        subtitle: 'Belum ada material request summary yang dibuat',
        icon: Icons.summarize,
      );
    }

    return BaseTableContainer(
      children: [
        // Table Header
        BaseTableHeaderRow(
          children: [
            BaseTableHeader(text: 'Summary ID', flex: 2),
            BaseTableHeader(text: 'Created Date', flex: 2),
            BaseTableHeader(text: 'Created By', flex: 2),
            BaseTableHeader(text: 'Total Requests', flex: 1),
            BaseTableHeader(text: 'Status', flex: 2),
            BaseTableHeader(text: 'Approved By', flex: 2),
            BaseTableHeader(text: 'Approved Date', flex: 2),
            BaseTableHeader(text: 'Actions', flex: 2),
          ],
        ),
        // Table Rows
        ...summaries.asMap().entries.map((entry) {
          int index = entry.key;
          MaterialRequestSummary summary = entry.value;
          return BaseTableRow(
            isLast: index == summaries.length - 1,
            children: [
              // Summary ID
              BaseTableCell(
                text: summary.materialRequestSumId,
                flex: 2,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              // Created Date
              BaseTableCell(
                text: TableUtils.formatDate(
                  summary.createdAt?.toIso8601String(),
                ),
                flex: 2,
              ),
              // Created By
              BaseTableCell(
                text: summary.createdBy?.fullName ?? 'Unknown',
                flex: 2,
              ),
              // Total Requests
              Expanded(
                flex: 1,
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${summary.totalMaterialRequests}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0369A1),
                      ),
                    ),
                  ),
                ),
              ),
              // Status
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _buildStatusChip(summary.status),
                ),
              ),
              // Approved By
              BaseTableCell(
                text: summary.approvedProcBy?.fullName ?? '-',
                flex: 2,
              ),
              // Approved Date
              BaseTableCell(
                text: TableUtils.formatDate(
                  summary.approvedProcAt?.toIso8601String(),
                ),
                flex: 2,
              ),
              // Actions
              Expanded(
                flex: 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (onDetailPressed != null) {
                          onDetailPressed!(summary.materialRequestSumId);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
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
                      child: const Text('View', style: TextStyle(fontSize: 12)),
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

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        icon = Icons.pending;
        break;
      case 'approved proc':
        backgroundColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        icon = Icons.check_circle;
        break;
      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        icon = Icons.cancel;
        break;
      default:
        backgroundColor = const Color(0xFFF3F4F6);
        textColor = const Color(0xFF6B7280);
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

// Action Button Widgets
class MaterialRequestSummaryFilterButton extends StatelessWidget {
  final VoidCallback onPressed;

  const MaterialRequestSummaryFilterButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune, color: Color(0xFF6B7280), size: 20),
            SizedBox(width: 8),
            Text(
              'Filter',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MaterialRequestSummaryRefreshButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const MaterialRequestSummaryRefreshButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF6B7280),
                ),
              )
            else
              const Icon(Icons.refresh, color: Color(0xFF6B7280), size: 20),
            const SizedBox(width: 8),
            Text(
              isLoading ? 'Refreshing...' : 'Refresh',
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MaterialRequestSummarySummarizeButton extends StatelessWidget {
  final VoidCallback onPressed;

  const MaterialRequestSummarySummarizeButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.analytics, color: Color(0xFF6B7280), size: 20),
            SizedBox(width: 8),
            Text(
              'Statistics',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MaterialRequestSummaryAddButton extends StatelessWidget {
  final VoidCallback onPressed;

  const MaterialRequestSummaryAddButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 20),
      label: const Text('Create Summary'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );
  }
}

// Empty State Widget
class MaterialRequestSummaryEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback onActionPressed;
  final bool isMobile;

  const MaterialRequestSummaryEmptyState({
    super.key,
    required this.message,
    required this.onActionPressed,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.summarize_outlined,
            size: 64,
            color: Color(0xFF9CA3AF),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create a new material request summary to get started',
            style: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onActionPressed,
            icon: const Icon(Icons.add),
            label: const Text('Create Summary'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
