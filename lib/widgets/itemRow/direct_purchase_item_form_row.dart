import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/masterDataService/item_service.dart';
import '../../models/item.dart';
import '../../models/item_uom_type_trans.dart';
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
  });

  @override
  State<ItemFormRow> createState() => _ItemFormRowState();
}

class _ItemFormRowState extends State<ItemFormRow> {
  final GlobalKey<_UomDropdownFieldState> _uomDropdownKey =
      GlobalKey<_UomDropdownFieldState>();
  final GlobalKey<_ItemIdFieldState> _itemIdFieldKey =
      GlobalKey<_ItemIdFieldState>();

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
            child: ItemIdField(
              key: _itemIdFieldKey,
              itemId: (widget.item['itemId'] ?? '').toString(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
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

                _uomDropdownKey.currentState?.refreshUomOptions();
                _itemIdFieldKey.currentState?.updateItemId(selected.itemId);
                widget.onItemNameChanged(selected.itemName);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: _ControllerHelper.getController(widget.item['qty']),
              keyboardType: TextInputType.number,
              enableInteractiveSelection: false,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _FormFieldStyles.defaultDecoration.copyWith(
                hintText: '0',
              ),
              onChanged: widget.onQtyChanged,
              onTap: () => _ControllerHelper.setCursorToEnd(
                _ControllerHelper.getController(widget.item['qty']),
              ),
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
            child: _PriceField(
              item: widget.item,
              onPriceChanged: widget.onPriceChanged,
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

class _FormFieldStyles {
  static const InputDecoration defaultDecoration = InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
      borderSide: BorderSide(color: Color(0xFFE5E7EB)),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
  );

  static const InputDecoration disabledDecoration = InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
      borderSide: BorderSide(color: Color(0xFFE5E7EB)),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    filled: true,
    fillColor: Color(0xFFF9FAFB),
  );
}

class _ControllerHelper {
  static TextEditingController getController(dynamic value) {
    return value is TextEditingController
        ? value
        : TextEditingController(text: value?.toString() ?? '');
  }

  static void setCursorToEnd(TextEditingController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );
    });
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

    final items = [
      const DropdownMenuItem<String?>(
        value: null,
        child: Text('Pilih item...'),
      ),
      ..._options.map(
        (e) => DropdownMenuItem<String?>(
          value: e.itemId,
          child: Text(
            e.itemName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
      ),
    ];

    final availableIds = _options.map((e) => e.itemId).toSet();
    final effectiveValue =
        (_selectedId?.isNotEmpty == true && availableIds.contains(_selectedId))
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
      decoration: _FormFieldStyles.defaultDecoration,
    );
  }
}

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
              'Item ID',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            flex: 3,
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

        final directPurchaseTypes = [
          'direct_purchase',
          'purchase',
          'direct_purch',
        ];
        List<ItemUoMTypeTransModel> filteredConfigs = uomTypeTrans
            .where(
              (config) =>
                  directPurchaseTypes.contains(config.transactionTypeId),
            )
            .toList();

        if (filteredConfigs.isEmpty) {
          filteredConfigs = uomTypeTrans;
        }

        setState(() {
          uomOptions = filteredConfigs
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
      decoration: _FormFieldStyles.defaultDecoration.copyWith(
        hintText: 'Pilih UoM',
      ),
      isExpanded: true,
      items: uomOptions
          .map(
            (uom) => DropdownMenuItem<String>(
              value: uom['uomId'],
              child: Text(
                uom['uomName'] ?? 'Unknown UoM',
                style: const TextStyle(fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          )
          .toList(),
      onChanged: isEnabled
          ? (value) {
              setState(() {
                selectedUomId = value;
                selectedUomName = uomOptions.firstWhere(
                  (uom) => uom['uomId'] == value,
                )['uomName'];
              });
              widget.onUnitChanged(selectedUomName);
            }
          : null,
    );
  }
}

class ItemIdField extends StatefulWidget {
  final String itemId;

  const ItemIdField({super.key, required this.itemId});

  @override
  State<ItemIdField> createState() => _ItemIdFieldState();
}

class _ItemIdFieldState extends State<ItemIdField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.itemId);
  }

  @override
  void didUpdateWidget(covariant ItemIdField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemId != oldWidget.itemId) {
      _controller.text = widget.itemId;
    }
  }

  void updateItemId(String newItemId) {
    setState(() {
      _controller.text = newItemId;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      enabled: false,
      decoration: _FormFieldStyles.disabledDecoration.copyWith(
        hintText: 'Item ID',
      ),
      style: const TextStyle(color: Color(0xFF6B7280)),
    );
  }
}

class _PriceField extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function(String) onPriceChanged;

  const _PriceField({required this.item, required this.onPriceChanged});

  @override
  State<_PriceField> createState() => _PriceFieldState();
}

class _PriceFieldState extends State<_PriceField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    final priceValue = widget.item['price'];
    String initialText = '';

    if (priceValue is TextEditingController) {
      // Jika sudah ada controller, gunakan text-nya
      initialText = priceValue.text;
    } else if (priceValue != null) {
      // Jika ada value, format sebagai currency
      initialText = NumberUtils.formatCurrency(priceValue.toString());
    } else {
      // Default value
      initialText = 'Rp 0';
    }

    _controller = TextEditingController(text: initialText);
  }

  @override
  void didUpdateWidget(covariant _PriceField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Hanya update jika item berubah
    if (oldWidget.item != widget.item) {
      _initializeController();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      keyboardType: TextInputType.number,
      enableInteractiveSelection: false,
      decoration: _FormFieldStyles.defaultDecoration.copyWith(hintText: 'Rp 0'),
      inputFormatters: [RupiahInputFormatter()],
      onChanged: (val) {
        final parsed = NumberUtils.parseInt(val).toString();
        widget.onPriceChanged(parsed);
      },
      onTap: () => _ControllerHelper.setCursorToEnd(_controller),
    );
  }
}
