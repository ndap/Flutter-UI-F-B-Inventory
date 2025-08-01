import 'package:flutter/material.dart';
import 'lib/services/grpo_service.dart';
import 'lib/models/grpo.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GRPO Data Test',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: GRPOTestPage(),
    );
  }
}

class GRPOTestPage extends StatefulWidget {
  @override
  _GRPOTestPageState createState() => _GRPOTestPageState();
}

class _GRPOTestPageState extends State<GRPOTestPage> {
  List<PurchaseOrder>? _purchaseOrders;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await PurchaseOrderService.fetchPendingPO();
      setState(() {
        _purchaseOrders = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('GRPO Data Test')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text('Error: $_error'))
          : _purchaseOrders == null || _purchaseOrders!.isEmpty
          ? Center(child: Text('Tidak ada data'))
          : ListView.builder(
              itemCount: _purchaseOrders!.length,
              itemBuilder: (context, index) {
                final po = _purchaseOrders![index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(po.noPo),
                    subtitle: Text('${po.supplier} - ${po.status}'),
                    trailing: Chip(
                      label: Text(po.status.toUpperCase()),
                      backgroundColor: _getStatusColor(po.status),
                    ),
                    onTap: () {
                      _showDetails(po);
                    },
                  ),
                );
              },
            ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'shipping':
        return Colors.yellow;
      case 'received':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showDetails(PurchaseOrder po) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(po.noPo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Supplier: ${po.supplier}'),
            Text('Status: ${po.status}'),
            Text('Date: ${po.date}'),
            SizedBox(height: 16),
            Text('Items (${po.items.length}):'),
            ...po.items.map(
              (item) => Padding(
                padding: EdgeInsets.only(left: 16, top: 4),
                child: Text('• ${item.itemName} (${item.qty} ${item.unit})'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
