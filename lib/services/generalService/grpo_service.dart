import '../../../../models/grpo.dart';

class PurchaseOrderService {
  static final List<PurchaseOrder> _dummyPurchaseOrders = [];
  static int _nextId = 4;

  static void _initializeDummyData() {
    if (_dummyPurchaseOrders.isNotEmpty) return;

    final now = DateTime.now();
    final items1 = [
      POItem(
        id: 1,
        purchaseOrderId: 'PO-001',
        itemCode: 'ITEM-001-01',
        itemName: 'Laptop Dell Inspiron',
        qty: '5',
        unit: 'PCS',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
      ),
    ];

    final items2 = [
      POItem(
        id: 2,
        purchaseOrderId: 'PO-002',
        itemCode: 'ITEM-002-01',
        itemName: 'Mouse Wireless',
        qty: '20',
        unit: 'PCS',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
      ),
    ];

    final items3 = [
      POItem(
        id: 3,
        purchaseOrderId: 'PO-003',
        itemCode: 'ITEM-003-01',
        itemName: 'Keyboard Mechanical',
        qty: '10',
        unit: 'PCS',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
      ),
    ];

    _dummyPurchaseOrders.addAll([
      PurchaseOrder(
        id: 1,
        noPo: 'PO-001',
        date: now.toIso8601String(),
        supplier: 'PT Supplier Utama',
        status: 'approved',
        shipper: 'JNE Express',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
        items: items1,
      ),
      PurchaseOrder(
        id: 2,
        noPo: 'PO-002',
        date: now.toIso8601String(),
        supplier: 'CV Mitra Jaya',
        status: 'pending',
        shipper: 'SiCepat',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
        items: items2,
      ),
      PurchaseOrder(
        id: 3,
        noPo: 'PO-003',
        date: now.toIso8601String(),
        supplier: 'UD Maju Bersama',
        status: 'rejected',
        shipper: 'J&T Express',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String(),
        items: items3,
      ),
    ]);
  }

  static Future<List<PurchaseOrder>> fetchPendingPO() async {
    _initializeDummyData();
    return List.from(_dummyPurchaseOrders);
  }

  static Future<PurchaseOrder?> getPurchaseOrderById(int id) async {
    _initializeDummyData();
    try {
      return _dummyPurchaseOrders.firstWhere((po) => po.id == id);
    } catch (e) {
      return null;
    }
  }

  static Future<List<PurchaseOrder>> getPurchaseOrdersByStatus(
    String status,
  ) async {
    _initializeDummyData();
    return _dummyPurchaseOrders.where((po) => po.status == status).toList();
  }

  static Future<List<PurchaseOrder>> searchPurchaseOrders(String query) async {
    _initializeDummyData();
    final searchQuery = query.toLowerCase();
    return _dummyPurchaseOrders.where((po) {
      return po.noPo.toLowerCase().contains(searchQuery) ||
          po.supplier.toLowerCase().contains(searchQuery) ||
          po.status.toLowerCase().contains(searchQuery) ||
          po.items.any(
            (item) =>
                item.itemName.toLowerCase().contains(searchQuery) ||
                item.itemCode.toLowerCase().contains(searchQuery),
          );
    }).toList();
  }

  static Future<PurchaseOrder> createPurchaseOrder({
    required String supplier,
    required List<Map<String, dynamic>> items,
    String? shipper,
  }) async {
    _initializeDummyData();

    final newId = _nextId++;
    final poItems = <POItem>[];
    final now = DateTime.now();

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      poItems.add(
        POItem(
          id: i + 1,
          purchaseOrderId: 'PO-${newId.toString().padLeft(3, '0')}',
          itemCode:
              item['itemCode'] ??
              'ITEM-${newId.toString().padLeft(3, '0')}-${(i + 1).toString().padLeft(2, '0')}',
          itemName: item['itemName'] ?? 'Item ${newId}-${i + 1}',
          qty: item['qty']?.toString() ?? '10',
          unit: item['unit'] ?? 'PCS',
          createdAt: now.toIso8601String(),
          updatedAt: now.toIso8601String(),
        ),
      );
    }

    final newPurchaseOrder = PurchaseOrder(
      id: newId,
      noPo: 'PO-${newId.toString().padLeft(3, '0')}',
      date: now.toIso8601String(),
      supplier: supplier,
      status: 'pending',
      shipper: shipper,
      createdAt: now.toIso8601String(),
      updatedAt: now.toIso8601String(),
      items: poItems,
    );

    _dummyPurchaseOrders.add(newPurchaseOrder);
    return newPurchaseOrder;
  }

  static Future<PurchaseOrder> updatePurchaseOrderStatus(
    int id,
    String newStatus,
  ) async {
    _initializeDummyData();

    final index = _dummyPurchaseOrders.indexWhere((po) => po.id == id);
    if (index == -1) {
      throw Exception('Purchase order tidak ditemukan');
    }

    final currentPO = _dummyPurchaseOrders[index];
    final updatedPO = PurchaseOrder(
      id: currentPO.id,
      noPo: currentPO.noPo,
      date: currentPO.date,
      supplier: currentPO.supplier,
      status: newStatus,
      shipper: currentPO.shipper,
      createdAt: currentPO.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
      items: currentPO.items,
    );

    _dummyPurchaseOrders[index] = updatedPO;
    return updatedPO;
  }

  static Future<bool> deletePurchaseOrder(int id) async {
    _initializeDummyData();

    final index = _dummyPurchaseOrders.indexWhere((po) => po.id == id);
    if (index == -1) {
      throw Exception('Purchase order tidak ditemukan');
    }

    _dummyPurchaseOrders.removeAt(index);
    return true;
  }

  static Future<Map<String, dynamic>> getPurchaseOrderStatistics() async {
    _initializeDummyData();

    final totalOrders = _dummyPurchaseOrders.length;
    final pendingOrders = _dummyPurchaseOrders
        .where((po) => po.status == 'pending')
        .length;
    final approvedOrders = _dummyPurchaseOrders
        .where((po) => po.status == 'approved')
        .length;
    final rejectedOrders = _dummyPurchaseOrders
        .where((po) => po.status == 'rejected')
        .length;
    final uniqueSuppliers = _dummyPurchaseOrders
        .map((po) => po.supplier)
        .toSet()
        .length;

    return {
      'total_orders': totalOrders,
      'pending_orders': pendingOrders,
      'approved_orders': approvedOrders,
      'rejected_orders': rejectedOrders,
      'unique_suppliers': uniqueSuppliers,
      'this_month_orders': _dummyPurchaseOrders
          .where((po) => DateTime.parse(po.date).month == DateTime.now().month)
          .length,
    };
  }

  static Future<Map<String, dynamic>> getPurchaseOrdersWithPagination({
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? sortBy = 'date',
    String? sortOrder = 'desc',
  }) async {
    _initializeDummyData();

    List<PurchaseOrder> filteredOrders = List.from(_dummyPurchaseOrders);

    if (status != null && status.isNotEmpty) {
      filteredOrders = filteredOrders
          .where((po) => po.status == status)
          .toList();
    }

    if (search != null && search.isNotEmpty) {
      final query = search.toLowerCase();
      filteredOrders = filteredOrders.where((po) {
        return po.noPo.toLowerCase().contains(query) ||
            po.supplier.toLowerCase().contains(query) ||
            po.status.toLowerCase().contains(query) ||
            po.items.any(
              (item) =>
                  item.itemName.toLowerCase().contains(query) ||
                  item.itemCode.toLowerCase().contains(query),
            );
      }).toList();
    }

    switch (sortBy) {
      case 'date':
        filteredOrders.sort((a, b) {
          final dateA = DateTime.parse(a.date);
          final dateB = DateTime.parse(b.date);
          return sortOrder == 'desc'
              ? dateB.compareTo(dateA)
              : dateA.compareTo(dateB);
        });
        break;
      case 'supplier':
        filteredOrders.sort((a, b) {
          return sortOrder == 'desc'
              ? b.supplier.compareTo(a.supplier)
              : a.supplier.compareTo(b.supplier);
        });
        break;
      case 'status':
        filteredOrders.sort((a, b) {
          return sortOrder == 'desc'
              ? b.status.compareTo(a.status)
              : a.status.compareTo(b.status);
        });
        break;
      default:
        filteredOrders.sort((a, b) {
          final dateA = DateTime.parse(a.date);
          final dateB = DateTime.parse(b.date);
          return dateB.compareTo(dateA);
        });
    }

    final startIndex = (page - 1) * perPage;
    final endIndex = startIndex + perPage;
    final paginatedOrders = filteredOrders.length > startIndex
        ? filteredOrders.sublist(
            startIndex,
            endIndex > filteredOrders.length ? filteredOrders.length : endIndex,
          )
        : <PurchaseOrder>[];

    return {
      'success': true,
      'message': 'Purchase orders retrieved successfully',
      'data': paginatedOrders,
      'pagination': {
        'current_page': page,
        'last_page': (filteredOrders.length / perPage).ceil(),
        'per_page': perPage,
        'total': filteredOrders.length,
        'from': filteredOrders.isNotEmpty ? startIndex + 1 : 0,
        'to': endIndex > filteredOrders.length
            ? filteredOrders.length
            : endIndex,
      },
      'filters': {
        'available_statuses': ['pending', 'approved', 'rejected'],
        'available_suppliers': _dummyPurchaseOrders
            .map((po) => po.supplier)
            .toSet()
            .toList(),
      },
    };
  }
}
