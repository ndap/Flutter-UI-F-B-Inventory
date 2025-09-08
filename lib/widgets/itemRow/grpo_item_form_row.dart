import 'package:flutter/material.dart';
import '../../services/masterDataService/item_service.dart';
import '../../services/masterDataService/uom_service.dart';
import '../../models/item.dart';
import 'direct_purchase_item_form_row.dart';

class GRPOItemFormRow extends StatelessWidget {
  final int index;
  final Map<String, dynamic> item;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final Function(String?) onUnitChanged;
  final Function(String) onItemNameChanged;
  final Function(String) onQtyChanged;

  const GRPOItemFormRow({
    super.key,
    required this.index,
    required this.item,
    this.onDelete,
    this.showDeleteButton = true,
    required this.onUnitChanged,
    required this.onItemNameChanged,
    required this.onQtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: ItemIdDropdownField(
              initialId: (item['itemId'] ?? '').toString(),
              onSelected: (ItemModel selected) {
                item['itemId'] = selected.itemId;
                item['itemName'] = selected.itemName;
                item['uomId'] = selected.uomId;
                Future(() async {
                  String? uomName = selected.uomName;
                  final selUomId = selected.uomId ?? item['uomId']?.toString();
                  if ((uomName == null || uomName.isEmpty) &&
                      selUomId != null &&
                      selUomId.isNotEmpty) {
                    final res = await UomService.getUomById(selUomId);
                    if (res['success'] == true && res['data'] != null) {
                      try {
                        uomName = res['data'].uomName?.toString();
                      } catch (_) {}
                    }
                  }
                  final effectiveUom = uomName ?? item['unit'] ?? 'PCS';
                  item['unit'] = effectiveUom;
                  onUnitChanged(effectiveUom);
                });
                onItemNameChanged(selected.itemName);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ItemDropdownField(
              initialId: (item['itemId'] ?? '').toString(),
              initialLabel: item['itemName']?.toString() ?? '',
              onSelected: (ItemModel selected) {
                item['itemId'] = selected.itemId;
                item['itemName'] = selected.itemName;
                item['uomId'] = selected.uomId;
                Future(() async {
                  String? uomName = selected.uomName;
                  final selUomId = selected.uomId ?? item['uomId']?.toString();
                  if ((uomName == null || uomName.isEmpty) &&
                      selUomId != null &&
                      selUomId.isNotEmpty) {
                    final res = await UomService.getUomById(selUomId);
                    if (res['success'] == true && res['data'] != null) {
                      try {
                        uomName = res['data'].uomName?.toString();
                      } catch (_) {}
                    }
                  }
                  final effectiveUom = uomName ?? item['unit'] ?? 'PCS';
                  item['unit'] = effectiveUom;
                  onUnitChanged(effectiveUom);
                });
                onItemNameChanged(selected.itemName);
              },
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            flex: 1,
            child: TextFormField(
              initialValue: item['qty']?.toString() ?? '',
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '0',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              onChanged: onQtyChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: TextFormField(
              key: ValueKey(item['unit']?.toString() ?? ''),
              enabled: false,
              initialValue: (item['unit'] ?? 'PCS').toString(),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          if (showDeleteButton && onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: Colors.red[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}

// Widget untuk header table GRPO items
class GRPOItemFormHeader extends StatelessWidget {
  const GRPOItemFormHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Item ID',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Item Name',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),

          Expanded(
            flex: 1,
            child: Text('Qty', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 2,
            child: Text('UoM', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          SizedBox(width: 48),
        ],
      ),
    );
  }
}

class ItemIdDropdownField extends StatefulWidget {
  final String? initialId;
  final ValueChanged<ItemModel> onSelected;

  const ItemIdDropdownField({
    super.key,
    this.initialId,
    required this.onSelected,
  });

  @override
  State<ItemIdDropdownField> createState() => _ItemIdDropdownFieldState();
}

class _ItemIdDropdownFieldState extends State<ItemIdDropdownField> {
  List<ItemModel> _options = [];
  String? _selectedId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialId;
    _loadInitial();
  }

  @override
  void didUpdateWidget(covariant ItemIdDropdownField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialId != oldWidget.initialId) {
      _selectedId = widget.initialId;
      setState(() {});
    }
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await ItemService.getItems(perPage: 50);
    if (!mounted) return;
    if (res['success'] == true) {
      final list = (res['data'] as List<ItemModel>);
      setState(() {
        _options = list;
        _loading = false;
      });
    } else {
      setState(() {
        _error = res['message']?.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        height: 40,
        alignment: Alignment.centerLeft,
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Text('Memuat item...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gagal memuat item: $_error',
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _loadInitial,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Coba lagi'),
          ),
        ],
      );
    }

    final List<DropdownMenuItem<String?>> items = _options
        .map(
          (e) => DropdownMenuItem<String?>(
            value: e.itemId,
            child: Text(
              e.itemId,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
        )
        .toList();

    items.insert(
      0,
      const DropdownMenuItem<String?>(value: null, child: Text('Pilih ID...')),
    );

    final availableIds = _options.map((e) => e.itemId).toSet();
    final effectiveValue =
        (_selectedId != null &&
            _selectedId!.isNotEmpty &&
            availableIds.contains(_selectedId))
        ? _selectedId
        : null;

    return DropdownButtonFormField<String?>(
      value: effectiveValue,
      items: items,
      isExpanded: true,
      onChanged: (val) {
        setState(() => _selectedId = val);
        final found = _options.firstWhere(
          (x) => x.itemId == val,
          orElse: () => ItemModel(itemId: val ?? '', itemName: ''),
        );
        widget.onSelected(found);
      },
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
    );
  }
}

// Widget untuk section GRPO items dengan title dan add button
class GRPOItemFormSection extends StatelessWidget {
  final String title;
  final VoidCallback onAddItem;
  final List<Widget> children;

  const GRPOItemFormSection({
    super.key,
    required this.title,
    required this.onAddItem,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 16),
        ...children,
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: onAddItem,
          icon: const Icon(Icons.add, color: Color(0xFF6B7280)),
          label: const Text(
            'Add Item',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
      ],
    );
  }
}
