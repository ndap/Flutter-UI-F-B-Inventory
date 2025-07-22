import 'package:flutter/material.dart';
import 'material_request_form_utils.dart';

class AddMaterialRequestDialog extends StatefulWidget {
  const AddMaterialRequestDialog({super.key});

  @override
  State<AddMaterialRequestDialog> createState() =>
      _AddMaterialRequestDialogState();
}

class _AddMaterialRequestDialogState extends State<AddMaterialRequestDialog> {
  final TextEditingController _requestDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _requestReasonController =
      TextEditingController();

  final List<Map<String, dynamic>> _items = [
    {
      'itemCode': 'B-V002',
      'itemName': 'Bubuk Coklat',
      'qty': '20',
      'unit': 'PCS',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Set default dates
    _requestDateController.text = '15/03/2024';
    _dueDateController.text = '20/03/2025';
  }

  @override
  void dispose() {
    _requestDateController.dispose();
    _dueDateController.dispose();
    _requestReasonController.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({'itemCode': '', 'itemName': '', 'qty': '', 'unit': 'PCS'});
    });
  }

  void _removeItem(int index) {
    if (_items.length > 1) {
      setState(() {
        _items.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 768;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(isMobile ? 16 : 40),
      child: Container(
        width: isMobile ? double.infinity : 800,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            MaterialRequestFormUtils.buildDialogHeader(
              context,
              'Add New Material Request',
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date Fields Row
                    MaterialRequestFormUtils.buildDateFields(
                      isMobile,
                      _requestDateController,
                      _dueDateController,
                      context,
                    ),

                    const SizedBox(height: 24),

                    // Items Section
                    MaterialRequestFormUtils.buildItemsSection(
                      isMobile,
                      _items,
                      _addItem,
                      _removeItem,
                      setState,
                    ),

                    const SizedBox(height: 24),

                    // Request Reason
                    MaterialRequestFormUtils.buildRequestReasonField(
                      _requestReasonController,
                    ),

                    const SizedBox(height: 24),

                    // Info Message
                    MaterialRequestFormUtils.buildInfoMessage(isMobile),
                  ],
                ),
              ),
            ),

            // Footer
            MaterialRequestFormUtils.buildDialogFooter(
              context,
              () {
                // Handle create material request
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}