import '../models/waste.dart';

class WasteService {
  // Get all waste data
  static Future<List<Waste>> getWastes() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy data
    final dummyData = [
      {
        'id': 1,
        'waste_number': 'WS-2024-001',
        'waste_date': '2024-01-15',
        'outlet_name': 'Outlet Jakarta',
        'status': 'pending',
        'total_items': 3,
        'total_amount': '500000',
        'waste_type': 'damaged',
        'notes': 'Barang rusak karena handling',
        'created_by': 'John Doe',
        'approved_by': null,
        'created_at': '2024-01-15T10:00:00Z',
        'updated_at': '2024-01-15T10:00:00Z',
        'items': [
          {
            'id': 1,
            'waste_id': 1,
            'item_code': 'ITM001',
            'item_name': 'Kertas A4',
            'quantity': 2,
            'unit': 'Rim',
            'unit_price': '150000',
            'total': '300000',
            'reason': 'Basah karena kebocoran',
            'disposal_method': 'recycle',
          },
          {
            'id': 2,
            'waste_id': 1,
            'item_code': 'ITM002',
            'item_name': 'Tinta Printer',
            'quantity': 1,
            'unit': 'Botol',
            'unit_price': '200000',
            'total': '200000',
            'reason': 'Tinta mengering',
            'disposal_method': 'hazardous_waste',
          },
        ],
      },
      {
        'id': 2,
        'waste_number': 'WS-2024-002',
        'waste_date': '2024-01-16',
        'outlet_name': 'Outlet Bandung',
        'status': 'approved',
        'total_items': 2,
        'total_amount': '300000',
        'waste_type': 'expired',
        'notes': 'Barang expired',
        'created_by': 'Jane Smith',
        'approved_by': 'Manager A',
        'created_at': '2024-01-16T09:00:00Z',
        'updated_at': '2024-01-16T14:00:00Z',
        'items': [
          {
            'id': 3,
            'waste_id': 2,
            'item_code': 'ITM003',
            'item_name': 'Banner Spanduk',
            'quantity': 1,
            'unit': 'Pcs',
            'unit_price': '300000',
            'total': '300000',
            'reason': 'Sudah expired',
            'disposal_method': 'landfill',
          },
        ],
      },
      {
        'id': 3,
        'waste_number': 'WS-2024-003',
        'waste_date': '2024-01-17',
        'outlet_name': 'Outlet Surabaya',
        'status': 'draft',
        'total_items': 1,
        'total_amount': '75000',
        'waste_type': 'damaged',
        'notes': 'Barang rusak saat transport',
        'created_by': 'Bob Wilson',
        'approved_by': null,
        'created_at': '2024-01-17T11:00:00Z',
        'updated_at': '2024-01-17T11:00:00Z',
        'items': [
          {
            'id': 4,
            'waste_id': 3,
            'item_code': 'ITM004',
            'item_name': 'Obeng Set',
            'quantity': 1,
            'unit': 'Set',
            'unit_price': '75000',
            'total': '75000',
            'reason': 'Obeng patah',
            'disposal_method': 'recycle',
          },
        ],
      },
      {
        'id': 4,
        'waste_number': 'WS-2024-004',
        'waste_date': '2024-01-18',
        'outlet_name': 'Outlet Medan',
        'status': 'rejected',
        'total_items': 2,
        'total_amount': '450000',
        'waste_type': 'damaged',
        'notes': 'Waste ditolak karena alasan tidak valid',
        'created_by': 'Alice Johnson',
        'approved_by': null,
        'created_at': '2024-01-18T08:00:00Z',
        'updated_at': '2024-01-18T08:00:00Z',
        'items': [
          {
            'id': 5,
            'waste_id': 4,
            'item_code': 'ITM005',
            'item_name': 'Stapler',
            'quantity': 3,
            'unit': 'Pcs',
            'unit_price': '50000',
            'total': '150000',
            'reason': 'Stapler rusak',
            'disposal_method': 'recycle',
          },
          {
            'id': 6,
            'waste_id': 4,
            'item_code': 'ITM006',
            'item_name': 'Kalkulator',
            'quantity': 2,
            'unit': 'Pcs',
            'unit_price': '150000',
            'total': '300000',
            'reason': 'Kalkulator tidak berfungsi',
            'disposal_method': 'hazardous_waste',
          },
        ],
      },
    ];

    return dummyData.map((item) => Waste.fromJson(item)).toList();
  }

  // Get waste detail by ID
  static Future<Waste> getWasteDetail(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Find waste by ID from dummy data
    final dummyData = [
      {
        'id': 1,
        'waste_number': 'WS-2024-001',
        'waste_date': '2024-01-15',
        'outlet_name': 'Outlet Jakarta',
        'status': 'pending',
        'total_items': 3,
        'total_amount': '500000',
        'waste_type': 'damaged',
        'notes': 'Barang rusak karena handling',
        'created_by': 'John Doe',
        'approved_by': null,
        'created_at': '2024-01-15T10:00:00Z',
        'updated_at': '2024-01-15T10:00:00Z',
        'items': [
          {
            'id': 1,
            'waste_id': 1,
            'item_code': 'ITM001',
            'item_name': 'Kertas A4',
            'quantity': 2,
            'unit': 'Rim',
            'unit_price': '150000',
            'total': '300000',
            'reason': 'Basah karena kebocoran',
            'disposal_method': 'recycle',
          },
          {
            'id': 2,
            'waste_id': 1,
            'item_code': 'ITM002',
            'item_name': 'Tinta Printer',
            'quantity': 1,
            'unit': 'Botol',
            'unit_price': '200000',
            'total': '200000',
            'reason': 'Tinta mengering',
            'disposal_method': 'hazardous_waste',
          },
        ],
      },
      {
        'id': 2,
        'waste_number': 'WS-2024-002',
        'waste_date': '2024-01-16',
        'outlet_name': 'Outlet Bandung',
        'status': 'approved',
        'total_items': 2,
        'total_amount': '300000',
        'waste_type': 'expired',
        'notes': 'Barang expired',
        'created_by': 'Jane Smith',
        'approved_by': 'Manager A',
        'created_at': '2024-01-16T09:00:00Z',
        'updated_at': '2024-01-16T14:00:00Z',
        'items': [
          {
            'id': 3,
            'waste_id': 2,
            'item_code': 'ITM003',
            'item_name': 'Banner Spanduk',
            'quantity': 1,
            'unit': 'Pcs',
            'unit_price': '300000',
            'total': '300000',
            'reason': 'Sudah expired',
            'disposal_method': 'landfill',
          },
        ],
      },
      {
        'id': 3,
        'waste_number': 'WS-2024-003',
        'waste_date': '2024-01-17',
        'outlet_name': 'Outlet Surabaya',
        'status': 'draft',
        'total_items': 1,
        'total_amount': '75000',
        'waste_type': 'damaged',
        'notes': 'Barang rusak saat transport',
        'created_by': 'Bob Wilson',
        'approved_by': null,
        'created_at': '2024-01-17T11:00:00Z',
        'updated_at': '2024-01-17T11:00:00Z',
        'items': [
          {
            'id': 4,
            'waste_id': 3,
            'item_code': 'ITM004',
            'item_name': 'Obeng Set',
            'quantity': 1,
            'unit': 'Set',
            'unit_price': '75000',
            'total': '75000',
            'reason': 'Obeng patah',
            'disposal_method': 'recycle',
          },
        ],
      },
      {
        'id': 4,
        'waste_number': 'WS-2024-004',
        'waste_date': '2024-01-18',
        'outlet_name': 'Outlet Medan',
        'status': 'rejected',
        'total_items': 2,
        'total_amount': '450000',
        'waste_type': 'damaged',
        'notes': 'Waste ditolak karena alasan tidak valid',
        'created_by': 'Alice Johnson',
        'approved_by': null,
        'created_at': '2024-01-18T08:00:00Z',
        'updated_at': '2024-01-18T08:00:00Z',
        'items': [
          {
            'id': 5,
            'waste_id': 4,
            'item_code': 'ITM005',
            'item_name': 'Stapler',
            'quantity': 3,
            'unit': 'Pcs',
            'unit_price': '50000',
            'total': '150000',
            'reason': 'Stapler rusak',
            'disposal_method': 'recycle',
          },
          {
            'id': 6,
            'waste_id': 4,
            'item_code': 'ITM006',
            'item_name': 'Kalkulator',
            'quantity': 2,
            'unit': 'Pcs',
            'unit_price': '150000',
            'total': '300000',
            'reason': 'Kalkulator tidak berfungsi',
            'disposal_method': 'hazardous_waste',
          },
        ],
      },
    ];

    final wasteData = dummyData.firstWhere(
      (waste) => waste['id'] == id,
      orElse: () => throw Exception('Waste not found'),
    );

    return Waste.fromJson(wasteData);
  }

  // Update waste status
  static Future<Map<String, dynamic>> updateStatus({
    required int id,
    required String status,
    String? remarks,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Simulate successful update
    return {
      'success': true,
      'message': 'Status updated successfully',
      'data': {
        'id': id,
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
        'remarks': remarks,
      },
    };
  }

  // Revision waste
  static Future<Map<String, dynamic>> revision({
    required int id,
    required String remarks,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Simulate successful revision
    return {
      'success': true,
      'message': 'Waste moved to revision successfully',
      'data': {
        'id': id,
        'status': 'draft',
        'remarks': remarks,
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Force delete waste
  static Future<Map<String, dynamic>> forceDelete(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Simulate successful deletion
    return {'success': true, 'message': 'Waste deleted permanently'};
  }

  // Create new waste
  static Future<Map<String, dynamic>> createWaste(
    Map<String, dynamic> wasteData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Dummy validation
    if (wasteData['waste_date'] == null ||
        wasteData['waste_date'].toString().isEmpty) {
      return {'success': false, 'message': 'Waste date is required'};
    }

    if (wasteData['items'] == null || (wasteData['items'] as List).isEmpty) {
      return {'success': false, 'message': 'At least one item is required'};
    }

    // Dummy successful creation
    return {
      'success': true,
      'message': 'Waste created successfully',
      'data': {
        'id': DateTime.now().millisecondsSinceEpoch,
        'waste_number': 'WS-${DateTime.now().millisecondsSinceEpoch}',
        ...wasteData,
        'status': 'draft',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Update waste
  static Future<Map<String, dynamic>> updateWaste(
    int id,
    Map<String, dynamic> wasteData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return {
      'success': true,
      'message': 'Waste updated successfully',
      'data': {
        'id': id,
        ...wasteData,
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Delete waste
  static Future<Map<String, dynamic>> deleteWaste(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    return {'success': true, 'message': 'Waste deleted successfully'};
  }

  // Get items for waste
  static Future<List<Map<String, dynamic>>> getItemsForWaste() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate dummy items data
    final dummyItems = [
      {
        'id': 1,
        'item_code': 'ITM001',
        'item_name': 'Kertas A4',
        'current_stock': 50,
        'unit_price': '150000',
        'unit': 'Rim',
        'category': 'Office Supplies',
      },
      {
        'id': 2,
        'item_code': 'ITM002',
        'item_name': 'Tinta Printer',
        'current_stock': 25,
        'unit_price': '200000',
        'unit': 'Botol',
        'category': 'Office Supplies',
      },
      {
        'id': 3,
        'item_code': 'ITM003',
        'item_name': 'Banner Spanduk',
        'current_stock': 10,
        'unit_price': '1000000',
        'unit': 'Pcs',
        'category': 'Marketing',
      },
      {
        'id': 4,
        'item_code': 'ITM004',
        'item_name': 'Obeng Set',
        'current_stock': 8,
        'unit_price': '750000',
        'unit': 'Set',
        'category': 'Tools',
      },
      {
        'id': 5,
        'item_code': 'ITM005',
        'item_name': 'Stapler',
        'current_stock': 15,
        'unit_price': '50000',
        'unit': 'Pcs',
        'category': 'Office Supplies',
      },
      {
        'id': 6,
        'item_code': 'ITM006',
        'item_name': 'Kalkulator',
        'current_stock': 12,
        'unit_price': '150000',
        'unit': 'Pcs',
        'category': 'Electronics',
      },
      {
        'id': 7,
        'item_code': 'ITM007',
        'item_name': 'Pulpen',
        'current_stock': 30,
        'unit_price': '25000',
        'unit': 'Box',
        'category': 'Office Supplies',
      },
    ];

    return dummyItems;
  }
}
