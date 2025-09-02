import 'dart:convert';
import 'dart:math';
import '../../../models/direct_purchase.dart';

class DirectPurchaseService {
  // Dummy data untuk direct purchase
  static final List<DirectPurchase> _dummyPurchases = [];
  static int _nextId = 1;

  // Generate dummy data saat pertama kali dipanggil
  static void _initializeDummyData() {
    if (_dummyPurchases.isNotEmpty) return;

    final random = Random();
    final statuses = [
      'pending',
      'approved_am',
      'approved_scm',
      'approved',
      'reject',
    ];
    final expenseTypes = [
      {'id': 'EXP-OPR-001', 'name': 'Operasional'},
      {'id': 'EXP-MKT-001', 'name': 'Marketing'},
      {'id': 'EXP-PRD-001', 'name': 'Produksi'},
      {'id': 'EXP-MNT-001', 'name': 'Maintenance'},
      {'id': 'EXP-ADM-001', 'name': 'Administrasi'},
    ];

    // Generate 50 dummy purchases
    for (int i = 1; i <= 50; i++) {
      final status = statuses[random.nextInt(statuses.length)];
      final expense = expenseTypes[random.nextInt(expenseTypes.length)];
      final itemCount = random.nextInt(3) + 1; // 1-3 items per purchase

      final details = <DirectPurchaseDetail>[];
      double totalAmount = 0;

      for (int j = 1; j <= itemCount; j++) {
        final quantity = random.nextInt(20) + 1;
        final itemPrice = (random.nextDouble() * 100000 + 10000)
            .roundToDouble();
        final itemTotal = quantity * itemPrice;
        totalAmount += itemTotal;

        details.add(
          DirectPurchaseDetail(
            item: Item(
              itemId:
                  'ITEM-${i.toString().padLeft(3, '0')}-${j.toString().padLeft(2, '0')}',
              itemName: 'Item ${i}-${j}',
              description: 'Deskripsi item ${i}-${j}',
              unit: ['PCS', 'KG', 'LITER', 'BOX'][random.nextInt(4)],
            ),
            quantity: quantity,
            itemPrice: itemPrice,
            itemTotalPrice: itemTotal,
          ),
        );
      }

      final purchase = DirectPurchase(
        directPurchaseId: 'DP-2024-${i.toString().padLeft(4, '0')}',
        purchaseStoreName: 'Toko ${status.capitalize()} ${i}',
        purchaseDate: DateTime.now()
            .subtract(Duration(days: random.nextInt(30)))
            .toIso8601String(),
        status: status,
        notes: 'Catatan untuk ${status} ${i}',
        totalDirPurch: totalAmount.toString(),
        isInterface: false,
        details: details,
        expense: Expense(
          expenseId: expense['id'] as String,
          expenseName: expense['name'] as String,
        ),
        approvedAmBy:
            status == 'approved_am' ||
                status == 'approved_scm' ||
                status == 'approved'
            ? 'User AM ${i}'
            : null,
        approvedAmAt:
            status == 'approved_am' ||
                status == 'approved_scm' ||
                status == 'approved'
            ? DateTime.now()
                  .subtract(Duration(days: random.nextInt(7)))
                  .toIso8601String()
            : null,
        approvedScmBy: status == 'approved_scm' || status == 'approved'
            ? 'User SCM ${i}'
            : null,
        approvedScmAt: status == 'approved_scm' || status == 'approved'
            ? DateTime.now()
                  .subtract(Duration(days: random.nextInt(5)))
                  .toIso8601String()
            : null,
        approvedAccBy: status == 'approved' ? 'User ACC ${i}' : null,
        approvedAccAt: status == 'approved'
            ? DateTime.now()
                  .subtract(Duration(days: random.nextInt(3)))
                  .toIso8601String()
            : null,
        rejectedById: status == 'reject' ? 'User Reject ${i}' : null,
        rejectedAt: status == 'reject'
            ? DateTime.now()
                  .subtract(Duration(days: random.nextInt(2)))
                  .toIso8601String()
            : null,
      );

      _dummyPurchases.add(purchase);
    }
  }

  // Get all direct purchases (dummy)
  static Future<DirectPurchaseListResponse> getDirectPurchases({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
  }) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      List<DirectPurchase> filteredPurchases = List.from(_dummyPurchases);

      // Apply status filter
      if (status != null && status != 'all') {
        filteredPurchases = filteredPurchases
            .where((p) => p.status == status)
            .toList();
      }

      // Apply search filter
      if (search != null && search.isNotEmpty) {
        final query = search.toLowerCase();
        filteredPurchases = filteredPurchases.where((p) {
          return p.directPurchaseId?.toLowerCase().contains(query) == true ||
              p.purchaseStoreName.toLowerCase().contains(query) ||
              p.expense?.expenseName.toLowerCase().contains(query) == true ||
              p.status.toLowerCase().contains(query) ||
              p.notes?.toLowerCase().contains(query) == true ||
              p.details.any(
                (item) =>
                    item.getItemName().toLowerCase().contains(query) ||
                    item.getItemDescription().toLowerCase().contains(query),
              );
        }).toList();
      }

      // Sort by purchase date (newest first)
      filteredPurchases.sort((a, b) {
        try {
          return DateTime.parse(
            b.purchaseDate,
          ).compareTo(DateTime.parse(a.purchaseDate));
        } catch (e) {
          return 0;
        }
      });

      // Apply pagination
      final startIndex = (page - 1) * perPage;
      final endIndex = startIndex + perPage;
      final paginatedPurchases = filteredPurchases.length > startIndex
          ? filteredPurchases.sublist(
              startIndex,
              endIndex > filteredPurchases.length
                  ? filteredPurchases.length
                  : endIndex,
            )
          : <DirectPurchase>[];

      return DirectPurchaseListResponse.success(
        message: 'Data berhasil dimuat',
        data: paginatedPurchases,
        pagination: {
          'current_page': page,
          'per_page': perPage,
          'total': filteredPurchases.length,
          'last_page': (filteredPurchases.length / perPage).ceil(),
          'has_more': endIndex < filteredPurchases.length,
        },
      );
    } catch (e) {
      return DirectPurchaseListResponse.error(
        'Gagal memuat data: ${e.toString()}',
      );
    }
  }

  // Get direct purchase detail (dummy)
  static Future<DirectPurchaseResponse> getDirectPurchaseDetail(
    String purchaseId,
  ) async {
    _initializeDummyData();

    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final purchase = _dummyPurchases.firstWhere(
        (p) => p.directPurchaseId == purchaseId,
        orElse: () => throw Exception('Direct purchase tidak ditemukan'),
      );

      return DirectPurchaseResponse.success(
        message: 'Data berhasil dimuat',
        data: purchase,
      );
    } catch (e) {
      return DirectPurchaseResponse.error(
        'Gagal memuat detail: ${e.toString()}',
      );
    }
  }

  // Create dummy direct purchase detail with specific status
  static DirectPurchaseResponse createDummyDirectPurchaseDetailWithStatus(
    String purchaseId,
    String status,
  ) {
    final random = Random();
    final expenseTypes = [
      {'id': 'EXP-OPR-001', 'name': 'Operasional'},
      {'id': 'EXP-MKT-001', 'name': 'Marketing'},
      {'id': 'EXP-PRD-001', 'name': 'Produksi'},
      {'id': 'EXP-MNT-001', 'name': 'Maintenance'},
    ];

    final expense = expenseTypes[random.nextInt(expenseTypes.length)];
    final itemCount = random.nextInt(3) + 1;
    final details = <DirectPurchaseDetail>[];
    double totalAmount = 0;

    for (int j = 1; j <= itemCount; j++) {
      final quantity = random.nextInt(20) + 1;
      final itemPrice = (random.nextDouble() * 100000 + 10000).roundToDouble();
      final itemTotal = quantity * itemPrice;
      totalAmount += itemTotal;

      details.add(
        DirectPurchaseDetail(
          item: Item(
            itemId: 'ITEM-${purchaseId}-${j.toString().padLeft(2, '0')}',
            itemName: 'Item ${purchaseId}-${j}',
            description: 'Deskripsi item ${purchaseId}-${j}',
            unit: ['PCS', 'KG', 'LITER', 'BOX'][random.nextInt(4)],
          ),
          quantity: quantity,
          itemPrice: itemPrice,
          itemTotalPrice: itemTotal,
        ),
      );
    }

    final purchase = DirectPurchase(
      directPurchaseId: purchaseId,
      purchaseStoreName: 'Toko ${status.capitalize()} ${purchaseId}',
      purchaseDate: DateTime.now()
          .subtract(Duration(days: random.nextInt(30)))
          .toIso8601String(),
      status: status,
      notes: 'Catatan untuk ${status} ${purchaseId}',
      totalDirPurch: totalAmount.toString(),
      isInterface: false,
      details: details,
      expense: Expense(
        expenseId: expense['id'] as String,
        expenseName: expense['name'] as String,
      ),
      approvedAmBy:
          status == 'approved_am' ||
              status == 'approved_scm' ||
              status == 'approved'
          ? 'User AM ${purchaseId}'
          : null,
      approvedAmAt:
          status == 'approved_am' ||
              status == 'approved_scm' ||
              status == 'approved'
          ? DateTime.now()
                .subtract(Duration(days: random.nextInt(7)))
                .toIso8601String()
          : null,
      approvedScmBy: status == 'approved_scm' || status == 'approved'
          ? 'User SCM ${purchaseId}'
          : null,
      approvedScmAt: status == 'approved_scm' || status == 'approved'
          ? DateTime.now()
                .subtract(Duration(days: random.nextInt(5)))
                .toIso8601String()
          : null,
      approvedAccBy: status == 'approved' ? 'User ACC ${purchaseId}' : null,
      approvedAccAt: status == 'approved'
          ? DateTime.now()
                .subtract(Duration(days: random.nextInt(3)))
                .toIso8601String()
          : null,
      rejectedById: status == 'reject' ? 'User Reject ${purchaseId}' : null,
      rejectedAt: status == 'reject'
          ? DateTime.now()
                .subtract(Duration(days: random.nextInt(2)))
                .toIso8601String()
          : null,
    );

    return DirectPurchaseResponse.success(
      message: 'Data berhasil dimuat',
      data: purchase,
    );
  }

  // Add direct purchase (dummy)
  static Future<DirectPurchaseResponse> addDirectPurchase({
    required String purchaseStoreName,
    required String expenseId,
    required List<DirectPurchaseDetailRequest> details,
    String? notes,
    dynamic attachmentFile,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      final newId = 'DP-2024-${_nextId.toString().padLeft(4, '0')}';
      _nextId++;

      double totalAmount = 0;
      final purchaseDetails = <DirectPurchaseDetail>[];

      for (var detail in details) {
        final itemTotal = detail.quantity * detail.itemPrice;
        totalAmount += itemTotal;

        purchaseDetails.add(
          DirectPurchaseDetail(
            item: Item(
              itemId: detail.itemId,
              itemName: 'Item ${detail.itemId}',
              description: 'Deskripsi item ${detail.itemId}',
              unit: 'PCS',
            ),
            quantity: detail.quantity,
            itemPrice: detail.itemPrice,
            itemTotalPrice: itemTotal,
          ),
        );
      }

      final newPurchase = DirectPurchase(
        directPurchaseId: newId,
        purchaseStoreName: purchaseStoreName,
        purchaseDate: DateTime.now().toIso8601String(),
        status: 'pending',
        notes: notes,
        totalDirPurch: totalAmount.toString(),
        isInterface: false,
        details: purchaseDetails,
        expense: Expense(
          expenseId: expenseId,
          expenseName: 'Expense ${expenseId}',
        ),
      );

      _dummyPurchases.add(newPurchase);

      return DirectPurchaseResponse.success(
        message: 'Direct purchase berhasil ditambahkan',
        data: newPurchase,
      );
    } catch (e) {
      return DirectPurchaseResponse.error(
        'Gagal menambahkan direct purchase: ${e.toString()}',
      );
    }
  }

  // Update direct purchase (dummy)
  static Future<DirectPurchaseResponse> updateDirectPurchase({
    required String id,
    required String purchaseStoreName,
    required String expenseId,
    required List<DirectPurchaseDetailRequest> details,
    String? notes,
    dynamic attachmentFile,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    try {
      final index = _dummyPurchases.indexWhere((p) => p.directPurchaseId == id);
      if (index == -1) {
        return DirectPurchaseResponse.error('Direct purchase tidak ditemukan');
      }

      double totalAmount = 0;
      final purchaseDetails = <DirectPurchaseDetail>[];

      for (var detail in details) {
        final itemTotal = detail.quantity * detail.itemPrice;
        totalAmount += itemTotal;

        purchaseDetails.add(
          DirectPurchaseDetail(
            item: Item(
              itemId: detail.itemId,
              itemName: 'Item ${detail.itemId}',
              description: 'Deskripsi item ${detail.itemId}',
              unit: 'PCS',
            ),
            quantity: detail.quantity,
            itemPrice: detail.itemPrice,
            itemTotalPrice: itemTotal,
          ),
        );
      }

      final updatedPurchase = DirectPurchase(
        directPurchaseId: id,
        purchaseStoreName: purchaseStoreName,
        purchaseDate: _dummyPurchases[index].purchaseDate,
        status: _dummyPurchases[index].status,
        notes: notes,
        totalDirPurch: totalAmount.toString(),
        isInterface: false,
        details: purchaseDetails,
        expense: Expense(
          expenseId: expenseId,
          expenseName: 'Expense ${expenseId}',
        ),
        approvedAmBy: _dummyPurchases[index].approvedAmBy,
        approvedAmAt: _dummyPurchases[index].approvedAmAt,
        approvedScmBy: _dummyPurchases[index].approvedScmBy,
        approvedScmAt: _dummyPurchases[index].approvedScmAt,
        approvedAccBy: _dummyPurchases[index].approvedAccBy,
        approvedAccAt: _dummyPurchases[index].approvedAccAt,
        rejectedById: _dummyPurchases[index].rejectedById,
        rejectedAt: _dummyPurchases[index].rejectedAt,
      );

      _dummyPurchases[index] = updatedPurchase;

      return DirectPurchaseResponse.success(
        message: 'Direct purchase berhasil diperbarui',
        data: updatedPurchase,
      );
    } catch (e) {
      return DirectPurchaseResponse.error(
        'Gagal memperbarui direct purchase: ${e.toString()}',
      );
    }
  }

  // Approve direct purchase (dummy)
  static Future<DirectPurchaseResponse> approveDirectPurchase({
    required String id,
    required String approvalType, // 'am', 'scm', 'acc'
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final index = _dummyPurchases.indexWhere((p) => p.directPurchaseId == id);
      if (index == -1) {
        return DirectPurchaseResponse.error('Direct purchase tidak ditemukan');
      }

      final currentPurchase = _dummyPurchases[index];
      String newStatus = currentPurchase.status;
      String? approvedAmBy = currentPurchase.approvedAmBy;
      String? approvedAmAt = currentPurchase.approvedAmAt;
      String? approvedScmBy = currentPurchase.approvedScmBy;
      String? approvedScmAt = currentPurchase.approvedScmAt;
      String? approvedAccBy = currentPurchase.approvedAccBy;
      String? approvedAccAt = currentPurchase.approvedAccAt;

      switch (approvalType) {
        case 'am':
          if (currentPurchase.status == 'pending') {
            newStatus = 'approved_am';
            approvedAmBy = 'User AM';
            approvedAmAt = DateTime.now().toIso8601String();
          }
          break;
        case 'scm':
          if (currentPurchase.status == 'approved_am') {
            newStatus = 'approved_scm';
            approvedScmBy = 'User SCM';
            approvedScmAt = DateTime.now().toIso8601String();
          }
          break;
        case 'acc':
          if (currentPurchase.status == 'approved_scm') {
            newStatus = 'approved';
            approvedAccBy = 'User ACC';
            approvedAccAt = DateTime.now().toIso8601String();
          }
          break;
      }

      final updatedPurchase = DirectPurchase(
        directPurchaseId: currentPurchase.directPurchaseId,
        purchaseStoreName: currentPurchase.purchaseStoreName,
        purchaseDate: currentPurchase.purchaseDate,
        status: newStatus,
        notes: currentPurchase.notes,
        totalDirPurch: currentPurchase.totalDirPurch,
        isInterface: currentPurchase.isInterface,
        details: currentPurchase.details,
        expense: currentPurchase.expense,
        approvedAmBy: approvedAmBy,
        approvedAmAt: approvedAmAt,
        approvedScmBy: approvedScmBy,
        approvedScmAt: approvedScmAt,
        approvedAccBy: approvedAccBy,
        approvedAccAt: approvedAccAt,
        rejectedById: currentPurchase.rejectedById,
        rejectedAt: currentPurchase.rejectedAt,
      );

      _dummyPurchases[index] = updatedPurchase;

      return DirectPurchaseResponse.success(
        message: 'Direct purchase berhasil disetujui',
        data: updatedPurchase,
      );
    } catch (e) {
      return DirectPurchaseResponse.error(
        'Gagal menyetujui direct purchase: ${e.toString()}',
      );
    }
  }

  // Reject direct purchase (dummy)
  static Future<DirectPurchaseResponse> rejectDirectPurchase({
    required String id,
    String? reason,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final index = _dummyPurchases.indexWhere((p) => p.directPurchaseId == id);
      if (index == -1) {
        return DirectPurchaseResponse.error('Direct purchase tidak ditemukan');
      }

      final currentPurchase = _dummyPurchases[index];
      final updatedPurchase = DirectPurchase(
        directPurchaseId: currentPurchase.directPurchaseId,
        purchaseStoreName: currentPurchase.purchaseStoreName,
        purchaseDate: currentPurchase.purchaseDate,
        status: 'reject',
        notes: reason ?? currentPurchase.notes,
        totalDirPurch: currentPurchase.totalDirPurch,
        isInterface: currentPurchase.isInterface,
        details: currentPurchase.details,
        expense: currentPurchase.expense,
        approvedAmBy: currentPurchase.approvedAmBy,
        approvedAmAt: currentPurchase.approvedAmAt,
        approvedScmBy: currentPurchase.approvedScmBy,
        approvedScmAt: currentPurchase.approvedScmAt,
        approvedAccBy: currentPurchase.approvedAccBy,
        approvedAccAt: currentPurchase.approvedAccAt,
        rejectedById: 'User Reject',
        rejectedAt: DateTime.now().toIso8601String(),
      );

      _dummyPurchases[index] = updatedPurchase;

      return DirectPurchaseResponse.success(
        message: 'Direct purchase berhasil ditolak',
        data: updatedPurchase,
      );
    } catch (e) {
      return DirectPurchaseResponse.error(
        'Gagal menolak direct purchase: ${e.toString()}',
      );
    }
  }

  // Delete direct purchase (dummy)
  static Future<DirectPurchaseResponse> deleteDirectPurchase(String id) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 600));

    try {
      final index = _dummyPurchases.indexWhere((p) => p.directPurchaseId == id);
      if (index == -1) {
        return DirectPurchaseResponse.error('Direct purchase tidak ditemukan');
      }

      _dummyPurchases.removeAt(index);

      return DirectPurchaseResponse.success(
        message: 'Direct purchase berhasil dihapus',
      );
    } catch (e) {
      return DirectPurchaseResponse.error(
        'Gagal menghapus direct purchase: ${e.toString()}',
      );
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
