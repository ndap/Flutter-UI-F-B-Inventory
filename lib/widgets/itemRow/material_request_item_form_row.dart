import 'package:flutter/material.dart';
import '../../services/masterDataService/item_service.dart';
import '../../models/item.dart';
import '../../models/item_uom_type_trans.dart';

class MaterialRequestItemFormRow extends StatefulWidget {
  final int index;
  final Map<String, dynamic> item;
  final Function(String?) onUnitChanged;
  final Function(String) onItemNameChanged;
  final Function(String) onQtyChanged;

  const MaterialRequestItemFormRow({
    super.key,
    required this.index,
    required this.item,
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
          // Item Code field (disabled, auto-filled)
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: TextEditingController(
                text: widget.item['itemCode']?.toString() ?? '',
              ),
              enabled: false,
              decoration: InputDecoration(
                hintText: 'Item Code',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Item Name dropdown (simplified)
          Expanded(
            flex: 2,
            child: _ItemDropdownField(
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
                // Auto-fill item code and ID
                widget.item['itemCode'] = selected.itemId;
                widget.item['itemId'] = selected.itemId;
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
              controller: widget.item['qtyController'] is TextEditingController
                  ? widget.item['qtyController'] as TextEditingController
                  : TextEditingController(
                      text: widget.item['qtyController']?.toString() ?? '',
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
              onChanged: (value) {
                widget.onQtyChanged(value);
              },
            ),
          ),
          const SizedBox(width: 12),
          // UoM field (configured for material request transaction type)
          Expanded(
            flex: 1,
            child: _UomDropdownField(
              key: _uomDropdownKey,
              item: widget.item,
              onUnitChanged: widget.onUnitChanged,
            ),
          ),
          const SizedBox(width: 12),
          // Delete button removed - no longer needed
        ],
      ),
    );
  }
}

class _ItemDropdownField extends StatefulWidget {
  final String? initialId;
  final String initialLabel;
  final ValueChanged<ItemModel> onSelected;

  const _ItemDropdownField({
    this.initialId,
    required this.initialLabel,
    required this.onSelected,
  });

  @override
  State<_ItemDropdownField> createState() => _ItemDropdownFieldState();
}

class _ItemDropdownFieldState extends State<_ItemDropdownField> {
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
  void didUpdateWidget(covariant _ItemDropdownField oldWidget) {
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

class _UomDropdownField extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function(String?) onUnitChanged;

  const _UomDropdownField({
    super.key,
    required this.item,
    required this.onUnitChanged,
  });

  @override
  State<_UomDropdownField> createState() => _UomDropdownFieldState();
}

class _UomDropdownFieldState extends State<_UomDropdownField> {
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

        // Debug: Print item data
        print('DEBUG Material Request: Item data for ${item.itemName}:');
        print('  - uomTypeTrans: ${uomTypeTrans.length} items');
        for (int i = 0; i < uomTypeTrans.length; i++) {
          final config = uomTypeTrans[i];
          print(
            '  - Config $i: transactionTypeId=${config.transactionTypeId}, uomName=${config.uom?.uomName}',
          );
        }
        print('  - Legacy uomName: ${item.uomName}');

        setState(() {
          uomOptions = uomTypeTrans
              .map(
                (config) => {
                  'uomId': config.uomId,
                  'uomName': config.uom?.uomName ?? 'Unknown UoM',
                  'transactionTypeId': config.transactionTypeId,
                },
              )
              .toList();

          if (uomOptions.isNotEmpty) {
            // Try to find UoM for material request transaction type first
            String? materialRequestUomId;
            String? materialRequestUomName;

            // Common transaction type IDs for material request
            final materialRequestTypes = [
              'material_request',
              'request',
              'material_req',
            ];

            for (String typeId in materialRequestTypes) {
              final matchingUom = uomOptions.firstWhere(
                (uom) => uom['transactionTypeId'] == typeId,
                orElse: () => {},
              );
              if (matchingUom.isNotEmpty) {
                materialRequestUomId = matchingUom['uomId'];
                materialRequestUomName = matchingUom['uomName'];
                print('  - Found UoM for $typeId: $materialRequestUomName');
                break;
              }
            }

            // Use material request UoM if found, otherwise use first available
            selectedUomId = materialRequestUomId ?? uomOptions.first['uomId'];
            selectedUomName =
                materialRequestUomName ?? uomOptions.first['uomName'];

            if (materialRequestUomName == null) {
              print('  - Using first available UoM: $selectedUomName');
            }

            widget.onUnitChanged(selectedUomName);
          }
        });
      }
    } catch (e) {
      print('DEBUG Material Request: Error fetching UoM configurations: $e');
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
              if (uom['transactionTypeId'] != null)
                Text(
                  uom['transactionTypeId'] ?? '',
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
