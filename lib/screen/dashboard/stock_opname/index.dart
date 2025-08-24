import 'package:flutter/material.dart';
import 'stock_opname_screen.dart';

export 'stock_opname_screen.dart';
export 'add_stock_opname_dialog.dart';
export 'stock_opname_utils.dart';
export 'stock_opname_form_utils.dart';
export 'stock_opname_detail.dart';
export 'widgets/index.dart';

class StockOpname extends StatelessWidget {
  const StockOpname({super.key});

  @override
  Widget build(BuildContext context) {
    return const StockOpnameScreen();
  }
}
