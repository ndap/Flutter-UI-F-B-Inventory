import '../models/grpo.dart';

class PurchaseOrderService {
  static Future<List<PurchaseOrder>> fetchPendingPO() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy data
    final dummyData = [
      {
        'id': 1,
        'po_number': 'PO-2024-001',
        'supplier': 'PT Supplier ABC',
        'order_date': '2024-01-15',
        'delivery_date': '2024-01-25',
        'status': 'shipping',
        'total_amount': '5000000',
        'items': [
          {
            'id': 1,
            'item_name': 'Kertas A4',
            'quantity': 20,
            'unit': 'Rim',
            'unit_price': '150000',
            'total': '3000000',
          },
          {
            'id': 2,
            'item_name': 'Tinta Printer',
            'quantity': 10,
            'unit': 'Botol',
            'unit_price': '200000',
            'total': '2000000',
          },
        ],
      },
      {
        'id': 2,
        'po_number': 'PO-2024-002',
        'supplier': 'PT Supplier XYZ',
        'order_date': '2024-01-16',
        'delivery_date': '2024-01-26',
        'status': 'received',
        'total_amount': '3000000',
        'items': [
          {
            'id': 3,
            'item_name': 'Banner Spanduk',
            'quantity': 5,
            'unit': 'Pcs',
            'unit_price': '600000',
            'total': '3000000',
          },
        ],
      },
      {
        'id': 3,
        'po_number': 'PO-2024-003',
        'supplier': 'PT Supplier DEF',
        'order_date': '2024-01-17',
        'delivery_date': '2024-01-27',
        'status': 'shipping',
        'total_amount': '1500000',
        'items': [
          {
            'id': 4,
            'item_name': 'Obeng Set',
            'quantity': 2,
            'unit': 'Set',
            'unit_price': '750000',
            'total': '1500000',
          },
        ],
      },
    ];

    return dummyData.map((item) => PurchaseOrder.fromJson(item)).toList();
  }
}
