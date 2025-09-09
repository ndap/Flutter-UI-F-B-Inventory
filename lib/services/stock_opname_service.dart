import 'dart:math';
import '../../../models/stock_opname.dart';

class StockOpnameService {
  // Dummy data untuk stock opnames
  static final List<StockOpname> _dummyStockOpnames = [];
  static int _nextId = 1;

  // Generate dummy data saat pertama kali dipanggil
  static void _initializeDummyData() {
    if (_dummyStockOpnames.isNotEmpty) return;

    final random = Random();
    final statuses = [
      'draft',
      'pending',
      'in_progress',
      'completed',
      'rejected',
    ];
    final outlets = [
      'HAUS Jakarta Pusat',
      'HAUS Jakarta Selatan',
      'HAUS Jakarta Barat',
      'HAUS Jakarta Utara',
      'HAUS Jakarta Timur',
      'HAUS Bandung',
      'HAUS Surabaya',
      'HAUS Medan',
      'HAUS Semarang',
      'HAUS Yogyakarta',
      'HAUS Senopati',
      'HAUS Kemang',
      'HAUS Tangerang',
      'HAUS Bekasi',
      'HAUS Depok',
    ];
    final items = [
      {
        'code': 'ITEM-001',
        'name': 'Kertas A4',
        'unit': 'RIM',
        'price': '50000',
      },
      {
        'code': 'ITEM-002',
        'name': 'Tinta Printer',
        'unit': 'BOTOL',
        'price': '75000',
      },
      {'code': 'ITEM-003', 'name': 'Pulpen', 'unit': 'PCS', 'price': '2500'},
      {'code': 'ITEM-004', 'name': 'Stapler', 'unit': 'PCS', 'price': '15000'},
      {
        'code': 'ITEM-005',
        'name': 'Kertas HVS',
        'unit': 'RIM',
        'price': '45000',
      },
      {
        'code': 'ITEM-006',
        'name': 'Toner Printer',
        'unit': 'PCS',
        'price': '250000',
      },
      {'code': 'ITEM-007', 'name': 'Pensil', 'unit': 'PCS', 'price': '1500'},
      {'code': 'ITEM-008', 'name': 'Penghapus', 'unit': 'PCS', 'price': '3000'},
      {'code': 'ITEM-009', 'name': 'Penggaris', 'unit': 'PCS', 'price': '8000'},
      {
        'code': 'ITEM-010',
        'name': 'Map Folder',
        'unit': 'PCS',
        'price': '12000',
      },
      {
        'code': 'ITEM-011',
        'name': 'Lem Kertas',
        'unit': 'BOTOL',
        'price': '18000',
      },
      {'code': 'ITEM-012', 'name': 'Gunting', 'unit': 'PCS', 'price': '25000'},
      {'code': 'ITEM-013', 'name': 'Isolasi', 'unit': 'ROLL', 'price': '8000'},
      {
        'code': 'ITEM-014',
        'name': 'Kertas Karbon',
        'unit': 'BOX',
        'price': '35000',
      },
      {
        'code': 'ITEM-015',
        'name': 'Binder Clip',
        'unit': 'BOX',
        'price': '15000',
      },
    ];
    final notes = [
      'Stock opname rutin bulanan',
      'Stock opname untuk audit',
      'Stock opname karena ada selisih',
      'Stock opname untuk closing tahun',
      'Stock opname untuk persiapan event',
      'Stock opname untuk maintenance',
      'Stock opname untuk upgrade sistem',
      'Stock opname untuk relokasi outlet',
      'Stock opname untuk merger',
      'Stock opname untuk expansion',
    ];

    // Generate 50 dummy stock opnames
    for (int i = 1; i <= 50; i++) {
      final status = statuses[random.nextInt(statuses.length)];
      final outlet = outlets[random.nextInt(outlets.length)];
      final note = notes[random.nextInt(notes.length)];
      final itemCount = random.nextInt(10) + 5; // 5-15 items per stock opname

      final stockOpnameItems = <StockOpnameItem>[];
      int totalVariance = 0;
      double totalVarianceAmount = 0;

      for (int j = 1; j <= itemCount; j++) {
        final item = items[random.nextInt(items.length)];
        final systemQty = random.nextInt(100) + 10; // 10-110 system qty
        final actualQty = systemQty + (random.nextInt(21) - 10); // ±10 variance
        final varianceQty = actualQty - systemQty;
        final unitPrice = double.parse(item['price']!);
        final varianceAmount = varianceQty * unitPrice;

        totalVariance += varianceQty.abs();
        totalVarianceAmount += varianceAmount.abs();

        stockOpnameItems.add(
          StockOpnameItem(
            id: j,
            stockOpnameId: i,
            itemCode: item['code']!,
            itemName: item['name']!,
            systemQty: systemQty,
            actualQty: actualQty,
            varianceQty: varianceQty,
            unitPrice: item['price']!,
            varianceAmount: varianceAmount.toStringAsFixed(0),
            unit: item['unit']!,
            notes: varianceQty != 0 ? 'Selisih dengan sistem' : '',
          ),
        );
      }

      final stockOpname = StockOpname(
        id: i,
        opnameNumber:
            'SO-${DateTime.now().year}-${i.toString().padLeft(3, '0')}',
        opnameDate: DateTime.now()
            .subtract(Duration(days: random.nextInt(30)))
            .toIso8601String(),
        outletName: outlet,
        status: status,
        totalItems: itemCount,
        totalVariance: totalVariance,
        totalVarianceAmount: totalVarianceAmount.toStringAsFixed(0),
        notes: note,
        createdBy: 'Staff ${random.nextInt(10) + 1}',
        approvedBy: status == 'completed' || status == 'rejected'
            ? 'Manager ${random.nextInt(5) + 1}'
            : null,
        createdAt: DateTime.now()
            .subtract(Duration(days: random.nextInt(30)))
            .toIso8601String(),
        updatedAt: DateTime.now()
            .subtract(Duration(days: random.nextInt(7)))
            .toIso8601String(),
        items: stockOpnameItems,
      );

      _dummyStockOpnames.add(stockOpname);
    }
  }

  // Get all stock opnames (dummy)
  static Future<List<StockOpname>> getStockOpnames() async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      return List.from(_dummyStockOpnames);
    } catch (e) {
      throw Exception('Gagal memuat data stock opname: ${e.toString()}');
    }
  }

  // Get stock opname by ID (dummy)
  static Future<StockOpname?> getStockOpnameById(int id) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final stockOpname = _dummyStockOpnames.firstWhere(
        (so) => so.id == id,
        orElse: () => throw Exception('Stock opname tidak ditemukan'),
      );
      return stockOpname;
    } catch (e) {
      return null;
    }
  }

  // Get stock opnames by status (dummy)
  static Future<List<StockOpname>> getStockOpnamesByStatus(
    String status,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      return _dummyStockOpnames
          .where((so) => so.status.toLowerCase() == status.toLowerCase())
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data stock opname: ${e.toString()}');
    }
  }

  // Search stock opnames (dummy)
  static Future<List<StockOpname>> searchStockOpnames(String query) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 700));

    try {
      final searchQuery = query.toLowerCase();
      return _dummyStockOpnames.where((so) {
        return so.opnameNumber.toLowerCase().contains(searchQuery) ||
            so.outletName.toLowerCase().contains(searchQuery) ||
            so.status.toLowerCase().contains(searchQuery) ||
            so.notes.toLowerCase().contains(searchQuery) ||
            so.createdBy.toLowerCase().contains(searchQuery) ||
            so.items.any(
              (item) =>
                  item.itemName.toLowerCase().contains(searchQuery) ||
                  item.itemCode.toLowerCase().contains(searchQuery),
            );
      }).toList();
    } catch (e) {
      throw Exception('Gagal mencari stock opname: ${e.toString()}');
    }
  }

  // Create new stock opname (dummy)
  static Future<StockOpname> createStockOpname({
    required String outletName,
    required String notes,
    required List<Map<String, dynamic>> items,
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      final newId = _nextId++;
      final stockOpnameItems = <StockOpnameItem>[];
      int totalVariance = 0;
      double totalVarianceAmount = 0;

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        final systemQty =
            int.tryParse(item['systemQty']?.toString() ?? '0') ?? 0;
        final actualQty =
            int.tryParse(item['actualQty']?.toString() ?? '0') ?? 0;
        final varianceQty = actualQty - systemQty;
        final unitPrice =
            double.tryParse(item['unitPrice']?.toString() ?? '0') ?? 0;
        final varianceAmount = varianceQty * unitPrice;

        totalVariance += varianceQty.abs();
        totalVarianceAmount += varianceAmount.abs();

        stockOpnameItems.add(
          StockOpnameItem(
            id: i + 1,
            stockOpnameId: newId,
            itemCode:
                item['itemCode'] ??
                'ITEM-${newId.toString().padLeft(3, '0')}-${(i + 1).toString().padLeft(2, '0')}',
            itemName: item['itemName'] ?? 'Item ${newId}-${i + 1}',
            systemQty: systemQty,
            actualQty: actualQty,
            varianceQty: varianceQty,
            unitPrice: item['unitPrice']?.toString() ?? '0',
            varianceAmount: varianceAmount.toStringAsFixed(0),
            unit: item['unit'] ?? 'PCS',
            notes: item['notes'] ?? '',
          ),
        );
      }

      final newStockOpname = StockOpname(
        id: newId,
        opnameNumber:
            'SO-${DateTime.now().year}-${newId.toString().padLeft(3, '0')}',
        opnameDate: DateTime.now().toIso8601String(),
        outletName: outletName,
        status: 'draft',
        totalItems: items.length,
        totalVariance: totalVariance,
        totalVarianceAmount: totalVarianceAmount.toStringAsFixed(0),
        notes: notes,
        createdBy: 'Staff 1',
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        items: stockOpnameItems,
      );

      _dummyStockOpnames.add(newStockOpname);

      return newStockOpname;
    } catch (e) {
      throw Exception('Gagal membuat stock opname: ${e.toString()}');
    }
  }

  // Update stock opname status (dummy)
  static Future<StockOpname> updateStockOpnameStatus(
    int id,
    String newStatus,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final index = _dummyStockOpnames.indexWhere((so) => so.id == id);
      if (index == -1) {
        throw Exception('Stock opname tidak ditemukan');
      }

      final currentSO = _dummyStockOpnames[index];
      final updatedSO = StockOpname(
        id: currentSO.id,
        opnameNumber: currentSO.opnameNumber,
        opnameDate: currentSO.opnameDate,
        outletName: currentSO.outletName,
        status: newStatus,
        totalItems: currentSO.totalItems,
        totalVariance: currentSO.totalVariance,
        totalVarianceAmount: currentSO.totalVarianceAmount,
        notes: currentSO.notes,
        createdBy: currentSO.createdBy,
        approvedBy: newStatus == 'completed' || newStatus == 'rejected'
            ? 'Manager 1'
            : currentSO.approvedBy,
        createdAt: currentSO.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        items: currentSO.items,
      );

      _dummyStockOpnames[index] = updatedSO;

      return updatedSO;
    } catch (e) {
      throw Exception('Gagal memperbarui status stock opname: ${e.toString()}');
    }
  }

  // Update stock opname (dummy)
  static Future<StockOpname> updateStockOpname({
    required int id,
    required String outletName,
    required String notes,
    required List<Map<String, dynamic>> items,
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 900));

    try {
      final index = _dummyStockOpnames.indexWhere((so) => so.id == id);
      if (index == -1) {
        throw Exception('Stock opname tidak ditemukan');
      }

      final currentSO = _dummyStockOpnames[index];

      final updatedItems = <StockOpnameItem>[];
      int totalVariance = 0;
      double totalVarianceAmount = 0;

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        final systemQty =
            int.tryParse(item['systemQty']?.toString() ?? '0') ?? 0;
        final actualQty =
            int.tryParse(item['actualQty']?.toString() ?? '0') ?? 0;
        final varianceQty = actualQty - systemQty;
        final unitPrice =
            double.tryParse(item['unitPrice']?.toString() ?? '0') ?? 0;
        final varianceAmount = varianceQty * unitPrice;

        totalVariance += varianceQty.abs();
        totalVarianceAmount += varianceAmount.abs();

        updatedItems.add(
          StockOpnameItem(
            id: i + 1,
            stockOpnameId: id,
            itemCode:
                item['itemCode'] ??
                'ITEM-${id.toString().padLeft(3, '0')}-${(i + 1).toString().padLeft(2, '0')}',
            itemName: item['itemName'] ?? 'Item ${id}-${i + 1}',
            systemQty: systemQty,
            actualQty: actualQty,
            varianceQty: varianceQty,
            unitPrice: item['unitPrice']?.toString() ?? '0',
            varianceAmount: varianceAmount.toStringAsFixed(0),
            unit: item['unit'] ?? 'PCS',
            notes: item['notes'] ?? '',
          ),
        );
      }

      final updatedSO = StockOpname(
        id: currentSO.id,
        opnameNumber: currentSO.opnameNumber,
        opnameDate: currentSO.opnameDate,
        outletName: outletName,
        status: currentSO.status,
        totalItems: items.length,
        totalVariance: totalVariance,
        totalVarianceAmount: totalVarianceAmount.toStringAsFixed(0),
        notes: notes,
        createdBy: currentSO.createdBy,
        approvedBy: currentSO.approvedBy,
        createdAt: currentSO.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
        items: updatedItems,
      );

      _dummyStockOpnames[index] = updatedSO;
      return updatedSO;
    } catch (e) {
      throw Exception('Gagal memperbarui stock opname: ${e.toString()}');
    }
  }

  // Delete stock opname (dummy)
  static Future<bool> deleteStockOpname(int id) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final index = _dummyStockOpnames.indexWhere((so) => so.id == id);
      if (index == -1) {
        throw Exception('Stock opname tidak ditemukan');
      }

      _dummyStockOpnames.removeAt(index);
      return true;
    } catch (e) {
      throw Exception('Gagal menghapus stock opname: ${e.toString()}');
    }
  }

  // Get stock opname statistics (dummy)
  static Future<Map<String, dynamic>> getStockOpnameStatistics() async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final totalOpnames = _dummyStockOpnames.length;
      final draftOpnames = _dummyStockOpnames
          .where((so) => so.status == 'draft')
          .length;
      final pendingOpnames = _dummyStockOpnames
          .where((so) => so.status == 'pending')
          .length;
      final inProgressOpnames = _dummyStockOpnames
          .where((so) => so.status == 'in_progress')
          .length;
      final completedOpnames = _dummyStockOpnames
          .where((so) => so.status == 'completed')
          .length;
      final rejectedOpnames = _dummyStockOpnames
          .where((so) => so.status == 'rejected')
          .length;
      final uniqueOutlets = _dummyStockOpnames
          .map((so) => so.outletName)
          .toSet()
          .length;
      final totalVarianceAmount = _dummyStockOpnames.fold<double>(
        0,
        (sum, so) => sum + (double.tryParse(so.totalVarianceAmount) ?? 0),
      );

      return {
        'total_opnames': totalOpnames,
        'draft_opnames': draftOpnames,
        'pending_opnames': pendingOpnames,
        'in_progress_opnames': inProgressOpnames,
        'completed_opnames': completedOpnames,
        'rejected_opnames': rejectedOpnames,
        'unique_outlets': uniqueOutlets,
        'total_variance_amount': totalVarianceAmount.toStringAsFixed(0),
        'this_month_opnames': _dummyStockOpnames
            .where(
              (so) =>
                  DateTime.parse(so.opnameDate).month == DateTime.now().month,
            )
            .length,
      };
    } catch (e) {
      throw Exception('Gagal memuat statistik stock opname: ${e.toString()}');
    }
  }

  // Get stock opnames with pagination (dummy)
  static Future<Map<String, dynamic>> getStockOpnamesWithPagination({
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? sortBy = 'opnameDate',
    String? sortOrder = 'desc',
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      List<StockOpname> filteredOpnames = List.from(_dummyStockOpnames);

      // Apply status filter
      if (status != null && status.isNotEmpty) {
        filteredOpnames = filteredOpnames
            .where((so) => so.status.toLowerCase() == status.toLowerCase())
            .toList();
      }

      // Apply search filter
      if (search != null && search.isNotEmpty) {
        final query = search.toLowerCase();
        filteredOpnames = filteredOpnames.where((so) {
          return so.opnameNumber.toLowerCase().contains(query) ||
              so.outletName.toLowerCase().contains(query) ||
              so.status.toLowerCase().contains(query) ||
              so.notes.toLowerCase().contains(query) ||
              so.createdBy.toLowerCase().contains(query) ||
              so.items.any(
                (item) =>
                    item.itemName.toLowerCase().contains(query) ||
                    item.itemCode.toLowerCase().contains(query),
              );
        }).toList();
      }

      // Apply sorting
      switch (sortBy) {
        case 'opnameDate':
          filteredOpnames.sort((a, b) {
            final dateA = DateTime.parse(a.opnameDate);
            final dateB = DateTime.parse(b.opnameDate);
            return sortOrder == 'desc'
                ? dateB.compareTo(dateA)
                : dateA.compareTo(dateB);
          });
          break;
        case 'opnameNumber':
          filteredOpnames.sort((a, b) {
            return sortOrder == 'desc'
                ? b.opnameNumber.compareTo(a.opnameNumber)
                : a.opnameNumber.compareTo(b.opnameNumber);
          });
          break;
        case 'status':
          filteredOpnames.sort((a, b) {
            return sortOrder == 'desc'
                ? b.status.compareTo(a.status)
                : a.status.compareTo(b.status);
          });
          break;
        case 'outletName':
          filteredOpnames.sort((a, b) {
            return sortOrder == 'desc'
                ? b.outletName.compareTo(a.outletName)
                : a.outletName.compareTo(b.outletName);
          });
          break;
        default:
          // Default sort by opnameDate desc
          filteredOpnames.sort((a, b) {
            final dateA = DateTime.parse(a.opnameDate);
            final dateB = DateTime.parse(b.opnameDate);
            return dateB.compareTo(dateA);
          });
      }

      // Apply pagination
      final startIndex = (page - 1) * perPage;
      final endIndex = startIndex + perPage;
      final paginatedOpnames = filteredOpnames.length > startIndex
          ? filteredOpnames.sublist(
              startIndex,
              endIndex > filteredOpnames.length
                  ? filteredOpnames.length
                  : endIndex,
            )
          : <StockOpname>[];

      return {
        'success': true,
        'message': 'Stock opnames retrieved successfully',
        'data': paginatedOpnames,
        'pagination': {
          'current_page': page,
          'last_page': (filteredOpnames.length / perPage).ceil(),
          'per_page': perPage,
          'total': filteredOpnames.length,
          'from': filteredOpnames.isNotEmpty ? startIndex + 1 : 0,
          'to': endIndex > filteredOpnames.length
              ? filteredOpnames.length
              : endIndex,
        },
        'filters': {
          'available_statuses': [
            'draft',
            'pending',
            'in_progress',
            'completed',
            'rejected',
          ],
          'available_outlets': _dummyStockOpnames
              .map((so) => so.outletName)
              .toSet()
              .toList(),
        },
      };
    } catch (e) {
      throw Exception('Gagal memuat data stock opname: ${e.toString()}');
    }
  }
}
