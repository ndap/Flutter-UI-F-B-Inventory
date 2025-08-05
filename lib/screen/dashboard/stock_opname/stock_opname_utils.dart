import 'package:flutter/material.dart';

class StockOpnameUtils {
  // Build title widget
  static Widget buildTitle(bool isMobile) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 24),
      child: Text(
        "Stock Opname",
        style: TextStyle(
          fontSize: isMobile ? 24 : 28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111827),
        ),
      ),
    );
  }

  // Build header with search and actions
  static Widget buildHeader(
    bool isMobile,
    TextEditingController searchController,
    VoidCallback onAddPressed,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            // Mobile: Stack vertically
            _buildSearchField(searchController),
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
                Expanded(child: _buildSearchField(searchController)),
                const SizedBox(width: 16),
                _buildFilterButton(),
                const SizedBox(width: 16),
                _buildAddButton(isMobile, onAddPressed),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Build search field
  static Widget _buildSearchField(TextEditingController controller) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: 'Search',
          hintStyle: TextStyle(color: Color(0xFF9CA3AF)),
          prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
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
      label: Text(isMobile ? 'Add New' : 'Add New Stock Opname'),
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
  static Widget buildTabs(TabController tabController, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 24),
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
          Tab(text: 'Ongoing'),
          Tab(text: 'Completed'),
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
              _buildTableHeader(),
              // Table Rows
              ...requests.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> request = entry.value;
                return _buildTableRow(
                  request,
                  index,
                  requests.length,
                  onDetailPressed,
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
                request['docNum'],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF111827),
                ),
              ),
              _buildStatusBadge(request['status']),
            ],
          ),
          const SizedBox(height: 8),
          _buildInfoRow('Date', request['date']),
          _buildInfoRow('Outlet', request['outlet']),
          _buildInfoRow('Qty', request['qty'].toString()),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (onDetailPressed != null) {
                  // Extract ID from docNum (assuming format like 'SO-2024-001')
                  final docNum = request['docNum'] as String;
                  final idMatch = RegExp(r'SO-\d{4}-(\d+)').firstMatch(docNum);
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
              child: const Text('View', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }

  // Build info row for mobile cards
  static Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              '$label:',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF111827),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Build table header
  static Widget _buildTableHeader() {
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
          _buildHeaderCell('DocNum', flex: 2),
          _buildHeaderCell('Date', flex: 2),
          _buildHeaderCell('Outlet', flex: 2),
          _buildHeaderCell('Qty', flex: 1),
          _buildHeaderCell('Status', flex: 2),
          _buildHeaderCell('Action', flex: 1),
        ],
      ),
    );
  }

  // Build table row
  static Widget _buildTableRow(
    Map<String, dynamic> request,
    int index,
    int totalLength,
    Function(int)? onDetailPressed,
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
          _buildDataCell(request['docNum'], flex: 2),
          _buildDataCell(request['date'], flex: 2),
          _buildDataCell(request['outlet'], flex: 2),
          _buildDataCell(request['qty'].toString(), flex: 1),
          _buildStatusCell(request['status'], flex: 2),
          _buildActionCell(
            flex: 1,
            onDetailPressed: onDetailPressed,
            request: request,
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
        child: _buildStatusBadge(status),
      ),
    );
  }

  // Build status badge
  static Widget _buildStatusBadge(String status) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: status == 'Completed'
            ? const Color(0xFFF0FDF4)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          color: status == 'Completed'
              ? const Color(0xFF16A34A)
              : const Color(0xFFD97706),
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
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
            // Extract ID from docNum (assuming format like 'SO-2024-001')
            final docNum = request['docNum'] as String;
            // Extract ID from docNum, assuming format like 'SO-2024-001' -> extract 001
            final idMatch = RegExp(r'SO-\d{4}-(\d+)').firstMatch(docNum);
            final id = idMatch != null ? int.parse(idMatch.group(1)!) : 1;
            onDetailPressed(id);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
          minimumSize: const Size(60, 32),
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
                    _buildPageNumber('1', isActive: true),
                    const SizedBox(width: 8),
                    _buildPageNumber('2'),
                    const SizedBox(width: 8),
                    _buildPageNumber('3'),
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

  // Build page number
  static Widget _buildPageNumber(String number, {bool isActive = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFE91E63) : null,
        border: isActive ? null : Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        number,
        style: TextStyle(
          color: isActive ? Colors.white : const Color(0xFF6B7280),
        ),
      ),
    );
  }
}
