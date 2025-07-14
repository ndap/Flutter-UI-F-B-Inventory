import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/grpo.dart';
import '../api.dart';
class PurchaseOrderService {
  final String baseUrl = Api.baseUrl;
  static Future<List<PurchaseOrder>> fetchPendingPO() async {
    final response = await http.get(Uri.parse('${Api.baseUrl}/purchase-orders'));
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data
          .map((json) => PurchaseOrder.fromJson(json))
          .where((po) => po.status == 'shipping' || po.status == 'received')
          .toList();
    } else {
      throw Exception('Failed to load PO');
    }
  }
}