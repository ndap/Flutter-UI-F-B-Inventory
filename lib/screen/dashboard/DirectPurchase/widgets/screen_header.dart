import 'package:flutter/material.dart';
import '../../../../utils/responsive.dart';
import 'search_bar.dart';

class DirectPurchaseHeader extends StatelessWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final VoidCallback? onSearchClear;
  final VoidCallback? onAddNew;
  final bool isMobile;
  final bool isTablet;

  const DirectPurchaseHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    this.onSearchClear,
    this.onAddNew,
    this.isMobile = false,
    this.isTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            // Mobile: Stack vertically
            DirectPurchaseSearchBar(
              controller: searchController,
              onChanged: onSearchChanged,
              onClear: onSearchClear,
              isMobile: true,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildFilterButton()),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: _buildAddButton()),
              ],
            ),
          ] else ...[
            // Desktop & Tablet: Single row
            Row(
              children: [
                // Search Field
                Expanded(
                  child: DirectPurchaseSearchBar(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    onClear: onSearchClear,
                    hintText: 'Search by ID, supplier, items, status...',
                  ),
                ),
                const SizedBox(width: 16),

                // Add New Direct Purchase Button
                _buildAddButton(),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterButton() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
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
    );
  }

  Widget _buildAddButton() {
    return ElevatedButton.icon(
      onPressed: onAddNew,
      icon: const Icon(Icons.add, size: 20),
      label: Text(isMobile ? 'Add New' : 'Add New Direct Purchase'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );
  }
}

class MobileHeader extends StatelessWidget {
  final TextEditingController searchController;
  final Function(String) onSearchChanged;
  final VoidCallback? onSearchClear;
  final VoidCallback? onAddNew;
  final VoidCallback? onSearchTap;

  const MobileHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    this.onSearchClear,
    this.onAddNew,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Title row dengan search button
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Direct Purchase",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: onSearchTap,
                  icon: const Icon(Icons.search_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Tabs
          Container(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: TabBar(
                isScrollable: true,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                indicatorPadding: EdgeInsets.zero,
                labelPadding: EdgeInsets.symmetric(horizontal: 12),
                labelStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tabs: [
                  Tab(text: 'Draft'),
                  Tab(text: 'Pending'),
                  Tab(text: 'Approved'),
                  Tab(text: 'Rejected'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
