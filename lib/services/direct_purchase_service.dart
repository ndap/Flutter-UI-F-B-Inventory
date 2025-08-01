import '../models/direct_purchase.dart';

class DirectPurchaseService {
  // Add this method to fetch direct purchases
  static Future<List<DirectPurchase>> getDirectPurchases() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy data
    final dummyData = [
      {
        'id': 1,
        'user_id': '1',
        'purchase_date': '2024-01-15',
        'supplier': 'PT Supplier ABC',
        'expense_type': 'Inventory',
        'notes': 'Pembelian untuk stok bulanan',
        'total_amount': '2500000',
        'status': 'pending',
        'items': [
          {
            'id': 1,
            'direct_purchase_id': '1',
            'item_name': 'Kertas A4',
            'description': 'Kertas A4 80gsm',
            'quantity': '10',
            'unit': 'Rim',
            'unit_price': '150000',
            'total': '1500000',
            'purchase_proof': null,
            'created_at': '2024-01-15T10:00:00Z',
            'updated_at': '2024-01-15T10:00:00Z',
          },
          {
            'id': 2,
            'direct_purchase_id': '1',
            'item_name': 'Tinta Printer',
            'description': 'Tinta printer warna',
            'quantity': '5',
            'unit': 'Botol',
            'unit_price': '200000',
            'total': '1000000',
            'purchase_proof': null,
            'created_at': '2024-01-15T10:00:00Z',
            'updated_at': '2024-01-15T10:00:00Z',
          },
        ],
        'created_at': '2024-01-15T10:00:00Z',
        'updated_at': '2024-01-15T10:00:00Z',
        'user': {'id': 1, 'name': 'John Doe', 'email': 'john@example.com'},
        'remarks': null,
        'no': 'DP-2024-001',
        'approved_by_user': null,
        'rejected_by_user': null,
      },
      {
        'id': 2,
        'user_id': '1',
        'purchase_date': '2024-01-16',
        'supplier': 'PT Supplier XYZ',
        'expense_type': 'Non-Inventory',
        'notes': 'Pembelian untuk maintenance',
        'total_amount': '1500000',
        'status': 'approved',
        'items': [
          {
            'id': 3,
            'direct_purchase_id': '2',
            'item_name': 'Obeng Set',
            'description': 'Set obeng lengkap',
            'quantity': '2',
            'unit': 'Set',
            'unit_price': '750000',
            'total': '1500000',
            'purchase_proof': null,
            'created_at': '2024-01-16T09:00:00Z',
            'updated_at': '2024-01-16T09:00:00Z',
          },
        ],
        'created_at': '2024-01-16T09:00:00Z',
        'updated_at': '2024-01-16T14:00:00Z',
        'user': {'id': 1, 'name': 'John Doe', 'email': 'john@example.com'},
        'remarks': null,
        'no': 'DP-2024-002',
        'approved_by_user': {
          'id': 2,
          'name': 'Manager A',
          'email': 'manager@example.com',
        },
        'rejected_by_user': null,
      },
      {
        'id': 3,
        'user_id': '1',
        'purchase_date': '2024-01-17',
        'supplier': 'PT Supplier DEF',
        'expense_type': 'Inventory',
        'notes': 'Pembelian untuk event',
        'total_amount': '3000000',
        'status': 'draft',
        'items': [
          {
            'id': 4,
            'direct_purchase_id': '3',
            'item_name': 'Banner Spanduk',
            'description': 'Banner spanduk 3x6 meter',
            'quantity': '3',
            'unit': 'Pcs',
            'unit_price': '1000000',
            'total': '3000000',
            'purchase_proof': null,
            'created_at': '2024-01-17T11:00:00Z',
            'updated_at': '2024-01-17T11:00:00Z',
          },
        ],
        'created_at': '2024-01-17T11:00:00Z',
        'updated_at': '2024-01-17T11:00:00Z',
        'user': {'id': 1, 'name': 'John Doe', 'email': 'john@example.com'},
        'remarks': null,
        'no': 'DP-2024-003',
        'approved_by_user': null,
        'rejected_by_user': null,
      },
    ];

    return dummyData.map((item) => DirectPurchase.fromJson(item)).toList();
  }

  static Future<bool> addDirectPurchase({
    required String purchaseDate,
    required String supplier,
    required String expenseType,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Always return true for dummy
    return true;
  }

  static Future<bool> addDirectPurchaseAsDraft({
    required String purchaseDate,
    required String supplier,
    required String expenseType,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1200));

    // Always return true for dummy
    return true;
  }

  static Future<DirectPurchase?> getDirectPurchaseDetail(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Create dummy data based on ID
    final dummyData = {
      'id': id,
      'user_id': '1',
      'purchase_date': '2024-01-15',
      'supplier': 'PT Supplier ABC',
      'expense_type': 'Inventory',
      'notes': 'Pembelian untuk stok bulanan',
      'total_amount': '2500000',
      'status': 'pending',
      'items': [
        {
          'id': 1,
          'direct_purchase_id': id.toString(),
          'item_name': 'Kertas A4',
          'description': 'Kertas A4 80gsm',
          'quantity': '10',
          'unit': 'Rim',
          'unit_price': '150000',
          'total': '1500000',
          'purchase_proof': null,
          'created_at': '2024-01-15T10:00:00Z',
          'updated_at': '2024-01-15T10:00:00Z',
        },
        {
          'id': 2,
          'direct_purchase_id': id.toString(),
          'item_name': 'Tinta Printer',
          'description': 'Tinta printer warna',
          'quantity': '5',
          'unit': 'Botol',
          'unit_price': '200000',
          'total': '1000000',
          'purchase_proof': null,
          'created_at': '2024-01-15T10:00:00Z',
          'updated_at': '2024-01-15T10:00:00Z',
        },
      ],
      'created_at': '2024-01-15T10:00:00Z',
      'updated_at': '2024-01-15T10:00:00Z',
      'user': {'id': 1, 'name': 'John Doe', 'email': 'john@example.com'},
      'remarks': null,
      'no': 'DP-2024-00$id',
      'approved_by_user': null,
      'rejected_by_user': null,
    };

    return DirectPurchase.fromJson(dummyData);
  }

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
      'data': {'id': id, 'status': status, 'remarks': remarks},
    };
  }

  static Future<bool> deleteDirectPurchase(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Always return true for dummy
    return true;
  }

  static Future<Map<String, dynamic>> revision({
    required int id,
    required String remarks,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return {
      'success': true,
      'message': 'Direct purchase moved to revision successfully',
      'data': {'id': id, 'status': 'draft', 'remarks': remarks},
    };
  }

  static Future<Map<String, dynamic>> updateDirectPurchase({
    required int id,
    required String purchaseDate,
    required String supplier,
    required String expenseType,
    String? notes,
    required List<Map<String, dynamic>> items,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1500));

    return {
      'success': true,
      'message': 'Direct purchase updated successfully',
      'data': {'id': id, 'status': 'pending'},
    };
  }

  static Future<Map<String, dynamic>> forceDelete(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    return {'success': true, 'message': 'Direct purchase deleted successfully'};
  }
}
