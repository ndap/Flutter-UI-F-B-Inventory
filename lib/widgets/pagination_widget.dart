import 'package:flutter/material.dart';
import '../config/theme_config.dart';

class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int perPage;
  final bool hasMoreData;
  final bool isLoading;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final VoidCallback? onPageChanged;
  final String? customText;
  final bool showItemsCount;
  final bool showPageNumber;
  final bool showNavigationButtons;
  final EdgeInsets? padding;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final Color? backgroundColor;

  const PaginationWidget({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.perPage,
    required this.hasMoreData,
    this.isLoading = false,
    this.onPreviousPage,
    this.onNextPage,
    this.onPageChanged,
    this.customText,
    this.showItemsCount = true,
    this.showPageNumber = true,
    this.showNavigationButtons = true,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final totalPages = (totalItems / perPage).ceil();
    final startItem = ((currentPage - 1) * perPage) + 1;
    final endItem = currentPage * perPage > totalItems
        ? totalItems
        : currentPage * perPage;

    return Container(
      padding: padding ?? const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: borderRadius ?? BorderRadius.zero,
        border: borderColor != null
            ? Border(top: BorderSide(color: borderColor!, width: 1))
            : const Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side - Items count and custom text
          Expanded(
            child: _buildLeftSide(
              totalItems: totalItems,
              startItem: startItem,
              endItem: endItem,
              customText: customText,
            ),
          ),

          // Right side - Navigation
          if (showNavigationButtons) _buildRightSide(totalPages),
        ],
      ),
    );
  }

  Widget _buildLeftSide({
    required int totalItems,
    required int startItem,
    required int endItem,
    String? customText,
  }) {
    if (customText != null) {
      return Text(
        customText,
        style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
      );
    }

    if (!showItemsCount) {
      return const SizedBox.shrink();
    }

    if (totalItems == 0) {
      return const Text(
        'Tidak ada data',
        style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
      );
    }

    return Text(
      'Menampilkan $startItem-$endItem dari $totalItems item',
      style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
    );
  }

  Widget _buildRightSide(int totalPages) {
    return Row(
      children: [
        // Previous button
        IconButton(
          onPressed: currentPage > 1 && !isLoading ? onPreviousPage : null,
          icon: const Icon(Icons.chevron_left),
          color: currentPage > 1 && !isLoading
              ? AppTheme.primaryColor
              : Colors.grey,
          tooltip: 'Halaman sebelumnya',
        ),

        // Page info
        if (showPageNumber) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Halaman $currentPage dari $totalPages',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],

        // Next button
        IconButton(
          onPressed: hasMoreData && !isLoading ? onNextPage : null,
          icon: const Icon(Icons.chevron_right),
          color: hasMoreData && !isLoading
              ? AppTheme.primaryColor
              : Colors.grey,
          tooltip: 'Halaman selanjutnya',
        ),
      ],
    );
  }
}

// Compact version untuk mobile/tablet
class CompactPaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int perPage;
  final bool hasMoreData;
  final bool isLoading;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final String? customText;

  const CompactPaginationWidget({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.perPage,
    required this.hasMoreData,
    this.isLoading = false,
    this.onPreviousPage,
    this.onNextPage,
    this.customText,
  });

  @override
  Widget build(BuildContext context) {
    final totalPages = (totalItems / perPage).ceil();
    final startItem = ((currentPage - 1) * perPage) + 1;
    final endItem = currentPage * perPage > totalItems
        ? totalItems
        : currentPage * perPage;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Column(
        children: [
          // Items count
          if (customText != null)
            Text(
              customText!,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            )
          else if (totalItems > 0)
            Text(
              'Menampilkan $startItem-$endItem dari $totalItems item',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),

          const SizedBox(height: 8),

          // Navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: currentPage > 1 && !isLoading
                    ? onPreviousPage
                    : null,
                icon: const Icon(Icons.chevron_left, size: 20),
                color: currentPage > 1 && !isLoading
                    ? AppTheme.primaryColor
                    : Colors.grey,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$currentPage/$totalPages',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                onPressed: hasMoreData && !isLoading ? onNextPage : null,
                icon: const Icon(Icons.chevron_right, size: 20),
                color: hasMoreData && !isLoading
                    ? AppTheme.primaryColor
                    : Colors.grey,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Simple version untuk halaman yang hanya butuh info sederhana
class SimplePaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int perPage;
  final bool hasMoreData;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final String? customText;

  const SimplePaginationWidget({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.perPage,
    required this.hasMoreData,
    this.onPreviousPage,
    this.onNextPage,
    this.customText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            customText ?? 'Total: $totalItems items',
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),
          Row(
            children: [
              IconButton(
                onPressed: currentPage > 1 ? onPreviousPage : null,
                icon: const Icon(Icons.chevron_left),
                color: currentPage > 1 ? AppTheme.primaryColor : Colors.grey,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
              Text(
                'Page $currentPage',
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              IconButton(
                onPressed: hasMoreData ? onNextPage : null,
                icon: const Icon(Icons.chevron_right),
                color: hasMoreData ? AppTheme.primaryColor : Colors.grey,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
