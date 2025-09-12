import 'package:flutter/material.dart';

class MCAddItemSection extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;
  final String? selectedItemCode;
  final String? selectedItemName;
  final String? selectedUoM;
  final List<Map<String, String>> itemCodes;
  final List<String> uomOptions;
  final TextEditingController qtyController;
  final ValueChanged<String?> onItemCodeChanged;
  final ValueChanged<String?> onItemNameChanged;
  final ValueChanged<String?> onUomChanged;
  final VoidCallback onDelete;
  final VoidCallback onCalculate;

  const MCAddItemSection({
    super.key,
    required this.isMobile,
    required this.isTablet,
    required this.selectedItemCode,
    required this.selectedItemName,
    required this.selectedUoM,
    required this.itemCodes,
    required this.uomOptions,
    required this.qtyController,
    required this.onItemCodeChanged,
    required this.onItemNameChanged,
    required this.onUomChanged,
    required this.onDelete,
    required this.onCalculate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD23F8D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.add_box_outlined,
                  color: Color(0xFFD23F8D),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Item',
                style: TextStyle(
                  fontSize: isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 20 : 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (isMobile) return _buildMobileForm(context);
              if (isTablet) return _buildTabletForm(context);
              return _buildDesktopForm(context);
            },
          ),
          SizedBox(height: isMobile ? 20 : 24),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: onCalculate,
              icon: const Icon(Icons.calculate, color: Colors.white, size: 20),
              label: Text(
                'Calculate Item',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E63),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 24 : 32,
                  vertical: isMobile ? 14 : 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _dropdown({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 120),
      decoration: BoxDecoration(
       borderRadius: BorderRadius.circular(12), 
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: items
            .map(
              (e) => DropdownMenuItem<String>(
                value: e,
                child: Text(e, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: onChanged,
        isExpanded: true,
      ),
    );
  }

  Widget _textField(TextEditingController controller) {
    return Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 100),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD23F8D), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildMobileForm(BuildContext context) {
    return Column(
      children: [
        _field(
          label: 'Item Code',
          child: _dropdown(
            value: selectedItemCode,
            items: itemCodes.map((e) => e['code']!).toList(),
            onChanged: onItemCodeChanged,
          ),
        ),
        const SizedBox(height: 20),
        _field(
          label: 'Item Name',
          child: _dropdown(
            value: selectedItemName,
            items: itemCodes.map((e) => e['name']!).toList(),
            onChanged: onItemNameChanged,
          ),
        ),
        const SizedBox(height: 20),
        _field(label: 'Qty', child: _textField(qtyController)),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _field(
                label: 'UoM',
                child: _dropdown(
                  value: selectedUoM,
                  items: uomOptions,
                  onChanged: onUomChanged,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Container(
              margin: const EdgeInsets.only(top: 24),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: Color(0xFFEF4444),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTabletForm(BuildContext context) => _buildMobileForm(context);

  Widget _buildDesktopForm(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: _field(
            label: 'Item Code',
            child: _dropdown(
              value: selectedItemCode,
              items: itemCodes.map((e) => e['code']!).toList(),
              onChanged: onItemCodeChanged,
            ),
          ),
        ),
        const SizedBox(width: 20),
        Flexible(
          child: _field(
            label: 'Item Name',
            child: _dropdown(
              value: selectedItemName,
              items: itemCodes.map((e) => e['name']!).toList(),
              onChanged: onItemNameChanged,
            ),
          ),
        ),
        const SizedBox(width: 20),
        Flexible(
          child: _field(label: 'Qty', child: _textField(qtyController)),
        ),
        const SizedBox(width: 20),
        Flexible(
          child: _field(
            label: 'UoM',
            child: _dropdown(
              value: selectedUoM,
              items: uomOptions,
              onChanged: onUomChanged,
            ),
          ),
        ),
        const SizedBox(width: 20),
        Container(
          margin: const EdgeInsets.only(top: 24),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              size: 24,
              color: Color(0xFFEF4444),
            ),
            padding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }
}
