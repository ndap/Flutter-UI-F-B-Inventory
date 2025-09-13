import 'dart:math';
import '../../../../models/stock_opname.dart';

class StockOpnameService {
  static final List<StockOpname> _dummyStockOpnames = [];
  static int _nextId = 1;

  static void _initializeDummyData() {
    if (_dummyStockOpnames.isNotEmpty) return;

    final random = Random();
    const statuses = ['draft', 'pending', 'completed'];
    const outlets = ['HAUS Jakarta Pusat', 'HAUS Bandung', 'HAUS Surabaya'];
    const items = [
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
    ];
    const notes = [
      'Stock opname rutin bulanan',
      'Stock opname untuk audit',
      'Stock opname karena ada selisih',
    ];

    for (int i = 1; i <= 3; i++) {
      final status = statuses[random.nextInt(statuses.length)];
      final outlet = outlets[random.nextInt(outlets.length)];
      final note = notes[random.nextInt(notes.length)];
      const itemCount = 3;

      final stockOpnameItems = <StockOpnameItem>[];
      int totalVariance = 0;
      double totalVarianceAmount = 0;

      for (int j = 1; j <= itemCount; j++) {
        final item = items[random.nextInt(items.length)];
        final systemQty = random.nextInt(50) + 10;
        final actualQty = systemQty + (random.nextInt(11) - 5);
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
        createdBy: 'Staff ${random.nextInt(3) + 1}',
        approvedBy: status == 'completed' ? 'Manager 1' : null,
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

  static Future<void> _simulateDelay([int milliseconds = 500]) async {
    await Future.delayed(Duration(milliseconds: milliseconds));
  }

  static Future<List<StockOpname>> getStockOpnames() async {
    _initializeDummyData();
    await _simulateDelay(800);

    try {
      return List.from(_dummyStockOpnames);
    } catch (e) {
      throw Exception('Gagal memuat data stock opname: ${e.toString()}');
    }
  }

  static Future<StockOpname?> getStockOpnameById(int id) async {
    _initializeDummyData();
    await _simulateDelay(500);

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

  static Future<List<StockOpname>> getStockOpnamesByStatus(
    String status,
  ) async {
    _initializeDummyData();
    await _simulateDelay(600);

    try {
      return _dummyStockOpnames
          .where((so) => so.status.toLowerCase() == status.toLowerCase())
          .toList();
    } catch (e) {
      throw Exception('Gagal memuat data stock opname: ${e.toString()}');
    }
  }

  static Future<List<StockOpname>> searchStockOpnames(String query) async {
    _initializeDummyData();
    await _simulateDelay(700);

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

  static Future<StockOpname> createStockOpname({
    required String outletName,
    required String notes,
    required List<Map<String, dynamic>> items,
  }) async {
    _initializeDummyData();
    await _simulateDelay(1000);

    try {
      final newId = _nextId++;
      final stockOpnameItems = _createStockOpnameItems(items, newId);

      final totalVariance = stockOpnameItems.fold<int>(
        0,
        (sum, item) => sum + item.varianceQty.abs(),
      );
      final totalVarianceAmount = stockOpnameItems.fold<double>(
        0,
        (sum, item) => sum + (double.tryParse(item.varianceAmount) ?? 0),
      );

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

  static Future<StockOpname> updateStockOpnameStatus(
    int id,
    String newStatus,
  ) async {
    _initializeDummyData();
    await _simulateDelay(800);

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
        approvedBy: newStatus == 'completed'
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

  static Future<StockOpname> updateStockOpname({
    required int id,
    required String outletName,
    required String notes,
    required List<Map<String, dynamic>> items,
  }) async {
    _initializeDummyData();
    await _simulateDelay(900);

    try {
      final index = _dummyStockOpnames.indexWhere((so) => so.id == id);
      if (index == -1) {
        throw Exception('Stock opname tidak ditemukan');
      }

      final currentSO = _dummyStockOpnames[index];
      final updatedItems = _createStockOpnameItems(items, id);

      final totalVariance = updatedItems.fold<int>(
        0,
        (sum, item) => sum + item.varianceQty.abs(),
      );
      final totalVarianceAmount = updatedItems.fold<double>(
        0,
        (sum, item) => sum + (double.tryParse(item.varianceAmount) ?? 0),
      );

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

  static Future<bool> deleteStockOpname(int id) async {
    _initializeDummyData();
    await _simulateDelay(600);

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

  static Future<Map<String, dynamic>> getStockOpnameStatistics() async {
    _initializeDummyData();
    await _simulateDelay(500);

    try {
      final totalOpnames = _dummyStockOpnames.length;
      final draftOpnames = _dummyStockOpnames
          .where((so) => so.status == 'draft')
          .length;
      final pendingOpnames = _dummyStockOpnames
          .where((so) => so.status == 'pending')
          .length;
      final completedOpnames = _dummyStockOpnames
          .where((so) => so.status == 'completed')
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
        'completed_opnames': completedOpnames,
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

  static Future<Map<String, dynamic>> getStockOpnamesWithPagination({
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? sortBy = 'opnameDate',
    String? sortOrder = 'desc',
  }) async {
    _initializeDummyData();
    await _simulateDelay(800);

    try {
      List<StockOpname> filteredOpnames = List.from(_dummyStockOpnames);

      if (status != null && status.isNotEmpty) {
        filteredOpnames = filteredOpnames
            .where((so) => so.status.toLowerCase() == status.toLowerCase())
            .toList();
      }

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

      _sortStockOpnames(filteredOpnames, sortBy, sortOrder);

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
          'available_statuses': ['draft', 'pending', 'completed'],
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

  static List<StockOpnameItem> _createStockOpnameItems(
    List<Map<String, dynamic>> items,
    int stockOpnameId,
  ) {
    final stockOpnameItems = <StockOpnameItem>[];

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final systemQty = int.tryParse(item['systemQty']?.toString() ?? '0') ?? 0;
      final actualQty = int.tryParse(item['actualQty']?.toString() ?? '0') ?? 0;
      final varianceQty = actualQty - systemQty;
      final unitPrice =
          double.tryParse(item['unitPrice']?.toString() ?? '0') ?? 0;
      final varianceAmount = varianceQty * unitPrice;

      stockOpnameItems.add(
        StockOpnameItem(
          id: i + 1,
          stockOpnameId: stockOpnameId,
          itemCode:
              item['itemCode'] ??
              'ITEM-${stockOpnameId.toString().padLeft(3, '0')}-${(i + 1).toString().padLeft(2, '0')}',
          itemName: item['itemName'] ?? 'Item ${stockOpnameId}-${i + 1}',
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

    return stockOpnameItems;
  }

  static void _sortStockOpnames(
    List<StockOpname> opnames,
    String? sortBy,
    String? sortOrder,
  ) {
    switch (sortBy) {
      case 'opnameDate':
        opnames.sort((a, b) {
          final dateA = DateTime.parse(a.opnameDate);
          final dateB = DateTime.parse(b.opnameDate);
          return sortOrder == 'desc'
              ? dateB.compareTo(dateA)
              : dateA.compareTo(dateB);
        });
        break;
      case 'opnameNumber':
        opnames.sort((a, b) {
          return sortOrder == 'desc'
              ? b.opnameNumber.compareTo(a.opnameNumber)
              : a.opnameNumber.compareTo(b.opnameNumber);
        });
        break;
      case 'status':
        opnames.sort((a, b) {
          return sortOrder == 'desc'
              ? b.status.compareTo(a.status)
              : a.status.compareTo(b.status);
        });
        break;
      case 'outletName':
        opnames.sort((a, b) {
          return sortOrder == 'desc'
              ? b.outletName.compareTo(a.outletName)
              : a.outletName.compareTo(b.outletName);
        });
        break;
      default:
        opnames.sort((a, b) {
          final dateA = DateTime.parse(a.opnameDate);
          final dateB = DateTime.parse(b.opnameDate);
          return dateB.compareTo(dateA);
        });
    }
  }
}
