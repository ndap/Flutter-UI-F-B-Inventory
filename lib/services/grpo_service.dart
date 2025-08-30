import 'dart:math';
import '../../../models/grpo.dart';

class PurchaseOrderService {
  // Dummy data untuk purchase orders
  static final List<PurchaseOrder> _dummyPurchaseOrders = [];
  static int _nextId = 1;

  // Generate dummy data saat pertama kali dipanggil
  static void _initializeDummyData() {
    if (_dummyPurchaseOrders.isNotEmpty) return;

    final random = Random();
    final statuses = ['pending', 'shipping', 'received'];
    final suppliers = [
      'PT Supplier Utama',
      'CV Mitra Jaya',
      'UD Maju Bersama',
      'PT Global Supply',
      'CV Sukses Mandiri',
      'PT Maju Bersama',
      'CV Prima Jaya',
      'UD Sejahtera',
      'PT Mitra Abadi',
      'CV Berkah Jaya',
    ];
    final shippers = [
      'JNE Express',
      'SiCepat',
      'J&T Express',
      'Tiki',
      'Wahana Express',
      'Lion Parcel',
      'Ninja Express',
      'SAP Express',
      'Pandu Logistics',
      'Dakota Cargo',
    ];

    // Generate 50 dummy purchase orders
    for (int i = 1; i <= 50; i++) {
      final status = statuses[random.nextInt(statuses.length)];
      final supplier = suppliers[random.nextInt(suppliers.length)];
      final shipper = shippers[random.nextInt(shippers.length)];
      final itemCount = random.nextInt(5) + 1; // 1-5 items per PO

      final items = <POItem>[];
      for (int j = 1; j <= itemCount; j++) {
        items.add(
          POItem(
            id: j,
            purchaseOrderId: 'PO-${i.toString().padLeft(3, '0')}',
            itemCode:
                'ITEM-${i.toString().padLeft(3, '0')}-${j.toString().padLeft(2, '0')}',
            itemName: 'Item ${i}-${j}',
            qty: (random.nextInt(100) + 10).toString(),
            unit: ['PCS', 'KG', 'LITER', 'BOX', 'SET'][random.nextInt(5)],
            createdAt: DateTime.now()
                .subtract(Duration(days: random.nextInt(30)))
                .toIso8601String(),
            updatedAt: DateTime.now()
                .subtract(Duration(days: random.nextInt(7)))
                .toIso8601String(),
          ),
        );
      }

      final purchaseOrder = PurchaseOrder(
        id: i,
        noPo: 'PO-${i.toString().padLeft(3, '0')}',
        date: DateTime.now()
            .subtract(Duration(days: random.nextInt(90)))
            .toIso8601String(),
        supplier: supplier,
        status: status,
        shipper: shipper,
        createdAt: DateTime.now()
            .subtract(Duration(days: random.nextInt(30)))
            .toIso8601String(),
        updatedAt: DateTime.now()
            .subtract(Duration(days: random.nextInt(7)))
            .toIso8601String(),
        items: items,
      );

      _dummyPurchaseOrders.add(purchaseOrder);
    }
  }

  // Fetch pending purchase orders (dummy)
  static Future<List<PurchaseOrder>> fetchPendingPO() async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      // Return all purchase orders (both pending and received for demo)
      return List.from(_dummyPurchaseOrders);
    } catch (e) {
      throw Exception('Gagal memuat data purchase order: ${e.toString()}');
    }
  }

  // Get purchase order by ID (dummy)
  static Future<PurchaseOrder?> getPurchaseOrderById(int id) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final purchaseOrder = _dummyPurchaseOrders.firstWhere(
        (po) => po.id == id,
        orElse: () => throw Exception('Purchase order tidak ditemukan'),
      );
      return purchaseOrder;
    } catch (e) {
      return null;
    }
  }

  // Get purchase orders by status (dummy)
  static Future<List<PurchaseOrder>> getPurchaseOrdersByStatus(
    String status,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      return _dummyPurchaseOrders.where((po) => po.status == status).toList();
    } catch (e) {
      throw Exception('Gagal memuat data purchase order: ${e.toString()}');
    }
  }

  // Search purchase orders (dummy)
  static Future<List<PurchaseOrder>> searchPurchaseOrders(String query) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 700));

    try {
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
    } catch (e) {
      throw Exception('Gagal mencari purchase order: ${e.toString()}');
    }
  }

  // Create new purchase order (dummy)
  static Future<PurchaseOrder> createPurchaseOrder({
    required String supplier,
    required List<Map<String, dynamic>> items,
    String? shipper,
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      final newId = _nextId++;
      final poItems = <POItem>[];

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
            createdAt: DateTime.now().toIso8601String(),
            updatedAt: DateTime.now().toIso8601String(),
          ),
        );
      }

      final newPurchaseOrder = PurchaseOrder(
        id: newId,
        noPo: 'PO-${newId.toString().padLeft(3, '0')}',
        date: DateTime.now().toIso8601String(),
        supplier: supplier,
        status: 'pending',
        shipper: shipper,
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        items: poItems,
      );

      _dummyPurchaseOrders.add(newPurchaseOrder);

      return newPurchaseOrder;
    } catch (e) {
      throw Exception('Gagal membuat purchase order: ${e.toString()}');
    }
  }

  // Update purchase order status (dummy)
  static Future<PurchaseOrder> updatePurchaseOrderStatus(
    int id,
    String newStatus,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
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
    } catch (e) {
      throw Exception(
        'Gagal memperbarui status purchase order: ${e.toString()}',
      );
    }
  }

  // Delete purchase order (dummy)
  static Future<bool> deletePurchaseOrder(int id) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final index = _dummyPurchaseOrders.indexWhere((po) => po.id == id);
      if (index == -1) {
        throw Exception('Purchase order tidak ditemukan');
      }

      _dummyPurchaseOrders.removeAt(index);
      return true;
    } catch (e) {
      throw Exception('Gagal menghapus purchase order: ${e.toString()}');
    }
  }

  // Get purchase order statistics (dummy)
  static Future<Map<String, dynamic>> getPurchaseOrderStatistics() async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final totalOrders = _dummyPurchaseOrders.length;
      final pendingOrders = _dummyPurchaseOrders
          .where((po) => po.status == 'pending')
          .length;
      final shippingOrders = _dummyPurchaseOrders
          .where((po) => po.status == 'shipping')
          .length;
      final receivedOrders = _dummyPurchaseOrders
          .where((po) => po.status == 'received')
          .length;
      final uniqueSuppliers = _dummyPurchaseOrders
          .map((po) => po.supplier)
          .toSet()
          .length;

      return {
        'total_orders': totalOrders,
        'pending_orders': pendingOrders,
        'shipping_orders': shippingOrders,
        'received_orders': receivedOrders,
        'unique_suppliers': uniqueSuppliers,
        'this_month_orders': _dummyPurchaseOrders
            .where(
              (po) => DateTime.parse(po.date).month == DateTime.now().month,
            )
            .length,
      };
    } catch (e) {
      throw Exception('Gagal memuat statistik purchase order: ${e.toString()}');
    }
  }

  // Get purchase orders with pagination (dummy)
  static Future<Map<String, dynamic>> getPurchaseOrdersWithPagination({
    int page = 1,
    int perPage = 15,
    String? search,
    String? status,
    String? sortBy = 'date',
    String? sortOrder = 'desc',
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      List<PurchaseOrder> filteredOrders = List.from(_dummyPurchaseOrders);

      // Apply status filter
      if (status != null && status.isNotEmpty) {
        filteredOrders = filteredOrders
            .where((po) => po.status == status)
            .toList();
      }

      // Apply search filter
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

      // Apply sorting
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
          // Default sort by date desc
          filteredOrders.sort((a, b) {
            final dateA = DateTime.parse(a.date);
            final dateB = DateTime.parse(b.date);
            return dateB.compareTo(dateA);
          });
      }

      // Apply pagination
      final startIndex = (page - 1) * perPage;
      final endIndex = startIndex + perPage;
      final paginatedOrders = filteredOrders.length > startIndex
          ? filteredOrders.sublist(
              startIndex,
              endIndex > filteredOrders.length
                  ? filteredOrders.length
                  : endIndex,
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
          'available_statuses': ['pending', 'shipping', 'received'],
          'available_suppliers': _dummyPurchaseOrders
              .map((po) => po.supplier)
              .toSet()
              .toList(),
        },
      };
    } catch (e) {
      throw Exception('Gagal memuat data purchase order: ${e.toString()}');
    }
  }
}
