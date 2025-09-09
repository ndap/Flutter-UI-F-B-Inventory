import 'package:flutter/material.dart';
import '../../services/masterDataService/item_service.dart';
import '../../services/masterDataService/uom_service.dart';
import '../../models/item.dart';
import 'direct_purchase_item_form_row.dart';

class MaterialRequestItemFormRow extends StatefulWidget {
  final int index;
  final Map<String, dynamic> item;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final Function(String?) onUnitChanged;
  final Function(String) onItemNameChanged;
  final Function(String) onQtyChanged;

  const MaterialRequestItemFormRow({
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
  State<MaterialRequestItemFormRow> createState() =>
      _MaterialRequestItemFormRowState();
}

class _MaterialRequestItemFormRowState
    extends State<MaterialRequestItemFormRow> {
  final GlobalKey<_UomDropdownFieldState> _uomDropdownKey =
      GlobalKey<_UomDropdownFieldState>();

  void _rejectSelection(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.orange),
    );
  }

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
          // Item ID dropdown (leftmost)
          Expanded(
            flex: 2,
            child: _ItemIdDropdownField(
              initialId: (widget.item['item_id'] ?? widget.item['itemId'] ?? '')
                  .toString(),
              onSelected: (ItemModel selected) async {
                // Validation: require UoM and Transaction Type
                if (!(selected.hasUomConfig && selected.hasTransactionType)) {
                  _rejectSelection(
                    context,
                    'Item ${selected.itemId} belum memiliki konfigurasi UoM dan Transaction Type',
                  );
                  // reset dependent fields
                  widget.item.remove('item_id');
                  widget.item.remove('itemId');
                  widget.item.remove('itemCode');
                  widget.item.remove('itemName');
                  widget.item.remove('uomId');
                  widget.item.remove('uom');
                  widget.onUnitChanged(null);
                  widget.onItemNameChanged('');
                  return;
                }

                widget.item['item_id'] = selected.itemId;
                widget.item['itemId'] = selected.itemId; // compatibility
                widget.item['itemCode'] =
                    selected.itemId; // compatibility for UI mapping
                widget.item['itemName'] = selected.itemName;
                widget.item['uomId'] = selected.uomId;

                // Refresh UoM dropdown options
                _uomDropdownKey.currentState?.refreshUomOptions();

                widget.onItemNameChanged(selected.itemName);
              },
            ),
          ),
          const SizedBox(width: 12),
          // Item Name dropdown (second)
          Expanded(
            flex: 2,
            child: _ItemNameDropdownField(
              initialId: (widget.item['item_id'] ?? widget.item['itemId'] ?? '')
                  .toString(),
              onSelected: (ItemModel selected) async {
                // Validation: require UoM and Transaction Type
                if (!(selected.hasUomConfig && selected.hasTransactionType)) {
                  _rejectSelection(
                    context,
                    'Item ${selected.itemId} belum memiliki konfigurasi UoM dan Transaction Type',
                  );
                  // reset dependent fields
                  widget.item.remove('item_id');
                  widget.item.remove('itemId');
                  widget.item.remove('itemCode');
                  widget.item.remove('itemName');
                  widget.item.remove('uomId');
                  widget.item.remove('uom');
                  widget.onUnitChanged(null);
                  widget.onItemNameChanged('');
                  return;
                }

                widget.item['itemCode'] = selected.itemId;
                widget.item['itemName'] = selected.itemName;
                widget.item['uomId'] = selected.uomId;

                // Refresh UoM dropdown options
                _uomDropdownKey.currentState?.refreshUomOptions();

                widget.onItemNameChanged(selected.itemName);
              },
            ),
          ),
          const SizedBox(width: 12),
          // Quantity field
          Expanded(
            flex: 1,
            child: TextFormField(
              initialValue: widget.item['qty'] is TextEditingController
                  ? widget.item['qty'].text
                  : widget.item['qty']?.toString() ?? '',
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
              onChanged: widget.onQtyChanged,
            ),
          ),
          const SizedBox(width: 12),
          // UoM dropdown field
          Expanded(
            flex: 2,
            child: UomDropdownField(
              key: _uomDropdownKey,
              item: widget.item,
              onUnitChanged: widget.onUnitChanged,
            ),
          ),
          const SizedBox(width: 12),
          // Delete button
          if (widget.showDeleteButton && widget.onDelete != null)
            IconButton(
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete, color: Colors.red, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: Colors.red[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            )
          else
            const SizedBox(width: 36),
        ],
      ),
    );
  }
}

class UomDropdownField extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function(String?) onUnitChanged;

  const UomDropdownField({
    super.key,
    required this.item,
    required this.onUnitChanged,
  });

  @override
  State<UomDropdownField> createState() => _UomDropdownFieldState();
}

class _UomDropdownFieldState extends State<UomDropdownField> {
  String? selectedUomId;
  String? selectedUomName;
  List<Map<String, String>> uomOptions = [];

  @override
  void initState() {
    super.initState();
    _loadUomOptions();
  }

  void _loadUomOptions() {
    final itemId = widget.item['itemId']?.toString();
    if (itemId != null && itemId.isNotEmpty) {
      _fetchItemUomConfigurations(itemId);
    } else {
      setState(() {
        uomOptions = [];
        selectedUomId = null;
        selectedUomName = null;
      });
    }
  }

  void refreshUomOptions() {
    _loadUomOptions();
  }

  Future<void> _fetchItemUomConfigurations(String itemId) async {
    try {
      final res = await ItemService.getItemById(itemId);
      if (res['success'] == true && res['data'] != null) {
        final item = res['data'] as ItemModel;
        final uomTypeTrans = item.uomTypeTrans ?? [];

        setState(() {
          uomOptions = uomTypeTrans
              .map(
                (config) => {
                  'uomId': config.uomId,
                  'uomName': config.uom?.uomName ?? 'Unknown UoM',
                },
              )
              .toList();

          if (uomOptions.isNotEmpty) {
            selectedUomId = uomOptions.first['uomId'];
            selectedUomName = uomOptions.first['uomName'];
            widget.onUnitChanged(selectedUomName);
          }
        });
      }
    } catch (e) {
      setState(() {
        uomOptions = [];
        selectedUomId = null;
        selectedUomName = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemId = widget.item['itemId']?.toString();
    final isEnabled =
        itemId != null && itemId.isNotEmpty && uomOptions.isNotEmpty;

    return DropdownButtonFormField<String>(
      value: selectedUomId,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        hint: const Text('Pilih UoM'),
      ),
      hint: const Text('Pilih UoM'),
      isExpanded: true,
      items: uomOptions.map((uom) {
        return DropdownMenuItem<String>(
          value: uom['uomId'],
          child: Text(
            uom['uomName'] ?? 'Unknown UoM',
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: isEnabled
          ? (value) {
              setState(() {
                selectedUomId = value;
                selectedUomName = uomOptions.firstWhere(
                  (uom) => uom['uomId'] == value,
                  orElse: () => {'uomName': 'Unknown UoM'},
                )['uomName'];
              });
              widget.onUnitChanged(selectedUomName);
            }
          : null,
    );
  }
}

// Widget untuk header table Material Request items
class MaterialRequestItemFormHeader extends StatelessWidget {
  const MaterialRequestItemFormHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              'Item ID',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              'Item Name',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: Text('Qty', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text('UoM', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          SizedBox(width: 36),
        ],
      ),
    );
  }
}

// Widget untuk container Material Request items
class MaterialRequestItemFormContainer extends StatelessWidget {
  final List<Widget> children;

  const MaterialRequestItemFormContainer({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const MaterialRequestItemFormHeader(),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

// Widget untuk dropdown Item ID
class _ItemIdDropdownField extends StatefulWidget {
  final String initialId;
  final Function(ItemModel) onSelected;

  const _ItemIdDropdownField({
    required this.initialId,
    required this.onSelected,
  });

  @override
  State<_ItemIdDropdownField> createState() => _ItemIdDropdownFieldState();
}

class _ItemIdDropdownFieldState extends State<_ItemIdDropdownField> {
  final TextEditingController _controller = TextEditingController();
  List<ItemModel> _items = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialId;
    _loadItems();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    try {
      final res = await ItemService.getItems(page: 1, perPage: 100);
      if (mounted && res['success'] == true) {
        setState(() {
          _items = (res['data'] as List<ItemModel>);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading items: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      decoration: InputDecoration(
        hintText: 'Item ID',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        suffixIcon: _isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.arrow_drop_down),
      ),
      readOnly: true,
      onTap: () => _showItemDialog(),
    );
  }

  void _showItemDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Item'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return ListTile(
                title: Text(item.itemId),
                subtitle: Text(item.itemName),
                onTap: () {
                  widget.onSelected(item);
                  _controller.text = item.itemId;
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

// Widget untuk dropdown Item Name
class _ItemNameDropdownField extends StatefulWidget {
  final String initialId;
  final Function(ItemModel) onSelected;

  const _ItemNameDropdownField({
    required this.initialId,
    required this.onSelected,
  });

  @override
  State<_ItemNameDropdownField> createState() => _ItemNameDropdownFieldState();
}

class _ItemNameDropdownFieldState extends State<_ItemNameDropdownField> {
  final TextEditingController _controller = TextEditingController();
  List<ItemModel> _items = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    try {
      final res = await ItemService.getItems(page: 1, perPage: 100);
      if (mounted && res['success'] == true) {
        setState(() {
          _items = (res['data'] as List<ItemModel>);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading items: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      decoration: InputDecoration(
        hintText: 'Item Name',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        suffixIcon: _isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.arrow_drop_down),
      ),
      readOnly: true,
      onTap: () => _showItemDialog(),
    );
  }

  void _showItemDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Item'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return ListTile(
                title: Text(item.itemName),
                subtitle: Text(item.itemId),
                onTap: () {
                  widget.onSelected(item);
                  _controller.text = item.itemName;
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class MaterialRequestItemFormSection extends StatelessWidget {
  final String title;
  final VoidCallback onAddItem;
  final List<Widget> children;

  const MaterialRequestItemFormSection({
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            ElevatedButton.icon(
              onPressed: onAddItem,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Item'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}
