import '../models/stock_opname.dart';

class StockOpnameService {
  // Get all stock opname data
  static Future<List<StockOpname>> getStockOpnames() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy data
    final dummyData = [
      {
        'id': 1,
        'opname_number': 'SO-2024-001',
        'opname_date': '2024-01-15',
        'outlet_name': 'HAUS Senopati',
        'status': 'pending',
        'total_items': 25,
        'total_variance': 5,
        'total_variance_amount': '250000',
        'notes': 'Stock opname bulanan',
        'created_by': 'John Doe',
        'approved_by': null,
        'created_at': '2024-01-15T10:00:00Z',
        'updated_at': '2024-01-15T10:00:00Z',
        'items': [
          {
            'id': 1,
            'stock_opname_id': 1,
            'item_code': 'ITM001',
            'item_name': 'Kertas A4',
            'system_qty': 50,
            'actual_qty': 48,
            'variance_qty': -2,
            'unit_price': '150000',
            'variance_amount': '-300000',
            'unit': 'Rim',
            'notes': 'Ada 2 rim yang rusak',
          },
          {
            'id': 2,
            'stock_opname_id': 1,
            'item_code': 'ITM002',
            'item_name': 'Tinta Printer',
            'system_qty': 25,
            'actual_qty': 25,
            'variance_qty': 0,
            'unit_price': '200000',
            'variance_amount': '0',
            'unit': 'Botol',
            'notes': 'Stok sesuai sistem',
          },
          {
            'id': 3,
            'stock_opname_id': 1,
            'item_code': 'ITM003',
            'item_name': 'Banner Spanduk',
            'system_qty': 10,
            'actual_qty': 12,
            'variance_qty': 2,
            'unit_price': '1000000',
            'variance_amount': '2000000',
            'unit': 'Pcs',
            'notes': 'Ada 2 pcs tambahan',
          },
        ],
      },
      {
        'id': 2,
        'opname_number': 'SO-2024-002',
        'opname_date': '2024-01-16',
        'outlet_name': 'HAUS Kemang',
        'status': 'approved',
        'total_items': 30,
        'total_variance': 3,
        'total_variance_amount': '150000',
        'notes': 'Stock opname untuk audit',
        'created_by': 'Jane Smith',
        'approved_by': 'Manager A',
        'created_at': '2024-01-16T09:00:00Z',
        'updated_at': '2024-01-16T14:00:00Z',
        'items': [
          {
            'id': 4,
            'stock_opname_id': 2,
            'item_code': 'ITM004',
            'item_name': 'Obeng Set',
            'system_qty': 8,
            'actual_qty': 7,
            'variance_qty': -1,
            'unit_price': '750000',
            'variance_amount': '-750000',
            'unit': 'Set',
            'notes': '1 set hilang',
          },
          {
            'id': 5,
            'stock_opname_id': 2,
            'item_code': 'ITM005',
            'item_name': 'Stapler',
            'system_qty': 15,
            'actual_qty': 16,
            'variance_qty': 1,
            'unit_price': '50000',
            'variance_amount': '50000',
            'unit': 'Pcs',
            'notes': 'Ada 1 pcs tambahan',
          },
          {
            'id': 6,
            'stock_opname_id': 2,
            'item_code': 'ITM006',
            'item_name': 'Kalkulator',
            'system_qty': 12,
            'actual_qty': 12,
            'variance_qty': 0,
            'unit_price': '150000',
            'variance_amount': '0',
            'unit': 'Pcs',
            'notes': 'Stok sesuai sistem',
          },
        ],
      },
      {
        'id': 3,
        'opname_number': 'SO-2024-003',
        'opname_date': '2024-01-17',
        'outlet_name': 'HAUS Tangerang',
        'status': 'draft',
        'total_items': 20,
        'total_variance': 0,
        'total_variance_amount': '0',
        'notes': 'Stock opname rutin',
        'created_by': 'Bob Wilson',
        'approved_by': null,
        'created_at': '2024-01-17T11:00:00Z',
        'updated_at': '2024-01-17T11:00:00Z',
        'items': [
          {
            'id': 7,
            'stock_opname_id': 3,
            'item_code': 'ITM007',
            'item_name': 'Pulpen',
            'system_qty': 30,
            'actual_qty': 30,
            'variance_qty': 0,
            'unit_price': '25000',
            'variance_amount': '0',
            'unit': 'Box',
            'notes': 'Stok sesuai sistem',
          },
          {
            'id': 8,
            'stock_opname_id': 3,
            'item_code': 'ITM001',
            'item_name': 'Kertas A4',
            'system_qty': 40,
            'actual_qty': 40,
            'variance_qty': 0,
            'unit_price': '150000',
            'variance_amount': '0',
            'unit': 'Rim',
            'notes': 'Stok sesuai sistem',
          },
        ],
      },
      {
        'id': 4,
        'opname_number': 'SO-2024-004',
        'opname_date': '2024-01-18',
        'outlet_name': 'HAUS Senopati',
        'status': 'rejected',
        'total_items': 15,
        'total_variance': 2,
        'total_variance_amount': '100000',
        'notes': 'Stock opname ditolak karena data tidak valid',
        'created_by': 'Alice Johnson',
        'approved_by': null,
        'created_at': '2024-01-18T08:00:00Z',
        'updated_at': '2024-01-18T08:00:00Z',
        'items': [
          {
            'id': 9,
            'stock_opname_id': 4,
            'item_code': 'ITM008',
            'item_name': 'Pensil',
            'system_qty': 100,
            'actual_qty': 98,
            'variance_qty': -2,
            'unit_price': '5000',
            'variance_amount': '-10000',
            'unit': 'Pcs',
            'notes': '2 pcs hilang',
          },
          {
            'id': 10,
            'stock_opname_id': 4,
            'item_code': 'ITM009',
            'item_name': 'Penghapus',
            'system_qty': 50,
            'actual_qty': 52,
            'variance_qty': 2,
            'unit_price': '3000',
            'variance_amount': '6000',
            'unit': 'Pcs',
            'notes': 'Ada 2 pcs tambahan',
          },
        ],
      },
    ];

    return dummyData.map((item) => StockOpname.fromJson(item)).toList();
  }

  // Create new stock opname
  static Future<Map<String, dynamic>> createStockOpname(
    Map<String, dynamic> opnameData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Dummy validation
    if (opnameData['opname_date'] == null ||
        opnameData['opname_date'].toString().isEmpty) {
      return {'success': false, 'message': 'Opname date is required'};
    }

    if (opnameData['items'] == null || (opnameData['items'] as List).isEmpty) {
      return {'success': false, 'message': 'At least one item is required'};
    }

    // Dummy successful creation
    return {
      'success': true,
      'message': 'Stock opname created successfully',
      'data': {
        'id': DateTime.now().millisecondsSinceEpoch,
        'opname_number': 'SO-${DateTime.now().millisecondsSinceEpoch}',
        ...opnameData,
        'status': 'draft',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Update stock opname
  static Future<Map<String, dynamic>> updateStockOpname(
    int id,
    Map<String, dynamic> opnameData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return {
      'success': true,
      'message': 'Stock opname updated successfully',
      'data': {
        'id': id,
        ...opnameData,
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Delete stock opname
  static Future<Map<String, dynamic>> deleteStockOpname(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    return {'success': true, 'message': 'Stock opname deleted successfully'};
  }

  // Get items for stock opname
  static Future<List<Map<String, dynamic>>> getItemsForOpname() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate dummy items data
    final dummyItems = [
      {
        'id': 1,
        'item_code': 'ITM001',
        'item_name': 'Kertas A4',
        'system_qty': 50,
        'unit_price': '150000',
        'unit': 'Rim',
        'category': 'Office Supplies',
      },
      {
        'id': 2,
        'item_code': 'ITM002',
        'item_name': 'Tinta Printer',
        'system_qty': 25,
        'unit_price': '200000',
        'unit': 'Botol',
        'category': 'Office Supplies',
      },
      {
        'id': 3,
        'item_code': 'ITM003',
        'item_name': 'Banner Spanduk',
        'system_qty': 10,
        'unit_price': '1000000',
        'unit': 'Pcs',
        'category': 'Marketing',
      },
      {
        'id': 4,
        'item_code': 'ITM004',
        'item_name': 'Obeng Set',
        'system_qty': 8,
        'unit_price': '750000',
        'unit': 'Set',
        'category': 'Tools',
      },
      {
        'id': 5,
        'item_code': 'ITM005',
        'item_name': 'Stapler',
        'system_qty': 15,
        'unit_price': '50000',
        'unit': 'Pcs',
        'category': 'Office Supplies',
      },
      {
        'id': 6,
        'item_code': 'ITM006',
        'item_name': 'Kalkulator',
        'system_qty': 12,
        'unit_price': '150000',
        'unit': 'Pcs',
        'category': 'Electronics',
      },
      {
        'id': 7,
        'item_code': 'ITM007',
        'item_name': 'Pulpen',
        'system_qty': 30,
        'unit_price': '25000',
        'unit': 'Box',
        'category': 'Office Supplies',
      },
    ];

    return dummyItems;
  }

  // Get stock opname detail by ID
  static Future<StockOpname> getStockOpnameDetail(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Find the stock opname by ID from dummy data
    final allOpnames = await getStockOpnames();
    final opname = allOpnames.firstWhere(
      (opname) => opname.id == id,
      orElse: () => throw Exception('Stock opname not found'),
    );

    return opname;
  }

  // Update status
  static Future<Map<String, dynamic>> updateStatus({
    required int id,
    required String status,
    String? remarks,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return {
      'success': true,
      'message': 'Status updated successfully',
      'data': {
        'id': id,
        'status': status,
        'remarks': remarks,
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Revision
  static Future<Map<String, dynamic>> revision({
    required int id,
    required String remarks,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return {
      'success': true,
      'message': 'Moved to revision successfully',
      'data': {
        'id': id,
        'status': 'draft',
        'remarks': remarks,
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Force delete
  static Future<Map<String, dynamic>> forceDelete(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    return {'success': true, 'message': 'Stock opname deleted permanently'};
  }
}
