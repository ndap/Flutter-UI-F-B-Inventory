import 'package:flutter/material.dart';

class WasteUtils {
  // Build title widget
  static Widget buildTitle(bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
      child: Text(
        "Waste",
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }

  // Build header with search and actions
  static Widget buildHeader({
    required bool isMobile,
    required TextEditingController searchController,
    required VoidCallback onAddPressed,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            // Mobile: Stack vertically
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  hintText: 'Search',
                  hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                  prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildFilterButton()),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: _buildAddButton(isMobile, onAddPressed),
                ),
              ],
            ),
          ] else ...[
            // Desktop & Tablet: Single row
            Row(
              children: [
                // Search Field
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Filter Button
                _buildFilterButton(),
                const SizedBox(width: 16),

                // Add New Waste Button
                _buildAddButton(isMobile, onAddPressed),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Build filter button
  static Widget _buildFilterButton() {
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

  // Build add button
  static Widget _buildAddButton(bool isMobile, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 20),
      label: Text(isMobile ? 'Add New' : 'Add New Waste'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
    );
  }

  // Build tabs
  static Widget buildTabs(TabController tabController) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: TabBar(
        controller: tabController,
        labelColor: const Color(0xFFE91E63),
        unselectedLabelColor: const Color(0xFF6B7280),
        indicatorColor: const Color(0xFFE91E63),
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Pending'),
          Tab(text: 'Approved'),
        ],
      ),
    );
  }

  // Build request table
  static Widget buildRequestTable(
    List<Map<String, dynamic>> requests,
    bool isMobile,
    bool isTablet, {
    Function(int)? onDetailPressed,
  }) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No requests found',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: requests.length,
        itemBuilder: (context, index) =>
            _buildMobileRequestCard(requests[index], onDetailPressed),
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                child: Row(
                  children: [
                    _buildHeaderCell('No. Doc', flex: 2),
                    _buildHeaderCell('Date Picker', flex: 2),
                    _buildHeaderCell('Outlet/Store', flex: 2),
                    _buildHeaderCell('Qty', flex: 1),
                    _buildHeaderCell('Status', flex: 2),
                    _buildHeaderCell('Action', flex: 1),
                  ],
                ),
              ),
              // Table Rows
              ...requests.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> request = entry.value;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: index == requests.length - 1
                            ? Colors.transparent
                            : const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildDataCell(request['no'], flex: 2),
                      _buildDataCell(request['date'], flex: 2),
                      _buildDataCell(request['outlet'], flex: 2),
                      _buildDataCell(request['qty'], flex: 1),
                      _buildStatusCell(request['status'], flex: 2),
                      _buildActionCell(
                        flex: 1,
                        onDetailPressed: onDetailPressed,
                        request: request,
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }
  }

  // Build mobile request card
  static Widget _buildMobileRequestCard(
    Map<String, dynamic> request,
    Function(int)? onDetailPressed,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                request['no'],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF111827),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: request['status'] == 'Approved'
                      ? const Color(0xFFF0FDF4)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  request['status'],
                  style: TextStyle(
                    fontSize: 12,
                    color: request['status'] == 'Approved'
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFD97706),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Date: ${request['date']}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 4),
          Text(
            'Outlet: ${request['outlet']}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 4),
          Text(
            'Qty: ${request['qty']}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (onDetailPressed != null) {
                  // Extract ID from docNum (assuming format like 'WS-2024-001')
                  final docNum = request['no'] as String;
                  final idMatch = RegExp(r'WS-\d{4}-(\d+)').firstMatch(docNum);
                  final id = idMatch != null ? int.parse(idMatch.group(1)!) : 1;
                  onDetailPressed(id);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                elevation: 0,
              ),
              child: const Text('Detail', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  // Build header cell
  static Widget _buildHeaderCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  // Build data cell
  static Widget _buildDataCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
      ),
    );
  }

  // Build status cell
  static Widget _buildStatusCell(String status, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: 120,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: status == 'Approved'
                ? const Color(0xFFF0FDF4)
                : const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: status == 'Approved'
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFD97706),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  // Build action cell
  static Widget _buildActionCell({
    int flex = 1,
    Function(int)? onDetailPressed,
    Map<String, dynamic>? request,
  }) {
    return Expanded(
      flex: flex,
      child: ElevatedButton(
        onPressed: () {
          if (onDetailPressed != null && request != null) {
            // Extract ID from docNum (assuming format like 'WS-2024-001')
            final docNum = request['no'] as String;
            // Extract ID from docNum, assuming format like 'WS-2024-001' -> extract 001
            final idMatch = RegExp(r'WS-\d{4}-(\d+)').firstMatch(docNum);
            final id = idMatch != null ? int.parse(idMatch.group(1)!) : 1;
            onDetailPressed(id);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        child: const Text('Detail', style: TextStyle(fontSize: 12)),
      ),
    );
  }

  // Build pagination
  static Widget buildPagination(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: isMobile
          ? Column(
              children: [
                const Text(
                  '1 - 10 of 13 Pages',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildPaginationButton(Icons.chevron_left),
                    _buildPaginationButton(Icons.chevron_right),
                  ],
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '1 - 10 of 13 Pages',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPaginationButton(Icons.chevron_left),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE91E63),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '1',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '2',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '3',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildPaginationButton(Icons.chevron_right),
                  ],
                ),
              ],
            ),
    );
  }

  // Build pagination button
  static Widget _buildPaginationButton(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 16, color: const Color(0xFF6B7280)),
    );
  }
}
