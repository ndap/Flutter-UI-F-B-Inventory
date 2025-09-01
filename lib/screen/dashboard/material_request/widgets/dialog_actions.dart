import 'package:flutter/material.dart';
import '../../../../config/theme_config.dart';

class MaterialRequestDialogActions extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;
  final bool isSaving;
  final bool showActionButtons;
  final bool isMobile;

  const MaterialRequestDialogActions({
    super.key,
    required this.onClose,
    this.onSave,
    this.onCancel,
    this.isSaving = false,
    this.showActionButtons = false,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (showActionButtons && onCancel != null) ...[
            TextButton(
              onPressed: isSaving ? null : onCancel,
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 12),
          ],
          if (showActionButtons && onSave != null)
            ElevatedButton(
              onPressed: isSaving ? null : onSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Save'),
            )
          else
            ElevatedButton(
              onPressed: onClose,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text('Close'),
            ),
        ],
      ),
    );
  }
}
