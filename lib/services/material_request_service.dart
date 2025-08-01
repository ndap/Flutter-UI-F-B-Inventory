import '../models/material_request.dart';

class MaterialRequestService {
  // Get all material requests
  static Future<List<MaterialRequest>> getMaterialRequests({
    String? status,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy data
    final dummyData = [
      {
        'id': 1,
        'request_number': 'MR-2024-001',
        'request_date': '2024-01-15',
        'due_date': '2024-01-25',
        'request_reason': 'Stok habis untuk item tertentu',
        'request_by': 'John Doe',
        'status': 'pending',
        'approved_by': null,
        'rejected_by': null,
        'created_at': '2024-01-15T10:00:00Z',
        'updated_at': '2024-01-15T10:00:00Z',
        'items': [
          {
            'id': 1,
            'material_request_id': 1,
            'item_id': 1,
            'item_code': 'ITM001',
            'item_name': 'Kertas A4',
            'item_qty': 10,
            'unit': 'Rim',
            'created_at': '2024-01-15T10:00:00Z',
            'updated_at': '2024-01-15T10:00:00Z',
          },
          {
            'id': 2,
            'material_request_id': 1,
            'item_id': 2,
            'item_code': 'ITM002',
            'item_name': 'Tinta Printer',
            'item_qty': 5,
            'unit': 'Botol',
            'created_at': '2024-01-15T10:00:00Z',
            'updated_at': '2024-01-15T10:00:00Z',
          },
        ],
        'outlet_id': 1,
        'outlet_name': 'Outlet Jakarta',
      },
      {
        'id': 2,
        'request_number': 'MR-2024-002',
        'request_date': '2024-01-16',
        'due_date': '2024-01-26',
        'request_reason': 'Persiapan event besar',
        'request_by': 'Jane Smith',
        'status': 'approved',
        'approved_by': 'Manager A',
        'rejected_by': null,
        'created_at': '2024-01-16T09:00:00Z',
        'updated_at': '2024-01-16T14:00:00Z',
        'items': [
          {
            'id': 3,
            'material_request_id': 2,
            'item_id': 3,
            'item_code': 'ITM003',
            'item_name': 'Banner Spanduk',
            'item_qty': 2,
            'unit': 'Pcs',
            'created_at': '2024-01-16T09:00:00Z',
            'updated_at': '2024-01-16T09:00:00Z',
          },
        ],
        'outlet_id': 2,
        'outlet_name': 'Outlet Bandung',
      },
      {
        'id': 3,
        'request_number': 'MR-2024-003',
        'request_date': '2024-01-17',
        'due_date': '2024-01-27',
        'request_reason': 'Maintenance rutin',
        'request_by': 'Bob Wilson',
        'status': 'draft',
        'approved_by': null,
        'rejected_by': null,
        'created_at': '2024-01-17T11:00:00Z',
        'updated_at': '2024-01-17T11:00:00Z',
        'items': [
          {
            'id': 4,
            'material_request_id': 3,
            'item_id': 4,
            'item_code': 'ITM004',
            'item_name': 'Obeng Set',
            'item_qty': 1,
            'unit': 'Set',
            'created_at': '2024-01-17T11:00:00Z',
            'updated_at': '2024-01-17T11:00:00Z',
          },
        ],
        'outlet_id': 3,
        'outlet_name': 'Outlet Surabaya',
      },
    ];

    // Filter by status if provided
    List<Map<String, dynamic>> filteredData = dummyData;
    if (status != null && status.isNotEmpty) {
      filteredData = dummyData
          .where((item) => item['status'] == status)
          .toList();
    }

    return filteredData.map((item) => MaterialRequest.fromJson(item)).toList();
  }

  // Get single material request by ID
  static Future<MaterialRequest> getMaterialRequest(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Find dummy data by ID
    final dummyData = {
      'id': id,
      'request_number': 'MR-2024-00$id',
      'request_date': '2024-01-15',
      'due_date': '2024-01-25',
      'request_reason': 'Stok habis untuk item tertentu',
      'request_by': 'John Doe',
      'status': 'pending',
      'approved_by': null,
      'rejected_by': null,
      'created_at': '2024-01-15T10:00:00Z',
      'updated_at': '2024-01-15T10:00:00Z',
      'items': [
        {
          'id': 1,
          'material_request_id': id,
          'item_id': 1,
          'item_code': 'ITM001',
          'item_name': 'Kertas A4',
          'item_qty': 10,
          'unit': 'Rim',
          'created_at': '2024-01-15T10:00:00Z',
          'updated_at': '2024-01-15T10:00:00Z',
        },
        {
          'id': 2,
          'material_request_id': id,
          'item_id': 2,
          'item_code': 'ITM002',
          'item_name': 'Tinta Printer',
          'item_qty': 5,
          'unit': 'Botol',
          'created_at': '2024-01-15T10:00:00Z',
          'updated_at': '2024-01-15T10:00:00Z',
        },
      ],
      'outlet_id': 1,
      'outlet_name': 'Outlet Jakarta',
    };

    return MaterialRequest.fromJson(dummyData);
  }

  // Create new material request
  static Future<MaterialRequest> createMaterialRequest(
    Map<String, dynamic> requestData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Generate new ID
    final newId = DateTime.now().millisecondsSinceEpoch;

    // Create dummy response
    final dummyData = {
      'id': newId,
      'request_number':
          'MR-2024-${newId.toString().substring(newId.toString().length - 3)}',
      'request_date': DateTime.now().toIso8601String().split('T')[0],
      'due_date': requestData['due_date'],
      'request_reason': requestData['request_reason'],
      'request_by': 'John Doe',
      'status': 'pending',
      'approved_by': null,
      'rejected_by': null,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'items': (requestData['items'] as List<dynamic>)
          .map(
            (item) => {
              'id':
                  DateTime.now().millisecondsSinceEpoch +
                  (requestData['items'] as List).indexOf(item),
              'material_request_id': newId,
              'item_id': item['item_id'] ?? 1,
              'item_code': item['item_code'] ?? 'ITM001',
              'item_name': item['item_name'],
              'item_qty': item['item_qty'],
              'unit': item['unit'],
              'created_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            },
          )
          .toList(),
      'outlet_id': 1,
      'outlet_name': 'Outlet Jakarta',
    };

    return MaterialRequest.fromJson(dummyData);
  }

  // Create new material request as draft
  static Future<MaterialRequest> createMaterialRequestDraft(
    Map<String, dynamic> requestData,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1200));

    // Generate new ID
    final newId = DateTime.now().millisecondsSinceEpoch;

    // Create dummy response
    final dummyData = {
      'id': newId,
      'request_number':
          'MR-2024-${newId.toString().substring(newId.toString().length - 3)}',
      'request_date': DateTime.now().toIso8601String().split('T')[0],
      'due_date': requestData['due_date'],
      'request_reason': requestData['request_reason'],
      'request_by': 'John Doe',
      'status': 'draft',
      'approved_by': null,
      'rejected_by': null,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'items': (requestData['items'] as List<dynamic>)
          .map(
            (item) => {
              'id':
                  DateTime.now().millisecondsSinceEpoch +
                  (requestData['items'] as List).indexOf(item),
              'material_request_id': newId,
              'item_id': item['item_id'] ?? 1,
              'item_code': item['item_code'] ?? 'ITM001',
              'item_name': item['item_name'],
              'item_qty': item['item_qty'],
              'unit': item['unit'],
              'created_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            },
          )
          .toList(),
      'outlet_id': 1,
      'outlet_name': 'Outlet Jakarta',
    };

    return MaterialRequest.fromJson(dummyData);
  }

  // Update material request status
  static Future<MaterialRequest> updateMaterialRequestStatus({
    required int id,
    required String status,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Create dummy response
    final dummyData = {
      'id': id,
      'request_number': 'MR-2024-00$id',
      'request_date': '2024-01-15',
      'due_date': '2024-01-25',
      'request_reason': 'Stok habis untuk item tertentu',
      'request_by': 'John Doe',
      'status': status,
      'approved_by': status == 'approved' ? 'Manager A' : null,
      'rejected_by': status == 'rejected' ? 'Manager B' : null,
      'created_at': '2024-01-15T10:00:00Z',
      'updated_at': DateTime.now().toIso8601String(),
      'items': [
        {
          'id': 1,
          'material_request_id': id,
          'item_id': 1,
          'item_code': 'ITM001',
          'item_name': 'Kertas A4',
          'item_qty': 10,
          'unit': 'Rim',
          'created_at': '2024-01-15T10:00:00Z',
          'updated_at': '2024-01-15T10:00:00Z',
        },
      ],
      'outlet_id': 1,
      'outlet_name': 'Outlet Jakarta',
    };

    return MaterialRequest.fromJson(dummyData);
  }

  // Update material request (and change status to pending)
  static Future<MaterialRequest> updateMaterialRequest({
    required int id,
    required String dueDate,
    required String requestReason,
    required List<Map<String, dynamic>> items,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Create dummy response
    final dummyData = {
      'id': id,
      'request_number': 'MR-2024-00$id',
      'request_date': '2024-01-15',
      'due_date': dueDate,
      'request_reason': requestReason,
      'request_by': 'John Doe',
      'status': 'pending',
      'approved_by': null,
      'rejected_by': null,
      'created_at': '2024-01-15T10:00:00Z',
      'updated_at': DateTime.now().toIso8601String(),
      'items': items
          .map(
            (item) => {
              'id': DateTime.now().millisecondsSinceEpoch + items.indexOf(item),
              'material_request_id': id,
              'item_id': item['item_id'] ?? 1,
              'item_code': item['item_code'] ?? 'ITM001',
              'item_name': item['item_name'],
              'item_qty': item['item_qty'],
              'unit': item['unit'],
              'created_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            },
          )
          .toList(),
      'outlet_id': 1,
      'outlet_name': 'Outlet Jakarta',
    };

    return MaterialRequest.fromJson(dummyData);
  }

  // Delete material request
  static Future<bool> deleteMaterialRequest(int id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Always return true for dummy
    return true;
  }

  // Revision material request (move from pending back to draft)
  static Future<Map<String, dynamic>> revision({
    required int id,
    required String remarks,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return {
      'success': true,
      'message': 'Material request moved to revision successfully',
      'data': {'id': id, 'status': 'draft', 'remarks': remarks},
    };
  }
}
