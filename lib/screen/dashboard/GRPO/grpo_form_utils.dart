import 'package:flutter/material.dart';
import 'widgets/index.dart' as widgets;

class GRPOFormUtils {
  /// Build a text field using the new widget component
  static Widget buildTextField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return widgets.GRPOFormField(
      label: label,
      controller: controller,
      enabled: enabled,
    );
  }

  /// Build a date field using the new widget component
  static Widget buildDateField(String label, TextEditingController controller) {
    return widgets.GRPODateField(label: label, controller: controller);
  }

  /// Build a dropdown field using the new widget component
  static Widget buildDropdownField(
    String label,
    String? value,
    List<String> options, {
    String? placeholder,
    required Function(String?) onChanged,
  }) {
    return widgets.GRPODropdownField(
      label: label,
      value: value,
      options: options,
      placeholder: placeholder,
      onChanged: onChanged,
    );
  }

  /// Build a file upload field using the new widget component
  static Widget buildFileUploadField(
    String label,
    String? selectedFileName,
    VoidCallback onTap, {
    bool enabled = true,
  }) {
    return widgets.GRPOFileUploadField(
      label: label,
      selectedFileName: selectedFileName,
      onTap: onTap,
      enabled: enabled,
    );
  }
}
