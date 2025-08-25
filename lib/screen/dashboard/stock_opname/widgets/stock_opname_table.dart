import 'package:flutter/material.dart';
import 'stock_opname_card.dart';
import 'table_components.dart';
import 'empty_state.dart';

class StockOpnameTable extends StatelessWidget {
  final List<Map<String, dynamic>> stockOpnames;
  final bool isMobile;
  final bool isTablet;
  final void Function(int)? onDetailPressed;

  const StockOpnameTable({
    super.key,
    required this.stockOpnames,
    required this.isMobile,
    required this.isTablet,
    this.onDetailPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (stockOpnames.isEmpty) {
      return StockOpnameGenericEmptyState(
        message: 'No stock opname found',
        isMobile: isMobile,
      );
    }

    if (isMobile) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: stockOpnames.length,
        itemBuilder: (context, index) {
          final stockOpname = stockOpnames[index];
          return StockOpnameCard(
            stockOpname: stockOpname,
            onTap: () {
              if (onDetailPressed != null) {
                // Extract ID from docNum (assuming format like 'SO-2024-001')
                final docNum = stockOpname['docNum'] as String;
                final idMatch = RegExp(r'SO-\d{4}-(\d+)').firstMatch(docNum);
                final id = idMatch != null ? int.parse(idMatch.group(1)!) : 1;
                onDetailPressed!(id);
              }
            },
          );
        },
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
              ...stockOpnames.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> stockOpname = entry.value;
                return _buildTableRow(
                  stockOpname,
                  index,
                  stockOpnames.length,
                  onDetailPressed,
                );
              }),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildTableHeader() {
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
          StockOpnameTableHeader(text: 'DocNum', flex: 2),
          StockOpnameTableHeader(text: 'Date', flex: 2),
          StockOpnameTableHeader(text: 'Outlet', flex: 2),
          StockOpnameTableHeader(text: 'Qty', flex: 1),
          StockOpnameTableHeader(text: 'Status', flex: 2),
          StockOpnameTableHeader(text: 'Action', flex: 1),
        ],
      ),
    );
  }

  Widget _buildTableRow(
    Map<String, dynamic> stockOpname,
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
          StockOpnameTableCell(text: stockOpname['docNum'], flex: 2),
          StockOpnameTableCell(text: stockOpname['date'], flex: 2),
          StockOpnameTableCell(text: stockOpname['outlet'], flex: 2),
          StockOpnameTableCell(text: stockOpname['qty'].toString(), flex: 1),
          StockOpnameStatusCell(status: stockOpname['status'], flex: 2),
          StockOpnameActionCell(
            flex: 1,
            onDetailPressed: onDetailPressed,
            stockOpname: stockOpname,
          ),
        ],
      ),
    );
  }
}
