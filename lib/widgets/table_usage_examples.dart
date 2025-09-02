import 'package:flutter/material.dart';
import 'table_components.dart';
import '../screen/dashboard/GRPO/widgets/grpo_table.dart';
import '../screen/dashboard/material_request/widgets/material_request_table.dart';
import '../screen/dashboard/stock_opname/widgets/stock_opname_table.dart';
import '../screen/dashboard/transfer_stock/transfer_in/widgets/transfer_in_table.dart';
import '../screen/dashboard/transfer_stock/transfer_out/widgets/transfer_out_table.dart';
import '../screen/dashboard/waste/widgets/waste_table.dart';

/// Contoh penggunaan untuk semua table yang telah dibuat
/// File ini menunjukkan bagaimana menggunakan table-table baru dengan konsisten

class TableUsageExamples extends StatelessWidget {
  const TableUsageExamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Table Usage Examples')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contoh Penggunaan Table UI yang Konsisten',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // GRPO Table Example
            _buildSectionTitle('GRPO Table'),
            const SizedBox(height: 8),
            const Text(
              'Table untuk menampilkan data GRPO (Good Receipt Purchase Order)',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const GRPOTable(
                grpoItems: [],
                isMobile: false,
                isTablet: false,
              ),
            ),
            const SizedBox(height: 32),

            // Material Request Table Example
            _buildSectionTitle('Material Request Table'),
            const SizedBox(height: 8),
            const Text('Table untuk menampilkan data Material Request'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const MaterialRequestTable(
                materialRequests: [],
                isMobile: false,
                isTablet: false,
              ),
            ),
            const SizedBox(height: 32),

            // Stock Opname Table Example
            _buildSectionTitle('Stock Opname Table'),
            const SizedBox(height: 8),
            const Text('Table untuk menampilkan data Stock Opname'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const StockOpnameTable(
                stockOpnames: [],
                isMobile: false,
                isTablet: false,
              ),
            ),
            const SizedBox(height: 32),

            // Transfer Stock In Table Example
            _buildSectionTitle('Transfer Stock In Table'),
            const SizedBox(height: 8),
            const Text('Table untuk menampilkan data Transfer Stock Masuk'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const TransferInTable(
                transfers: [],
                isMobile: false,
                isTablet: false,
              ),
            ),
            const SizedBox(height: 32),

            // Transfer Stock Out Table Example
            _buildSectionTitle('Transfer Stock Out Table'),
            const SizedBox(height: 8),
            const Text('Table untuk menampilkan data Transfer Stock Keluar'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const TransferOutTable(
                transfers: [],
                isMobile: false,
                isTablet: false,
              ),
            ),
            const SizedBox(height: 32),

            // Waste Table Example
            _buildSectionTitle('Waste Table'),
            const SizedBox(height: 8),
            const Text('Table untuk menampilkan data Waste'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const WasteTable(
                wastes: [],
                isMobile: false,
                isTablet: false,
              ),
            ),
            const SizedBox(height: 32),

            // Base Components Example
            _buildSectionTitle('Base Components'),
            const SizedBox(height: 8),
            const Text(
              'Komponen dasar yang dapat digunakan untuk membuat table custom',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  // Status Badge Examples
                  const Text(
                    'Status Badge Examples:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: const [
                      BaseStatusBadge(status: 'draft', isCompact: true),
                      BaseStatusBadge(status: 'pending', isCompact: true),
                      BaseStatusBadge(status: 'approved', isCompact: true),
                      BaseStatusBadge(status: 'rejected', isCompact: true),
                      BaseStatusBadge(status: 'completed', isCompact: true),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action Button Examples
                  const Text(
                    'Action Button Examples:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      BaseActionCell(onPressed: () {}, buttonText: 'Detail'),
                      BaseActionCell(
                        onPressed: () {},
                        buttonText: 'Edit',
                        buttonColor: Colors.blue,
                      ),
                      BaseActionCell(
                        onPressed: () {},
                        buttonText: 'Delete',
                        buttonColor: Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    );
  }
}
