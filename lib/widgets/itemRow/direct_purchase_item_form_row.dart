import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/masterDataService/item_service.dart';
import '../../services/masterDataService/uom_service.dart';
import '../../models/item.dart';
import 'dart:async';
import '../../utils/number_utils.dart';
import '../../utils/rupiah_input_formatter.dart';

class ItemFormRow extends StatelessWidget {
  final int index;
  final Map<String, dynamic> item;
  final List<String> unitOptions;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final Function(String?) onUnitChanged;
  final Function(String) onItemNameChanged;
  final Function(String) onDescriptionChanged;
  final Function(String) onQtyChanged;
  final Function(String) onPriceChanged;
  final VoidCallback? onPickItem;

  const ItemFormRow({
    super.key,
    required this.index,
    required this.item,
    required this.unitOptions,
    this.onDelete,
    this.showDeleteButton = true,
    required this.onUnitChanged,
    required this.onItemNameChanged,
    required this.onDescriptionChanged,
    required this.onQtyChanged,
    required this.onPriceChanged,
    this.onPickItem,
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
            child: ItemDropdownField(
              initialId: (item['itemId'] ?? '').toString(),
              initialLabel: item['itemName'] is TextEditingController
                  ? (item['itemName'] as TextEditingController).text
                  : (item['itemName']?.toString() ?? ''),
              onSelected: (ItemModel selected) {
                if (item['itemName'] is TextEditingController) {
                  (item['itemName'] as TextEditingController).text =
                      selected.itemName;
                } else {
                  item['itemName'] = selected.itemName;
                }
                item['itemId'] = selected.itemId;
                item['uomId'] = selected.uomId;
                // Resolusi nama UOM berdasarkan uom_id jika nama tidak tersedia di payload item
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
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: item['description'] is TextEditingController
                  ? item['description'].text
                  : item['description'] ?? '',
              decoration: InputDecoration(
                hintText: 'Enter description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              onChanged: onDescriptionChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: TextFormField(
              initialValue: item['qty'] is TextEditingController
                  ? item['qty'].text
                  : item['qty'] ?? '',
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
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: NumberUtils.formatCurrency(
                item['price'] is TextEditingController
                    ? (item['price'] as TextEditingController).text
                    : (item['price'] ?? ''),
              ),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '0.00',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              inputFormatters: [RupiahInputFormatter()],
              onChanged: (val) {
                final parsed = NumberUtils.parseInt(val).toString();
                onPriceChanged(parsed);
              },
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

// Helper class untuk membuat item data yang konsisten
class ItemFormData {
  final String itemName;
  final String description;
  final String qty;
  final String unit;
  final String price;

  ItemFormData({
    this.itemName = '',
    this.description = '',
    this.qty = '',
    this.unit = 'PCS',
    this.price = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'itemName': itemName,
      'description': description,
      'qty': qty,
      'unit': unit,
      'price': price,
    };
  }

  ItemFormData copyWith({
    String? itemName,
    String? description,
    String? qty,
    String? unit,
    String? price,
  }) {
    return ItemFormData(
      itemName: itemName ?? this.itemName,
      description: description ?? this.description,
      qty: qty ?? this.qty,
      unit: unit ?? this.unit,
      price: price ?? this.price,
    );
  }
}

class ItemAutocompleteField extends StatefulWidget {
  final String initialText;
  final ValueChanged<ItemModel> onSelected;

  const ItemAutocompleteField({
    super.key,
    required this.initialText,
    required this.onSelected,
  });

  @override
  State<ItemAutocompleteField> createState() => _ItemAutocompleteFieldState();
}

class _ItemAutocompleteFieldState extends State<ItemAutocompleteField> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<ItemModel> _options = [];
  bool _loading = false;
  String _lastQuery = '';
  int _requestSeq = 0;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialText;
  }

  Future<void> _search(String query) async {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (!mounted) return;
      final trimmed = query.trim();
      if (trimmed == _lastQuery) return;
      _lastQuery = trimmed;
      if (trimmed.length < 2) {
        setState(() {
          _options = [];
          _loading = false;
        });
        return;
      }
      setState(() => _loading = true);
      final mySeq = ++_requestSeq;
      final res = await ItemService.getItems(search: trimmed, perPage: 8);
      if (!mounted) return;
      if (mySeq != _requestSeq) return; // discard outdated responses
      if (res['success'] == true) {
        setState(() {
          _options = (res['data'] as List<ItemModel>);
          _loading = false;
        });
      } else {
        setState(() {
          _options = [];
          _loading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<ItemModel>(
      displayStringForOption: (opt) => opt.itemName,
      optionsBuilder: (TextEditingValue textEditingValue) {
        final q = textEditingValue.text.trim();
        // Trigger async search, return current options synchronously
        _search(q);
        return _options;
      },
      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        // Sinkronkan controller internal dengan Autocomplete controller
        textController.text = _controller.text;
        textController.selection = TextSelection.fromPosition(
          TextPosition(offset: textController.text.length),
        );
        return TextField(
          controller: textController,
          focusNode: focusNode,
          decoration: InputDecoration(
            hintText: 'Cari & pilih item...',
            suffixIcon: _loading
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),
          ),
          onChanged: (v) => _search(v),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final list = options.toList();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240, minWidth: 260),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final opt = list[index];
                  return ListTile(
                    dense: true,
                    title: Text(opt.itemName),
                    subtitle: Text(opt.uomName ?? '-'),
                    onTap: () {
                      onSelected(opt);
                      _controller.text = opt.itemName;
                      widget.onSelected(opt);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
      onSelected: (opt) {
        _controller.text = opt.itemName;
        widget.onSelected(opt);
      },
    );
  }
}

class ItemDropdownField extends StatefulWidget {
  final String? initialId;
  final String initialLabel;
  final ValueChanged<ItemModel> onSelected;

  const ItemDropdownField({
    super.key,
    this.initialId,
    required this.initialLabel,
    required this.onSelected,
  });

  @override
  State<ItemDropdownField> createState() => _ItemDropdownFieldState();
}

class _ItemDropdownFieldState extends State<ItemDropdownField> {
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

    final items = _options
        .map(
          (e) => DropdownMenuItem<String?>(
            value: e.itemId,
            child: Text(
              e.itemName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
        )
        .toList();

    // Tambahkan placeholder
    items.insert(
      0,
      const DropdownMenuItem<String?>(
        value: null,
        child: Text('Pilih item...'),
      ),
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
          orElse: () =>
              ItemModel(itemId: val ?? '', itemName: widget.initialLabel),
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

// Widget untuk header table items
class ItemFormHeader extends StatelessWidget {
  const ItemFormHeader({super.key});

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
              'Item Name',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'Description',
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
          Expanded(
            flex: 2,
            child: Text('Price', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          SizedBox(width: 48),
        ],
      ),
    );
  }
}

class ItemFormSection extends StatelessWidget {
  final String title;
  final VoidCallback onAddItem;
  final List<Widget> children;

  const ItemFormSection({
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
