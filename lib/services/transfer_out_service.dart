import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api.dart';
import 'authService/auth_service.dart';
import '../models/transfer.dart';

class TransferOutService {
  TransferOutService();

  Uri _url(String path, [Map<String, dynamic>? query]) {
    final uri = Uri.parse('${Api.baseUrl}/transfer-outs$path');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...query.map((k, v) => MapEntry(k, v?.toString() ?? '')),
      },
    );
  }

  static String _statusFromApi(Map<String, dynamic> json) {
    // Prefer explicit field if provided by resource
    final explicit = (json['status'] ?? json['approval_status'])?.toString();
    if (explicit != null && explicit.isNotEmpty) return explicit.toLowerCase();

    // Derive from approval columns if available
    final approved = json['approved_am_by_id'] ?? json['approved_by_id'];
    final rejected = json['rejected_by_id'];
    if (approved != null) return 'approved';
    if (rejected != null) return 'rejected';
    return 'pending';
  }

  static String _stringOf(dynamic v) => v?.toString() ?? '';

  static String _storeNameOf(dynamic storeJson) {
    if (storeJson is Map<String, dynamic>) {
      return _stringOf(storeJson['store_name']);
    }
    return _stringOf(storeJson);
  }

  static List<TransferItem> _itemsFromApi(dynamic list) {
    if (list is List) {
      return list.map<TransferItem>((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return TransferItem(
          id: m['transfer_out_detail_id'] ?? m['id'] ?? 0,
          transferId: m['transfer_out_id'] ?? m['transfer_id'] ?? 0,
          itemCode: _stringOf(m['item_code'] ?? m['item']?['item_code']),
          itemName: _stringOf(m['item_name'] ?? m['item']?['item_name']),
          quantity: int.tryParse(_stringOf(m['transfer_qty'] ?? m['quantity'])) ?? 0,
          unit: _stringOf(m['uom'] ?? m['item']?['uom'] ?? ''),
          unitPrice: _stringOf(m['unit_price'] ?? '0'),
          total: _stringOf(m['total'] ?? '0'),
        );
      }).toList();
    }
    return [];
  }

  static Transfer _mapTransferOutToUi(Map<String, dynamic> data) {
    final id = data['transfer_out_id'] ?? data['id'] ?? 0;
    final transferNumber = _stringOf(data['transfer_number'] ?? '');
    final transferDate = _stringOf(data['transfer_date']);
    final fromOutlet = _storeNameOf(data['source_location'] ?? data['sourceLocation']);
    final toOutlet = _storeNameOf(data['destination_location'] ?? data['destinationLocation']);
    final status = _statusFromApi(data);
    final notes = _stringOf(data['notes']);
    final createdBy = _stringOf(data['created_by']?['full_name'] ?? data['createdBy']?['full_name'] ?? data['created_by_name']);
    final approvedBy = data['approvedAreaManagerBy']?['full_name'] ?? data['approved_by_name'];
    final createdAt = _stringOf(data['created_at']);
    final updatedAt = _stringOf(data['updated_at']);
    final items = _itemsFromApi(data['transfer_out_detail'] ?? data['transferOutDetail']);

    return Transfer(
      id: id is int ? id : int.tryParse(id.toString()) ?? 0,
      transferNumber: transferNumber,
      transferDate: transferDate,
      fromOutlet: fromOutlet,
      toOutlet: toOutlet,
      status: status,
      totalItems: items.length,
      totalAmount: _stringOf(data['total_amount'] ?? '0'),
      notes: notes,
      createdBy: createdBy,
      approvedBy: approvedBy?.toString(),
      createdAt: createdAt,
      updatedAt: updatedAt,
      items: items,
    );
  }

  Future<PaginatedTransferOutResponse> getList({
    String? search,
    String? approvalStatus, // pending|approved|rejected
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int perPage = 15,
    int? page,
  }) async {
    final token = await AuthService.getValidToken();
    if (token == null) {
      throw Exception('No valid token');
    }
    final headers = {
      ...Api.getAuthHeaders(token),
      ...Api.getJsonHeaders(),
    };
    final query = <String, dynamic>{
      if (search != null && search.isNotEmpty) 'search': search,
      if (approvalStatus != null && approvalStatus.isNotEmpty)
        'approval_status': approvalStatus,
      'sort_by': sortBy,
      'sort_order': sortOrder,
      'per_page': perPage.toString(),
      if (page != null) 'page': page.toString(),
    };
    final res = await http.get(_url('/', query), headers: headers);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to load transfer out list: ${res.statusCode} ${res.body}');
    }
    final jsonMap = json.decode(res.body) as Map<String, dynamic>;
    final dataList = (jsonMap['data']?['data'] ?? jsonMap['data']) as dynamic;
    final List<Transfer> transfers = (dataList as List)
        .map((e) => _mapTransferOutToUi(Map<String, dynamic>.from(e as Map)))
        .toList();
    final pagination = jsonMap['pagination'] as Map<String, dynamic>?;
    return PaginatedTransferOutResponse(
      data: transfers,
      currentPage: pagination?['current_page'] ?? jsonMap['data']?['current_page'] ?? 1,
      lastPage: pagination?['last_page'] ?? jsonMap['data']?['last_page'] ?? 1,
      perPage: pagination?['per_page'] ?? jsonMap['data']?['per_page'] ?? perPage,
      total: pagination?['total'] ?? jsonMap['data']?['total'] ?? transfers.length,
    );
  }

  Future<Transfer> getDetail(String id) async {
    final response = await AuthService.makeAuthenticatedRequest('GET', '/transfer-outs/$id');
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to load detail: ${response.statusCode} ${response.body}');
    }
    final map = json.decode(response.body) as Map<String, dynamic>;
    final data = Map<String, dynamic>.from(map['data'] as Map);
    return _mapTransferOutToUi(data);
  }

  Future<Transfer> create({
    required String transferDate, // ISO or Y-m-d
    required int sourceLocationId,
    required int destinationLocationId,
    String? notes,
    required List<Map<String, dynamic>> details, // {item_id, transfer_qty}
  }) async {
    final payload = {
      'transfer_date': transferDate,
      'store_source_loc_id': sourceLocationId,
      'store_dest_loc_id': destinationLocationId,
      if (notes != null) 'notes': notes,
      'details': details,
    };
    final res = await AuthService.makeAuthenticatedRequest(
      'POST',
      '/transfer-outs/add',
      body: json.encode(payload),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to create transfer out: ${res.statusCode} ${res.body}');
    }
    final map = json.decode(res.body) as Map<String, dynamic>;
    final data = Map<String, dynamic>.from(map['data'] as Map);
    return _mapTransferOutToUi(data);
  }

  Future<Transfer> update({
    required String id,
    String? transferDate,
    int? sourceLocationId,
    int? destinationLocationId,
    String? notes,
    List<Map<String, dynamic>>? details,
  }) async {
    final payload = <String, dynamic>{
      if (transferDate != null) 'transfer_date': transferDate,
      if (sourceLocationId != null) 'store_source_loc_id': sourceLocationId,
      if (destinationLocationId != null) 'store_dest_loc_id': destinationLocationId,
      if (notes != null) 'notes': notes,
      if (details != null) 'details': details,
    };
    final res = await AuthService.makeAuthenticatedRequest(
      'PUT',
      '/transfer-outs/$id/update',
      body: json.encode(payload),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to update transfer out: ${res.statusCode} ${res.body}');
    }
    final map = json.decode(res.body) as Map<String, dynamic>;
    final data = Map<String, dynamic>.from(map['data'] as Map);
    return _mapTransferOutToUi(data);
  }

  Future<void> delete(String id) async {
    final res = await AuthService.makeAuthenticatedRequest('DELETE', '/transfer-outs/$id');
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to delete transfer out: ${res.statusCode} ${res.body}');
    }
  }

  Future<void> approveAreaManager(String id) async {
    final res = await AuthService.makeAuthenticatedRequest('PUT', '/transfer-outs/$id/approve-area-manager');
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to approve transfer out: ${res.statusCode} ${res.body}');
    }
  }

  Future<void> reject(String id) async {
    final res = await AuthService.makeAuthenticatedRequest('PUT', '/transfer-outs/$id/reject');
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to reject transfer out: ${res.statusCode} ${res.body}');
    }
  }
}

class PaginatedTransferOutResponse {
  final List<Transfer> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PaginatedTransferOutResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });
}


