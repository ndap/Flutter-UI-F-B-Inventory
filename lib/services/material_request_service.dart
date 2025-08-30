import 'dart:math';
import '../../../models/material_request.dart';

class MaterialRequestService {
  // Dummy data untuk material requests
  static final List<MaterialRequest> _dummyMaterialRequests = [];
  static int _nextId = 1;

  // Generate dummy data saat pertama kali dipanggil
  static void _initializeDummyData() {
    if (_dummyMaterialRequests.isNotEmpty) return;

    final random = Random();
    final statuses = ['draft', 'pending', 'approved', 'completed', 'rejected'];
    final reasons = [
      'Kebutuhan operasional harian',
      'Stok habis',
      'Maintenance equipment',
      'Proyek baru',
      'Penggantian barang rusak',
      'Persiapan event',
      'Kebutuhan darurat',
      'Renovasi outlet',
      'Upgrade sistem',
      'Training material',
    ];
    final outlets = [
      'Outlet Jakarta Pusat',
      'Outlet Jakarta Selatan',
      'Outlet Jakarta Barat',
      'Outlet Jakarta Utara',
      'Outlet Jakarta Timur',
      'Outlet Bandung',
      'Outlet Surabaya',
      'Outlet Medan',
      'Outlet Semarang',
      'Outlet Yogyakarta',
    ];
    final items = [
      {'code': 'ITEM-001', 'name': 'Kertas A4', 'uom': 'RIM'},
      {'code': 'ITEM-002', 'name': 'Tinta Printer', 'uom': 'BOTOL'},
      {'code': 'ITEM-003', 'name': 'Pulpen', 'uom': 'PCS'},
      {'code': 'ITEM-004', 'name': 'Stapler', 'uom': 'PCS'},
      {'code': 'ITEM-005', 'name': 'Kertas HVS', 'uom': 'RIM'},
      {'code': 'ITEM-006', 'name': 'Toner Printer', 'uom': 'PCS'},
      {'code': 'ITEM-007', 'name': 'Pensil', 'uom': 'PCS'},
      {'code': 'ITEM-008', 'name': 'Penghapus', 'uom': 'PCS'},
      {'code': 'ITEM-009', 'name': 'Penggaris', 'uom': 'PCS'},
      {'code': 'ITEM-010', 'name': 'Map Folder', 'uom': 'PCS'},
      {'code': 'ITEM-011', 'name': 'Lem Kertas', 'uom': 'BOTOL'},
      {'code': 'ITEM-012', 'name': 'Gunting', 'uom': 'PCS'},
      {'code': 'ITEM-013', 'name': 'Isolasi', 'uom': 'ROLL'},
      {'code': 'ITEM-014', 'name': 'Kertas Karbon', 'uom': 'BOX'},
      {'code': 'ITEM-015', 'name': 'Binder Clip', 'uom': 'BOX'},
    ];

    // Generate 50 dummy material requests
    for (int i = 1; i <= 50; i++) {
      final status = statuses[random.nextInt(statuses.length)];
      final outlet = outlets[random.nextInt(outlets.length)];
      final reason = reasons[random.nextInt(reasons.length)];
      final itemCount = random.nextInt(5) + 1; // 1-5 items per request

      final details = <MaterialRequestDetail>[];
      for (int j = 1; j <= itemCount; j++) {
        final item = items[random.nextInt(items.length)];
        details.add(
          MaterialRequestDetail(
            item: ItemInfo(
              id: j,
              itemCode: item['code']!,
              itemName: item['name']!,
              uom: item['uom'],
              transactionType: 'material_request',
            ),
            quantity: random.nextInt(50) + 1, // 1-50 quantity
          ),
        );
      }

      final materialRequest = MaterialRequest(
        id: i,
        requestNumber: 'MR-${i.toString().padLeft(3, '0')}',
        requestedDate: DateTime.now()
            .subtract(Duration(days: random.nextInt(30)))
            .toIso8601String(),
        dueDate: DateTime.now()
            .add(Duration(days: random.nextInt(14) + 1))
            .toIso8601String(),
        reason: reason,
        status: status,
        createdAt: DateTime.now()
            .subtract(Duration(days: random.nextInt(30)))
            .toIso8601String(),
        updatedAt: DateTime.now()
            .subtract(Duration(days: random.nextInt(7)))
            .toIso8601String(),
        details: details,
        createdBy: UserInfo(
          id: random.nextInt(100) + 1,
          fullName: outlet,
          email: 'outlet${i}@example.com',
        ),
        approvedAreaManagerBy: status == 'approved' || status == 'completed'
            ? UserInfo(
                id: random.nextInt(100) + 101,
                fullName: 'Area Manager ${random.nextInt(10) + 1}',
                email: 'am${random.nextInt(10) + 1}@example.com',
              )
            : null,
        rejectedBy: status == 'rejected'
            ? UserInfo(
                id: random.nextInt(100) + 201,
                fullName: 'Rejector ${random.nextInt(5) + 1}',
                email: 'rejector${random.nextInt(5) + 1}@example.com',
              )
            : null,
        approvedAt: status == 'approved' || status == 'completed'
            ? DateTime.now()
                  .subtract(Duration(days: random.nextInt(7)))
                  .toIso8601String()
            : null,
        rejectedAt: status == 'rejected'
            ? DateTime.now()
                  .subtract(Duration(days: random.nextInt(3)))
                  .toIso8601String()
            : null,
        rejectedReason: status == 'rejected' ? 'Budget tidak tersedia' : null,
        isSubmission: status == 'draft' ? 0 : 1,
      );

      _dummyMaterialRequests.add(materialRequest);
    }
  }

  // Get all material requests (dummy)
  static Future<List<MaterialRequest>> getMaterialRequests() async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      return List.from(_dummyMaterialRequests);
    } catch (e) {
      throw Exception('Gagal memuat data material request: ${e.toString()}');
    }
  }

  // Get material request by ID (dummy)
  static Future<MaterialRequest?> getMaterialRequestById(int id) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final materialRequest = _dummyMaterialRequests.firstWhere(
        (mr) => mr.id == id,
        orElse: () => throw Exception('Material request tidak ditemukan'),
      );
      return materialRequest;
    } catch (e) {
      return null;
    }
  }

  // Get material requests by status (dummy)
  static Future<List<MaterialRequest>> getMaterialRequestsByStatus(
    String status,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      return _dummyMaterialRequests
          .where((mr) => mr.status.toLowerCase() == status.toLowerCase())
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data material request: ${e.toString()}');
    }
  }

  // Search material requests (dummy)
  static Future<List<MaterialRequest>> searchMaterialRequests(
    String query,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 700));

    try {
      final searchQuery = query.toLowerCase();
      return _dummyMaterialRequests.where((mr) {
        return mr.requestNumber.toLowerCase().contains(searchQuery) ||
            mr.reason?.toLowerCase().contains(searchQuery) == true ||
            mr.status.toLowerCase().contains(searchQuery) ||
            mr.createdBy?.fullName.toLowerCase().contains(searchQuery) ==
                true ||
            mr.details.any(
              (detail) =>
                  detail.item.itemName.toLowerCase().contains(searchQuery) ||
                  detail.item.itemCode.toLowerCase().contains(searchQuery),
            );
      }).toList();
    } catch (e) {
      throw Exception('Gagal mencari material request: ${e.toString()}');
    }
  }

  // Create new material request (dummy)
  static Future<MaterialRequest> createMaterialRequest({
    required String reason,
    required String dueDate,
    required List<Map<String, dynamic>> items,
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      final newId = _nextId++;
      final details = <MaterialRequestDetail>[];

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        details.add(
          MaterialRequestDetail(
            item: ItemInfo(
              id: i + 1,
              itemCode:
                  item['itemCode'] ??
                  'ITEM-${newId.toString().padLeft(3, '0')}-${(i + 1).toString().padLeft(2, '0')}',
              itemName: item['itemName'] ?? 'Item ${newId}-${i + 1}',
              uom: item['uom'] ?? 'PCS',
              transactionType: 'material_request',
            ),
            quantity: int.tryParse(item['quantity']?.toString() ?? '1') ?? 1,
          ),
        );
      }

      final newMaterialRequest = MaterialRequest(
        id: newId,
        requestNumber: 'MR-${newId.toString().padLeft(3, '0')}',
        requestedDate: DateTime.now().toIso8601String(),
        dueDate: dueDate,
        reason: reason,
        status: 'draft',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        details: details,
        createdBy: UserInfo(
          id: 1,
          fullName: 'Outlet Jakarta Pusat',
          email: 'outlet@example.com',
        ),
        isSubmission: 0,
      );

      _dummyMaterialRequests.add(newMaterialRequest);

      return newMaterialRequest;
    } catch (e) {
      throw Exception('Gagal membuat material request: ${e.toString()}');
    }
  }

  // Update material request status (dummy)
  static Future<MaterialRequest> updateMaterialRequestStatus(
    int id,
    String newStatus,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final index = _dummyMaterialRequests.indexWhere((mr) => mr.id == id);
      if (index == -1) {
        throw Exception('Material request tidak ditemukan');
      }

      final currentMR = _dummyMaterialRequests[index];
      final updatedMR = MaterialRequest(
        id: currentMR.id,
        requestNumber: currentMR.requestNumber,
        requestedDate: currentMR.requestedDate,
        dueDate: currentMR.dueDate,
        reason: currentMR.reason,
        status: newStatus,
        createdAt: currentMR.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        details: currentMR.details,
        createdBy: currentMR.createdBy,
        approvedAreaManagerBy:
            newStatus == 'approved' || newStatus == 'completed'
            ? UserInfo(
                id: 101,
                fullName: 'Area Manager 1',
                email: 'am1@example.com',
              )
            : currentMR.approvedAreaManagerBy,
        rejectedBy: newStatus == 'rejected'
            ? UserInfo(
                id: 201,
                fullName: 'Rejector 1',
                email: 'rejector1@example.com',
              )
            : currentMR.rejectedBy,
        approvedAt: newStatus == 'approved' || newStatus == 'completed'
            ? DateTime.now().toIso8601String()
            : currentMR.approvedAt,
        rejectedAt: newStatus == 'rejected'
            ? DateTime.now().toIso8601String()
            : currentMR.rejectedAt,
        rejectedReason: newStatus == 'rejected'
            ? 'Budget tidak tersedia'
            : currentMR.rejectedReason,
        isSubmission: newStatus == 'draft' ? 0 : 1,
      );

      _dummyMaterialRequests[index] = updatedMR;

      return updatedMR;
    } catch (e) {
      throw Exception(
        'Gagal memperbarui status material request: ${e.toString()}',
      );
    }
  }

  // Delete material request (dummy)
  static Future<bool> deleteMaterialRequest(int id) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final index = _dummyMaterialRequests.indexWhere((mr) => mr.id == id);
      if (index == -1) {
        throw Exception('Material request tidak ditemukan');
      }

      _dummyMaterialRequests.removeAt(index);
      return true;
    } catch (e) {
      throw Exception('Gagal menghapus material request: ${e.toString()}');
    }
  }

  // Get material request statistics (dummy)
  static Future<Map<String, dynamic>> getMaterialRequestStatistics() async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final totalRequests = _dummyMaterialRequests.length;
      final draftRequests = _dummyMaterialRequests
          .where((mr) => mr.status == 'draft')
          .length;
      final pendingRequests = _dummyMaterialRequests
          .where((mr) => mr.status == 'pending')
          .length;
      final approvedRequests = _dummyMaterialRequests
          .where((mr) => mr.status == 'approved')
          .length;
      final completedRequests = _dummyMaterialRequests
          .where((mr) => mr.status == 'completed')
          .length;
      final rejectedRequests = _dummyMaterialRequests
          .where((mr) => mr.status == 'rejected')
          .length;
      final uniqueOutlets = _dummyMaterialRequests
          .map((mr) => mr.createdBy?.fullName)
          .toSet()
          .length;

      return {
        'total_requests': totalRequests,
        'draft_requests': draftRequests,
        'pending_requests': pendingRequests,
        'approved_requests': approvedRequests,
        'completed_requests': completedRequests,
        'rejected_requests': rejectedRequests,
        'unique_outlets': uniqueOutlets,
        'this_month_requests': _dummyMaterialRequests
            .where(
              (mr) =>
                  DateTime.parse(mr.requestedDate).month ==
                  DateTime.now().month,
            )
            .length,
      };
    } catch (e) {
      throw Exception(
        'Gagal memuat statistik material request: ${e.toString()}',
      );
    }
  }

  // Get material requests with pagination (dummy)
  static Future<Map<String, dynamic>> getMaterialRequestsWithPagination({
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? sortBy = 'requestedDate',
    String? sortOrder = 'desc',
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      List<MaterialRequest> filteredRequests = List.from(
        _dummyMaterialRequests,
      );

      // Apply status filter
      if (status != null && status.isNotEmpty) {
        filteredRequests = filteredRequests
            .where((mr) => mr.status.toLowerCase() == status.toLowerCase())
            .toList();
      }

      // Apply search filter
      if (search != null && search.isNotEmpty) {
        final query = search.toLowerCase();
        filteredRequests = filteredRequests.where((mr) {
          return mr.requestNumber.toLowerCase().contains(query) ||
              mr.reason?.toLowerCase().contains(query) == true ||
              mr.status.toLowerCase().contains(query) ||
              mr.createdBy?.fullName.toLowerCase().contains(query) == true ||
              mr.details.any(
                (detail) =>
                    detail.item.itemName.toLowerCase().contains(query) ||
                    detail.item.itemCode.toLowerCase().contains(query),
              );
        }).toList();
      }

      // Apply sorting
      switch (sortBy) {
        case 'requestedDate':
          filteredRequests.sort((a, b) {
            final dateA = DateTime.parse(a.requestedDate);
            final dateB = DateTime.parse(b.requestedDate);
            return sortOrder == 'desc'
                ? dateB.compareTo(dateA)
                : dateA.compareTo(dateB);
          });
          break;
        case 'requestNumber':
          filteredRequests.sort((a, b) {
            return sortOrder == 'desc'
                ? b.requestNumber.compareTo(a.requestNumber)
                : a.requestNumber.compareTo(b.requestNumber);
          });
          break;
        case 'status':
          filteredRequests.sort((a, b) {
            return sortOrder == 'desc'
                ? b.status.compareTo(a.status)
                : a.status.compareTo(b.status);
          });
          break;
        default:
          // Default sort by requestedDate desc
          filteredRequests.sort((a, b) {
            final dateA = DateTime.parse(a.requestedDate);
            final dateB = DateTime.parse(b.requestedDate);
            return dateB.compareTo(dateA);
          });
      }

      // Apply pagination
      final startIndex = (page - 1) * perPage;
      final endIndex = startIndex + perPage;
      final paginatedRequests = filteredRequests.length > startIndex
          ? filteredRequests.sublist(
              startIndex,
              endIndex > filteredRequests.length
                  ? filteredRequests.length
                  : endIndex,
            )
          : <MaterialRequest>[];

      return {
        'success': true,
        'message': 'Material requests retrieved successfully',
        'data': paginatedRequests,
        'pagination': {
          'current_page': page,
          'last_page': (filteredRequests.length / perPage).ceil(),
          'per_page': perPage,
          'total': filteredRequests.length,
          'from': filteredRequests.isNotEmpty ? startIndex + 1 : 0,
          'to': endIndex > filteredRequests.length
              ? filteredRequests.length
              : endIndex,
        },
        'filters': {
          'available_statuses': [
            'draft',
            'pending',
            'approved',
            'completed',
            'rejected',
          ],
          'available_outlets': _dummyMaterialRequests
              .map((mr) => mr.createdBy?.fullName)
              .toSet()
              .toList(),
        },
      };
    } catch (e) {
      throw Exception('Gagal memuat data material request: ${e.toString()}');
    }
  }
}
