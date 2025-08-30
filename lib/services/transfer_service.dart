import '../../models/transfer.dart';

class TransferService {
  // Data dummy untuk Transfer In
  static List<Transfer> getDummyTransferInData() {
    return [
      Transfer(
        id: 1,
        transferNumber: 'TR-IN-2024-001',
        transferDate: '2024-01-15',
        fromOutlet: 'Outlet Jakarta Pusat',
        toOutlet: 'Outlet Jakarta Selatan',
        status: 'pending',
        totalItems: 5,
        totalAmount: '2,500,000',
        notes: 'Transfer stok untuk persiapan event tahun baru',
        createdBy: 'John Doe',
        approvedBy: null,
        createdAt: '2024-01-15 09:30:00',
        updatedAt: '2024-01-15 09:30:00',
        items: [
          TransferItem(
            id: 1,
            transferId: 1,
            itemCode: 'ITM-001',
            itemName: 'Laptop Asus ROG',
            quantity: 2,
            unit: 'Unit',
            unitPrice: '15,000,000',
            total: '30,000,000',
          ),
          TransferItem(
            id: 2,
            transferId: 1,
            itemCode: 'ITM-002',
            itemName: 'Mouse Gaming',
            quantity: 10,
            unit: 'Pcs',
            unitPrice: '500,000',
            total: '5,000,000',
          ),
          TransferItem(
            id: 3,
            transferId: 1,
            itemCode: 'ITM-003',
            itemName: 'Keyboard Mechanical',
            quantity: 5,
            unit: 'Pcs',
            unitPrice: '1,200,000',
            total: '6,000,000',
          ),
        ],
      ),
      Transfer(
        id: 2,
        transferNumber: 'TR-IN-2024-002',
        transferDate: '2024-01-16',
        fromOutlet: 'Outlet Bandung',
        toOutlet: 'Outlet Jakarta Barat',
        status: 'approved',
        totalItems: 3,
        totalAmount: '1,800,000',
        notes: 'Transfer stok untuk kebutuhan operasional',
        createdBy: 'Jane Smith',
        approvedBy: 'Manager Bandung',
        createdAt: '2024-01-16 10:15:00',
        updatedAt: '2024-01-16 14:30:00',
        items: [
          TransferItem(
            id: 4,
            transferId: 2,
            itemCode: 'ITM-004',
            itemName: 'Monitor 24 inch',
            quantity: 3,
            unit: 'Unit',
            unitPrice: '2,500,000',
            total: '7,500,000',
          ),
          TransferItem(
            id: 5,
            transferId: 2,
            itemCode: 'ITM-005',
            itemName: 'Headphone Wireless',
            quantity: 6,
            unit: 'Pcs',
            unitPrice: '800,000',
            total: '4,800,000',
          ),
        ],
      ),
      Transfer(
        id: 3,
        transferNumber: 'TR-IN-2024-003',
        transferDate: '2024-01-17',
        fromOutlet: 'Outlet Surabaya',
        toOutlet: 'Outlet Malang',
        status: 'draft',
        totalItems: 4,
        totalAmount: '3,200,000',
        notes: 'Transfer stok untuk pembukaan outlet baru',
        createdBy: 'Ahmad Rahman',
        approvedBy: null,
        createdAt: '2024-01-17 08:45:00',
        updatedAt: '2024-01-17 08:45:00',
        items: [
          TransferItem(
            id: 6,
            transferId: 3,
            itemCode: 'ITM-006',
            itemName: 'Printer Laser',
            quantity: 2,
            unit: 'Unit',
            unitPrice: '3,500,000',
            total: '7,000,000',
          ),
          TransferItem(
            id: 7,
            transferId: 3,
            itemCode: 'ITM-007',
            itemName: 'Scanner Document',
            quantity: 1,
            unit: 'Unit',
            unitPrice: '1,800,000',
            total: '1,800,000',
          ),
          TransferItem(
            id: 8,
            transferId: 3,
            itemCode: 'ITM-008',
            itemName: 'UPS 1000VA',
            quantity: 3,
            unit: 'Unit',
            unitPrice: '1,200,000',
            total: '3,600,000',
          ),
        ],
      ),
      Transfer(
        id: 4,
        transferNumber: 'TR-IN-2024-004',
        transferDate: '2024-01-18',
        fromOutlet: 'Outlet Medan',
        toOutlet: 'Outlet Palembang',
        status: 'rejected',
        totalItems: 2,
        totalAmount: '1,500,000',
        notes: 'Transfer stok ditolak karena stok tidak mencukupi',
        createdBy: 'Siti Aminah',
        approvedBy: 'Manager Medan',
        createdAt: '2024-01-18 11:20:00',
        updatedAt: '2024-01-18 16:45:00',
        items: [
          TransferItem(
            id: 9,
            transferId: 4,
            itemCode: 'ITM-009',
            itemName: 'Tablet Samsung',
            quantity: 2,
            unit: 'Unit',
            unitPrice: '4,500,000',
            total: '9,000,000',
          ),
        ],
      ),
      Transfer(
        id: 5,
        transferNumber: 'TR-IN-2024-005',
        transferDate: '2024-01-19',
        fromOutlet: 'Outlet Semarang',
        toOutlet: 'Outlet Yogyakarta',
        status: 'received',
        totalItems: 6,
        totalAmount: '4,500,000',
        notes: 'Transfer stok telah diterima dengan baik',
        createdBy: 'Budi Santoso',
        approvedBy: 'Manager Semarang',
        createdAt: '2024-01-19 09:00:00',
        updatedAt: '2024-01-19 15:30:00',
        items: [
          TransferItem(
            id: 10,
            transferId: 5,
            itemCode: 'ITM-010',
            itemName: 'Webcam HD',
            quantity: 8,
            unit: 'Pcs',
            unitPrice: '350,000',
            total: '2,800,000',
          ),
          TransferItem(
            id: 11,
            transferId: 5,
            itemCode: 'ITM-011',
            itemName: 'Microphone USB',
            quantity: 5,
            unit: 'Pcs',
            unitPrice: '400,000',
            total: '2,000,000',
          ),
          TransferItem(
            id: 12,
            transferId: 5,
            itemCode: 'ITM-012',
            itemName: 'Speaker Bluetooth',
            quantity: 3,
            unit: 'Pcs',
            unitPrice: '800,000',
            total: '2,400,000',
          ),
        ],
      ),
    ];
  }

  // Data dummy untuk Transfer Out
  static List<Transfer> getDummyTransferOutData() {
    return [
      Transfer(
        id: 101,
        transferNumber: 'TR-OUT-2024-001',
        transferDate: '2024-01-15',
        fromOutlet: 'Outlet Jakarta Selatan',
        toOutlet: 'Outlet Jakarta Pusat',
        status: 'pending',
        totalItems: 3,
        totalAmount: '1,800,000',
        notes: 'Transfer stok untuk konsolidasi',
        createdBy: 'Sarah Johnson',
        approvedBy: null,
        createdAt: '2024-01-15 14:20:00',
        updatedAt: '2024-01-15 14:20:00',
        items: [
          TransferItem(
            id: 201,
            transferId: 101,
            itemCode: 'ITM-101',
            itemName: 'iPad Pro',
            quantity: 2,
            unit: 'Unit',
            unitPrice: '12,000,000',
            total: '24,000,000',
          ),
          TransferItem(
            id: 202,
            transferId: 101,
            itemCode: 'ITM-102',
            itemName: 'Apple Pencil',
            quantity: 4,
            unit: 'Pcs',
            unitPrice: '1,500,000',
            total: '6,000,000',
          ),
        ],
      ),
      Transfer(
        id: 102,
        transferNumber: 'TR-OUT-2024-002',
        transferDate: '2024-01-16',
        fromOutlet: 'Outlet Jakarta Barat',
        toOutlet: 'Outlet Bandung',
        status: 'approved',
        totalItems: 4,
        totalAmount: '2,200,000',
        notes: 'Transfer stok untuk event gaming',
        createdBy: 'Michael Chen',
        approvedBy: 'Manager Jakarta Barat',
        createdAt: '2024-01-16 10:30:00',
        updatedAt: '2024-01-16 13:45:00',
        items: [
          TransferItem(
            id: 203,
            transferId: 102,
            itemCode: 'ITM-103',
            itemName: 'Gaming Chair',
            quantity: 2,
            unit: 'Unit',
            unitPrice: '2,500,000',
            total: '5,000,000',
          ),
          TransferItem(
            id: 204,
            transferId: 102,
            itemCode: 'ITM-104',
            itemName: 'Gaming Mouse Pad',
            quantity: 10,
            unit: 'Pcs',
            unitPrice: '200,000',
            total: '2,000,000',
          ),
        ],
      ),
    ];
  }

  // Method untuk mendapatkan data Transfer In (menggunakan dummy data)
  static Future<List<Transfer>> getTransferInData() async {
    // Simulasi delay network
    await Future.delayed(const Duration(milliseconds: 500));
    return getDummyTransferInData();
  }

  // Method untuk mendapatkan data Transfer Out (menggunakan dummy data)
  static Future<List<Transfer>> getTransferOutData() async {
    // Simulasi delay network
    await Future.delayed(const Duration(milliseconds: 500));
    return getDummyTransferOutData();
  }

  // Method untuk update status transfer (simulasi)
  static Future<bool> updateTransferStatus(
    int transferId,
    String newStatus,
  ) async {
    // Simulasi delay network
    await Future.delayed(const Duration(seconds: 2));

    // Simulasi success response
    return true;
  }

  // Method untuk mendapatkan detail transfer berdasarkan ID
  static Future<Transfer?> getTransferById(
    int transferId,
    bool isTransferIn,
  ) async {
    // Simulasi delay network
    await Future.delayed(const Duration(milliseconds: 300));

    final data = isTransferIn
        ? getDummyTransferInData()
        : getDummyTransferOutData();
    try {
      return data.firstWhere((transfer) => transfer.id == transferId);
    } catch (e) {
      return null;
    }
  }
}
