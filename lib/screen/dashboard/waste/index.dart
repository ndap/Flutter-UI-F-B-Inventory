// Export all waste module components
export 'waste.dart';
export 'waste_screen.dart';
export 'waste_utils.dart';
export 'waste_form_utils.dart';
export 'waste_form_dialog.dart';
export 'waste_detail.dart';
export 'widgets/index.dart';

import 'package:flutter/material.dart';
import 'waste_screen.dart';

/// Main waste module widget that delegates to WasteScreen
class Waste extends StatelessWidget {
  const Waste({super.key});

  @override
  Widget build(BuildContext context) {
    return const WasteScreen();
  }
}
