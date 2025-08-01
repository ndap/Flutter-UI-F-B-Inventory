import '../models/transfer.dart';

class TransferService {
  // Get all transfer in data
  static Future<List<Transfer>> getTransferInData() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy data
    final dummyData = [
      {
        'id': 1,
        'transfer_number': 'TI-2024-001',
        'transfer_date': '2024-01-15',
        'from_outlet': 'Outlet Jakarta',
        'to_outlet': 'Outlet Bandung',
        'status': 'pending',
        'total_items': 5,
        'total_amount': '2500000',
        'notes': 'Transfer stok untuk persiapan event',
        'created_by': 'John Doe',
        'approved_by': null,
        'created_at': '2024-01-15T10:00:00Z',
        'updated_at': '2024-01-15T10:00:00Z',
        'items': [
          {
            'id': 1,
            'transfer_id': 1,
            'item_code': 'ITM001',
            'item_name': 'Kertas A4',
            'quantity': 10,
            'unit': 'Rim',
            'unit_price': '150000',
            'total': '1500000',
          },
          {
            'id': 2,
            'transfer_id': 1,
            'item_code': 'ITM002',
            'item_name': 'Tinta Printer',
            'quantity': 5,
            'unit': 'Botol',
            'unit_price': '200000',
            'total': '1000000',
          },
        ],
      },
      {
        'id': 2,
        'transfer_number': 'TI-2024-002',
        'transfer_date': '2024-01-16',
        'from_outlet': 'Outlet Surabaya',
        'to_outlet': 'Outlet Malang',
        'status': 'approved',
        'total_items': 3,
        'total_amount': '1500000',
        'notes': 'Transfer untuk maintenance rutin',
        'created_by': 'Jane Smith',
        'approved_by': 'Manager A',
        'created_at': '2024-01-16T09:00:00Z',
        'updated_at': '2024-01-16T14:00:00Z',
        'items': [
          {
            'id': 3,
            'transfer_id': 2,
            'item_code': 'ITM003',
            'item_name': 'Banner Spanduk',
            'quantity': 2,
            'unit': 'Pcs',
            'unit_price': '750000',
            'total': '1500000',
          },
        ],
      },
      {
        'id': 3,
        'transfer_number': 'TI-2024-003',
        'transfer_date': '2024-01-17',
        'from_outlet': 'Outlet Medan',
        'to_outlet': 'Outlet Palembang',
        'status': 'draft',
        'total_items': 4,
        'total_amount': '2000000',
        'notes': 'Transfer untuk persiapan opening',
        'created_by': 'Bob Wilson',
        'approved_by': null,
        'created_at': '2024-01-17T11:00:00Z',
        'updated_at': '2024-01-17T11:00:00Z',
        'items': [
          {
            'id': 4,
            'transfer_id': 3,
            'item_code': 'ITM004',
            'item_name': 'Obeng Set',
            'quantity': 2,
            'unit': 'Set',
            'unit_price': '750000',
            'total': '1500000',
          },
          {
            'id': 5,
            'transfer_id': 3,
            'item_code': 'ITM005',
            'item_name': 'Stapler',
            'quantity': 5,
            'unit': 'Pcs',
            'unit_price': '50000',
            'total': '250000',
          },
          {
            'id': 6,
            'transfer_id': 3,
            'item_code': 'ITM006',
            'item_name': 'Kalkulator',
            'quantity': 2,
            'unit': 'Pcs',
            'unit_price': '150000',
            'total': '300000',
          },
        ],
      },
    ];

    return dummyData.map((item) => Transfer.fromJson(item)).toList();
  }

  // Get all transfer out data
  static Future<List<Transfer>> getTransferOutData() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy data
    final dummyData = [
      {
        'id': 1,
        'transfer_number': 'TO-2024-001',
        'transfer_date': '2024-01-15',
        'from_outlet': 'Outlet Bandung',
        'to_outlet': 'Outlet Jakarta',
        'status': 'pending',
        'total_items': 3,
        'total_amount': '1200000',
        'notes': 'Transfer stok untuk kebutuhan mendesak',
        'created_by': 'Alice Johnson',
        'approved_by': null,
        'created_at': '2024-01-15T10:00:00Z',
        'updated_at': '2024-01-15T10:00:00Z',
        'items': [
          {
            'id': 1,
            'transfer_id': 1,
            'item_code': 'ITM001',
            'item_name': 'Kertas A4',
            'quantity': 5,
            'unit': 'Rim',
            'unit_price': '150000',
            'total': '750000',
          },
          {
            'id': 2,
            'transfer_id': 1,
            'item_code': 'ITM002',
            'item_name': 'Tinta Printer',
            'quantity': 2,
            'unit': 'Botol',
            'unit_price': '200000',
            'total': '400000',
          },
          {
            'id': 3,
            'transfer_id': 1,
            'item_code': 'ITM007',
            'item_name': 'Pulpen',
            'quantity': 2,
            'unit': 'Box',
            'unit_price': '25000',
            'total': '50000',
          },
        ],
      },
      {
        'id': 2,
        'transfer_number': 'TO-2024-002',
        'transfer_date': '2024-01-16',
        'from_outlet': 'Outlet Malang',
        'to_outlet': 'Outlet Surabaya',
        'status': 'approved',
        'total_items': 2,
        'total_amount': '800000',
        'notes': 'Transfer untuk event besar',
        'created_by': 'Charlie Brown',
        'approved_by': 'Manager B',
        'created_at': '2024-01-16T09:00:00Z',
        'updated_at': '2024-01-16T14:00:00Z',
        'items': [
          {
            'id': 4,
            'transfer_id': 2,
            'item_code': 'ITM003',
            'item_name': 'Banner Spanduk',
            'quantity': 1,
            'unit': 'Pcs',
            'unit_price': '600000',
            'total': '600000',
          },
          {
            'id': 5,
            'transfer_id': 2,
            'item_code': 'ITM005',
            'item_name': 'Stapler',
            'quantity': 4,
            'unit': 'Pcs',
            'unit_price': '50000',
            'total': '200000',
          },
        ],
      },
      {
        'id': 3,
        'transfer_number': 'TO-2024-003',
        'transfer_date': '2024-01-17',
        'from_outlet': 'Outlet Palembang',
        'to_outlet': 'Outlet Medan',
        'status': 'draft',
        'total_items': 1,
        'total_amount': '750000',
        'notes': 'Transfer untuk maintenance',
        'created_by': 'David Lee',
        'approved_by': null,
        'created_at': '2024-01-17T11:00:00Z',
        'updated_at': '2024-01-17T11:00:00Z',
        'items': [
          {
            'id': 6,
            'transfer_id': 3,
            'item_code': 'ITM004',
            'item_name': 'Obeng Set',
            'quantity': 1,
            'unit': 'Set',
            'unit_price': '750000',
            'total': '750000',
          },
        ],
      },
    ];

    return dummyData.map((item) => Transfer.fromJson(item)).toList();
  }

  // Create new transfer
  static Future<Map<String, dynamic>> createTransfer(
    Map<String, dynamic> transferData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Dummy validation
    if (transferData['transfer_date'] == null ||
        transferData['transfer_date'].toString().isEmpty) {
      return {'success': false, 'message': 'Transfer date is required'};
    }

    if (transferData['items'] == null ||
        (transferData['items'] as List).isEmpty) {
      return {'success': false, 'message': 'At least one item is required'};
    }

    // Dummy successful creation
    return {
      'success': true,
      'message': 'Transfer created successfully',
      'data': {
        'id': DateTime.now().millisecondsSinceEpoch,
        'transfer_number': 'TR-${DateTime.now().millisecondsSinceEpoch}',
        ...transferData,
        'status': 'draft',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Update transfer
  static Future<Map<String, dynamic>> updateTransfer(
    int id,
    Map<String, dynamic> transferData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return {
      'success': true,
      'message': 'Transfer updated successfully',
      'data': {
        'id': id,
        ...transferData,
        'updated_at': DateTime.now().toIso8601String(),
      },
    };
  }

  // Delete transfer
  static Future<Map<String, dynamic>> deleteTransfer(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    return {'success': true, 'message': 'Transfer deleted successfully'};
  }
}
