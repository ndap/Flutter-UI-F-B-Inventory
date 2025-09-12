import 'package:flutter/material.dart';
import 'material_request_screen.dart';

/// Material Request Module
///
/// Modul ini berisi semua komponen yang terkait dengan Material Request dan Material Request Summary
///
/// Struktur:
/// - Screens: Halaman utama untuk Material Request dan Summary
/// - Dialogs: Dialog untuk form, detail, dan operasi lainnya
/// - Utils: Utility functions untuk membangun UI components
/// - Widgets: Reusable UI components

// Export main screens
export 'material_request_screen.dart';
export 'material_request_summary_screen.dart';

// Export dialogs
export 'material_request_form_dialog.dart';
export 'material_request_detail_dialog.dart';
export 'material_request_summary_create_dialog.dart';
export 'material_request_summary_detail_dialog.dart';

// Export utilities
export 'material_request_utils.dart';
export 'material_request_form_utils.dart';
export 'material_request_summary_utils.dart';
export 'user_position_utils.dart';

// Export widgets
export 'widgets/index.dart';

class MaterialRequest extends StatelessWidget {
  const MaterialRequest({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialRequestScreen();
  }
}
