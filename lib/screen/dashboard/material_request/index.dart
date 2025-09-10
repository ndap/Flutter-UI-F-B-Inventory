import 'package:flutter/material.dart';
import 'material_request_screen.dart';

export 'material_request_screen.dart';
export 'material_request_form_dialog.dart';
export 'material_request_utils.dart';
export 'material_request_form_utils.dart';
export 'material_request_detail_dialog.dart';
export 'widgets/action_buttons.dart';
export 'widgets/header.dart';
export 'material_request_summary_screen.dart';
export 'material_request_summary_create_dialog.dart';
export 'material_request_summary_detail_dialog.dart';
export 'material_request_summary_utils.dart';
export 'widgets/index.dart';
export 'widgets/material_request_summary_widgets.dart';
export '../../../services/material_request_summary_service.dart';
export '../../../models/material_request_summary.dart';
export '../../../services/material_request_service.dart';
export '../../../models/material_request.dart';
export '../../../services/authService/auth_service.dart';
export '../../../utils/table_utils.dart';
export '../../../config/theme_config.dart';
export '../../../widgets/sidebar.dart';
export '../../../widgets/top_nav_bar.dart';
export '../../../models/user.dart';
export '../../../models/item.dart';
export '../../../api.dart';
export 'package:http/http.dart';
export 'package:shared_preferences/shared_preferences.dart';
export 'dart:convert';
export 'package:flutter/material.dart';
export 'package:flutter/services.dart';
export 'package:flutter/foundation.dart';
export 'package:flutter/rendering.dart';
export 'package:flutter/widgets.dart';
// export 'package:flutter/cupertino.dart';
export 'package:flutter/gestures.dart';
export 'package:flutter/scheduler.dart';
export 'package:flutter/semantics.dart';
// export 'package:flutter/vector_math.dart';
export 'package:flutter/painting.dart';
export 'package:flutter/physics.dart';
export 'package:flutter/animation.dart';
// ignore: duplicate_export
export 'package:flutter/scheduler.dart';

class MaterialRequest extends StatelessWidget {
  const MaterialRequest({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialRequestScreen();
  }
}
