import 'package:flutter/material.dart';

class DirectPurchasePagination extends StatelessWidget {
  final bool isMobile;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final Function(int)? onPageChanged;

  const DirectPurchasePagination({
    super.key,
    required this.isMobile,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return _buildMobilePagination();
    }
    return _buildDesktopPagination();
  }

  Widget _buildMobilePagination() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing ${_getStartItem()} to ${_getEndItem()} of $totalItems',
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
          Row(
            children: [
              IconButton(
                onPressed: currentPage > 1
                    ? () => onPageChanged?.call(currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
                color: currentPage > 1
                    ? const Color(0xFFE91E63)
                    : const Color(0xFFD1D5DB),
              ),
              Text(
                'Page $currentPage of $totalPages',
                style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
              ),
              IconButton(
                onPressed: currentPage < totalPages
                    ? () => onPageChanged?.call(currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
                color: currentPage < totalPages
                    ? const Color(0xFFE91E63)
                    : const Color(0xFFD1D5DB),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopPagination() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing ${_getStartItem()} to ${_getEndItem()} of $totalItems results',
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          ),
          Row(
            children: [
              _buildPageButton(
                icon: Icons.chevron_left,
                onPressed: currentPage > 1
                    ? () => onPageChanged?.call(currentPage - 1)
                    : null,
                isEnabled: currentPage > 1,
              ),
              const SizedBox(width: 8),
              ..._buildPageNumbers(),
              const SizedBox(width: 8),
              _buildPageButton(
                icon: Icons.chevron_right,
                onPressed: currentPage < totalPages
                    ? () => onPageChanged?.call(currentPage + 1)
                    : null,
                isEnabled: currentPage < totalPages,
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPageNumbers() {
    final List<Widget> pageNumbers = [];
    final int startPage = _getStartPage();
    final int endPage = _getEndPage();

    for (int i = startPage; i <= endPage; i++) {
      if (i == currentPage) {
        pageNumbers.add(_buildCurrentPageButton(i));
      } else {
        pageNumbers.add(_buildPageNumberButton(i));
      }
      if (i < endPage) {
        pageNumbers.add(const SizedBox(width: 8));
      }
    }

    return pageNumbers;
  }

  Widget _buildCurrentPageButton(int page) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          page.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildPageNumberButton(int page) {
    return InkWell(
      onTap: () => onPageChanged?.call(page),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            page.toString(),
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required bool isEnabled,
  }) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(
          color: isEnabled ? const Color(0xFFE5E7EB) : const Color(0xFFF1F5F9),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        color: isEnabled ? const Color(0xFF6B7280) : const Color(0xFFD1D5DB),
        padding: EdgeInsets.zero,
      ),
    );
  }

  int _getStartItem() {
    return (currentPage - 1) * 20 + 1;
  }

  int _getEndItem() {
    return (currentPage * 20).clamp(0, totalItems);
  }

  int _getStartPage() {
    if (totalPages <= 5) return 1;
    if (currentPage <= 3) return 1;
    if (currentPage >= totalPages - 2) return totalPages - 4;
    return currentPage - 2;
  }

  int _getEndPage() {
    if (totalPages <= 5) return totalPages;
    if (currentPage <= 3) return 5;
    if (currentPage >= totalPages - 2) return totalPages;
    return currentPage + 2;
  }
}
