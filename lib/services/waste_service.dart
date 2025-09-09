import '../../models/waste.dart';

class WasteService {
  // Data dummy untuk Waste
  static List<Waste> getDummyWasteData() {
    return [
      Waste(
        id: 1,
        wasteNumber: 'WS-2024-001',
        wasteDate: '2024-01-15',
        outletName: 'Outlet Jakarta Pusat',
        status: 'pending',
        totalItems: 3,
        totalAmount: '1,500,000',
        wasteType: 'Damaged Goods',
        notes: 'Barang rusak karena kecelakaan transportasi',
        createdBy: 'John Doe',
        approvedBy: null,
        createdAt: '2024-01-15 09:30:00',
        updatedAt: '2024-01-15 09:30:00',
        items: [
          WasteItem(
            id: 1,
            wasteId: 1,
            itemCode: 'ITM-001',
            itemName: 'Laptop Asus ROG',
            quantity: 1,
            unit: 'Unit',
            unitPrice: '15,000,000',
            total: '15,000,000',
            reason: 'Layar pecah akibat benturan',
            disposalMethod: 'Recycle',
          ),
          WasteItem(
            id: 2,
            wasteId: 1,
            itemCode: 'ITM-002',
            itemName: 'Mouse Gaming',
            quantity: 2,
            unit: 'Pcs',
            unitPrice: '500,000',
            total: '1,000,000',
            reason: 'Kabel terputus',
            disposalMethod: 'Dispose',
          ),
        ],
      ),
      Waste(
        id: 2,
        wasteNumber: 'WS-2024-002',
        wasteDate: '2024-01-16',
        outletName: 'Outlet Bandung',
        status: 'approved',
        totalItems: 2,
        totalAmount: '800,000',
        wasteType: 'Expired Goods',
        notes: 'Barang kadaluarsa yang tidak dapat dijual',
        createdBy: 'Jane Smith',
        approvedBy: 'Manager Bandung',
        createdAt: '2024-01-16 10:15:00',
        updatedAt: '2024-01-16 14:30:00',
        items: [
          WasteItem(
            id: 3,
            wasteId: 2,
            itemCode: 'ITM-003',
            itemName: 'Keyboard Mechanical',
            quantity: 1,
            unit: 'Pcs',
            unitPrice: '1,200,000',
            total: '1,200,000',
            reason: 'Kadaluarsa',
            disposalMethod: 'Dispose',
          ),
          WasteItem(
            id: 4,
            wasteId: 2,
            itemCode: 'ITM-004',
            itemName: 'Monitor 24 inch',
            quantity: 1,
            unit: 'Unit',
            unitPrice: '2,500,000',
            total: '2,500,000',
            reason: 'Kadaluarsa',
            disposalMethod: 'Recycle',
          ),
        ],
      ),
      Waste(
        id: 3,
        wasteNumber: 'WS-2024-003',
        wasteDate: '2024-01-17',
        outletName: 'Outlet Surabaya',
        status: 'draft',
        totalItems: 4,
        totalAmount: '2,200,000',
        wasteType: 'Defective Products',
        notes: 'Produk cacat dari pabrik',
        createdBy: 'Ahmad Rahman',
        approvedBy: null,
        createdAt: '2024-01-17 08:45:00',
        updatedAt: '2024-01-17 08:45:00',
        items: [
          WasteItem(
            id: 5,
            wasteId: 3,
            itemCode: 'ITM-005',
            itemName: 'Printer Laser',
            quantity: 1,
            unit: 'Unit',
            unitPrice: '3,500,000',
            total: '3,500,000',
            reason: 'Cacat produksi',
            disposalMethod: 'Return to Supplier',
          ),
          WasteItem(
            id: 6,
            wasteId: 3,
            itemCode: 'ITM-006',
            itemName: 'Scanner Document',
            quantity: 1,
            unit: 'Unit',
            unitPrice: '1,800,000',
            total: '1,800,000',
            reason: 'Cacat produksi',
            disposalMethod: 'Return to Supplier',
          ),
          WasteItem(
            id: 7,
            wasteId: 3,
            itemCode: 'ITM-007',
            itemName: 'UPS 1000VA',
            quantity: 2,
            unit: 'Unit',
            unitPrice: '1,200,000',
            total: '2,400,000',
            reason: 'Cacat produksi',
            disposalMethod: 'Return to Supplier',
          ),
        ],
      ),
      Waste(
        id: 4,
        wasteNumber: 'WS-2024-004',
        wasteDate: '2024-01-18',
        outletName: 'Outlet Medan',
        status: 'rejected',
        totalItems: 2,
        totalAmount: '1,500,000',
        wasteType: 'Damaged Goods',
        notes: 'Permintaan ditolak karena alasan tidak jelas',
        createdBy: 'Siti Aminah',
        approvedBy: 'Manager Medan',
        createdAt: '2024-01-18 11:20:00',
        updatedAt: '2024-01-18 16:45:00',
        items: [
          WasteItem(
            id: 8,
            wasteId: 4,
            itemCode: 'ITM-008',
            itemName: 'Tablet Samsung',
            quantity: 1,
            unit: 'Unit',
            unitPrice: '4,500,000',
            total: '4,500,000',
            reason: 'Layar retak',
            disposalMethod: 'Recycle',
          ),
          WasteItem(
            id: 9,
            wasteId: 4,
            itemCode: 'ITM-009',
            itemName: 'Headphone Wireless',
            quantity: 1,
            unit: 'Pcs',
            unitPrice: '800,000',
            total: '800,000',
            reason: 'Tidak berfungsi',
            disposalMethod: 'Dispose',
          ),
        ],
      ),
      Waste(
        id: 5,
        wasteNumber: 'WS-2024-005',
        wasteDate: '2024-01-19',
        outletName: 'Outlet Semarang',
        status: 'completed',
        totalItems: 6,
        totalAmount: '3,500,000',
        wasteType: 'Expired Goods',
        notes: 'Proses waste telah selesai',
        createdBy: 'Budi Santoso',
        approvedBy: 'Manager Semarang',
        createdAt: '2024-01-19 09:00:00',
        updatedAt: '2024-01-19 15:30:00',
        items: [
          WasteItem(
            id: 10,
            wasteId: 5,
            itemCode: 'ITM-010',
            itemName: 'Webcam HD',
            quantity: 3,
            unit: 'Pcs',
            unitPrice: '350,000',
            total: '1,050,000',
            reason: 'Kadaluarsa',
            disposalMethod: 'Dispose',
          ),
          WasteItem(
            id: 11,
            wasteId: 5,
            itemCode: 'ITM-011',
            itemName: 'Microphone USB',
            quantity: 2,
            unit: 'Pcs',
            unitPrice: '400,000',
            total: '800,000',
            reason: 'Kadaluarsa',
            disposalMethod: 'Dispose',
          ),
          WasteItem(
            id: 12,
            wasteId: 5,
            itemCode: 'ITM-012',
            itemName: 'Speaker Bluetooth',
            quantity: 1,
            unit: 'Pcs',
            unitPrice: '800,000',
            total: '800,000',
            reason: 'Kadaluarsa',
            disposalMethod: 'Recycle',
          ),
        ],
      ),
    ];
  }

  // Method untuk mendapatkan data Waste (menggunakan dummy data)
  static Future<List<Waste>> getWasteData() async {
    // Simulasi delay network
    await Future.delayed(const Duration(milliseconds: 500));
    return getDummyWasteData();
  }

  // Method untuk mendapatkan detail waste berdasarkan ID
  static Future<Waste?> getWasteDetail(int wasteId) async {
    // Simulasi delay network
    await Future.delayed(const Duration(milliseconds: 300));

    final data = getDummyWasteData();
    try {
      return data.firstWhere((waste) => waste.id == wasteId);
    } catch (e) {
      return null;
    }
  }

  // Method untuk update status waste (simulasi)
  static Future<bool> updateWasteStatus(int wasteId, String newStatus) async {
    // Simulasi delay network
    await Future.delayed(const Duration(seconds: 2));

    // Simulasi success response
    return true;
  }

  // Method untuk update status (untuk kompatibilitas dengan waste_detail.dart)
  static Future<Map<String, dynamic>> updateStatus({
    required int id,
    required String status,
    String? remarks,
  }) async {
    // Simulasi delay network
    await Future.delayed(const Duration(seconds: 2));

    // Simulasi success response
    final data = getDummyWasteData().firstWhere((waste) => waste.id == id);
    final updatedData = Waste(
      id: data.id,
      wasteNumber: data.wasteNumber,
      wasteDate: data.wasteDate,
      outletName: data.outletName,
      status: status,
      totalItems: data.totalItems,
      totalAmount: data.totalAmount,
      wasteType: data.wasteType,
      notes: data.notes,
      createdBy: data.createdBy,
      approvedBy: data.approvedBy,
      createdAt: data.createdAt,
      updatedAt: DateTime.now().toString(),
      items: data.items,
    );

    return {
      'success': true,
      'data': updatedData.toJson(),
      'message': 'Status updated successfully',
    };
  }

  // Method untuk revision
  static Future<Map<String, dynamic>> revision({
    required int id,
    required String remarks,
  }) async {
    // Simulasi delay network
    await Future.delayed(const Duration(seconds: 2));

    // Simulasi success response
    return {'success': true, 'message': 'Waste moved to revision successfully'};
  }

  // Method untuk force delete
  static Future<Map<String, dynamic>> forceDelete(int wasteId) async {
    // Simulasi delay network
    await Future.delayed(const Duration(seconds: 2));

    // Simulasi success response
    return {'success': true, 'message': 'Waste deleted successfully'};
  }

  // Create waste (simulasi)
  static Future<Map<String, dynamic>> createWaste({
    required Map<String, dynamic> payload,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'success': true,
      'message': 'Waste created successfully',
      'data': payload,
    };
  }

  // Update waste (simulasi)
  static Future<Map<String, dynamic>> updateWaste({
    required int id,
    required Map<String, dynamic> payload,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'success': true,
      'message': 'Waste updated successfully',
      'data': {'id': id, ...payload},
    };
  }

  // Method untuk mendapatkan data berdasarkan status
  static Future<List<Waste>> getWasteByStatus(String status) async {
    // Simulasi delay network
    await Future.delayed(const Duration(milliseconds: 400));

    final allData = getDummyWasteData();
    if (status.toLowerCase() == 'all') {
      return allData;
    }

    return allData
        .where((waste) => waste.status.toLowerCase() == status.toLowerCase())
        .toList();
  }

  // Method untuk mencari waste berdasarkan keyword
  static Future<List<Waste>> searchWaste(String keyword) async {
    // Simulasi delay network
    await Future.delayed(const Duration(milliseconds: 300));

    final allData = getDummyWasteData();
    if (keyword.isEmpty) {
      return allData;
    }

    return allData
        .where(
          (waste) =>
              waste.wasteNumber.toLowerCase().contains(keyword.toLowerCase()) ||
              waste.outletName.toLowerCase().contains(keyword.toLowerCase()) ||
              waste.wasteType.toLowerCase().contains(keyword.toLowerCase()),
        )
        .toList();
  }
}
