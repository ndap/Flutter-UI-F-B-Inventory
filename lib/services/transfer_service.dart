import '../../models/transfer.dart';

class TransferService {
  static List<Transfer> getDummyTransferInData() {
    return [
      Transfer(
        id: 1,
        transferNumber: 'TR-IN-2024-001',
        transferDate: '2024-01-15',
        fromOutlet: 'Outlet Jakarta Pusat',
        toOutlet: 'Outlet Jakarta Selatan',
        status: 'pending',
        totalItems: 3,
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
        totalItems: 2,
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
        totalItems: 3,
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
    ];
  }

  static List<Transfer> getDummyTransferOutData() {
    return [
      Transfer(
        id: 101,
        transferNumber: 'TR-OUT-2024-001',
        transferDate: '2024-01-15',
        fromOutlet: 'Outlet Jakarta Selatan',
        toOutlet: 'Outlet Jakarta Pusat',
        status: 'pending',
        totalItems: 2,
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
    ];
  }

  static Future<List<Transfer>> getTransferInData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return getDummyTransferInData();
  }

  static Future<List<Transfer>> getTransferOutData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return getDummyTransferOutData();
  }

  static Future<bool> updateTransferStatus(
    int transferId,
    String newStatus,
  ) async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  static Future<Transfer?> getTransferById(
    int transferId,
    bool isTransferIn,
  ) async {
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
