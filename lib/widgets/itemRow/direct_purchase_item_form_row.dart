import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/masterDataService/item_service.dart';
import '../../services/masterDataService/uom_service.dart';
import '../../models/item.dart';
import '../../models/item_uom_type_trans.dart';
import 'dart:async';
import '../../utils/number_utils.dart';
import '../../utils/rupiah_input_formatter.dart';

class ItemFormRow extends StatefulWidget {
  final int index;
  final Map<String, dynamic> item;
  final List<String> unitOptions;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final Function(String?) onUnitChanged;
  final Function(String) onItemNameChanged;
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
    required this.onQtyChanged,
    required this.onPriceChanged,
    this.onPickItem,
  });

  @override
  State<ItemFormRow> createState() => _ItemFormRowState();
}

class _ItemFormRowState extends State<ItemFormRow> {
  final GlobalKey<_UomDropdownFieldState> _uomDropdownKey =
      GlobalKey<_UomDropdownFieldState>();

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
              initialId: (widget.item['itemId'] ?? '').toString(),
              initialLabel: widget.item['itemName'] is TextEditingController
                  ? (widget.item['itemName'] as TextEditingController).text
                  : (widget.item['itemName']?.toString() ?? ''),
              onSelected: (ItemModel selected) {
                if (widget.item['itemName'] is TextEditingController) {
                  (widget.item['itemName'] as TextEditingController).text =
                      selected.itemName;
                } else {
                  widget.item['itemName'] = selected.itemName;
                }
                widget.item['itemId'] = selected.itemId;
                widget.item['uomId'] = selected.uomId;

                // Refresh UoM dropdown options
                _uomDropdownKey.currentState?.refreshUomOptions();

                widget.onItemNameChanged(selected.itemName);
              },
            ),
          ),
          const SizedBox(width: 12),
          // Description field removed
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: widget.item['qty'] is TextEditingController
                  ? widget.item['qty'] as TextEditingController
                  : TextEditingController(
                      text: widget.item['qty']?.toString() ?? '',
                    ),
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
          Expanded(
            flex: 2,
            child: UomDropdownField(
              key: _uomDropdownKey,
              item: widget.item,
              onUnitChanged: widget.onUnitChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: widget.item['price'] is TextEditingController
                  ? widget.item['price'] as TextEditingController
                  : TextEditingController(
                      text: NumberUtils.formatCurrency(
                        widget.item['price']?.toString() ?? '',
                      ),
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
                widget.onPriceChanged(parsed);
              },
            ),
          ),
          const SizedBox(width: 12),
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

  @override
  void didUpdateWidget(covariant ItemDropdownField oldWidget) {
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
      // Load UoM options from item configuration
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

        // Filter UoM configurations for direct purchase transaction type
        final directPurchaseTypes = [
          'direct_purchase',
          'purchase',
          'direct_purch',
        ];
        List<ItemUoMTypeTransModel> filteredConfigs = [];

        // First, try to find configurations for direct purchase transaction types
        for (String typeId in directPurchaseTypes) {
          final configs = uomTypeTrans
              .where((config) => config.transactionTypeId == typeId)
              .toList();
          if (configs.isNotEmpty) {
            filteredConfigs = configs;
            break;
          }
        }

        // If no specific direct purchase config found, use all available configs
        if (filteredConfigs.isEmpty) {
          filteredConfigs = uomTypeTrans;
        }

        setState(() {
          uomOptions = filteredConfigs
              .map(
                (config) => {
                  'uomId': config.uomId,
                  'uomName': config.uom?.uomName ?? 'Unknown UoM',
                  'transactionType':
                      config.transactionType?.transactionTypeName ??
                      'Unknown Type',
                },
              )
              .toList();

          // Set default selection if available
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                uom['uomName'] ?? 'Unknown UoM',
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
              if (uom['transactionType'] != null &&
                  uom['transactionType'] != 'Unknown Type')
                Text(
                  uom['transactionType'] ?? '',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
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
