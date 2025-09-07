import 'package:flutter/material.dart';
import 'material_request_screen.dart';

export 'material_request_screen.dart';
export 'material_request_form_dialog.dart';
export 'material_request_utils.dart';
export 'material_request_form_utils.dart';
export 'material_request_detail_dialog.dart';
export 'widgets/index.dart';

class MaterialRequest extends StatelessWidget {
  const MaterialRequest({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialRequestScreen();
  }
}
