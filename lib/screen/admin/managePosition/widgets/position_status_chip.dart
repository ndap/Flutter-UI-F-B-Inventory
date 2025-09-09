import 'package:flutter/material.dart';

class PositionStatusChip extends StatelessWidget {
  final int? isActive; // Tinyint value (1 = active, 0 = inactive)
  final String? customStatus; // Custom status text (for backward compatibility)
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const PositionStatusChip({
    super.key,
    this.isActive, // Expects int (1 = active, 0 = inactive)
    this.customStatus, // For backward compatibility
    this.fontSize,
    this.padding,
  });

  // Constructor for backward compatibility with String status
  const PositionStatusChip.fromString({
    super.key,
    required String status,
    this.fontSize,
    this.padding,
  }) : isActive = null,
       customStatus = status;

  @override
  Widget build(BuildContext context) {
    // Determine status and colors
    bool isActiveBool;
    String statusText;

    if (isActive != null) {
      // Using new tinyint format
      isActiveBool = isActive == 1;
      statusText = isActiveBool ? 'Active' : 'Inactive';
    } else if (customStatus != null) {
      // Using custom status (backward compatibility)
      isActiveBool = customStatus!.toLowerCase() == 'active';
      statusText = customStatus!;
    } else {
      // Default fallback
      isActiveBool = false;
      statusText = 'Inactive';
    }

    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isActiveBool
            ? const Color(0xFF10B981).withOpacity(0.1)
            : const Color(0xFFEF4444).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActiveBool
              ? const Color(0xFF10B981)
              : const Color(0xFFEF4444),
          width: 1.2,
        ),
      ),
      child: Text(
        statusText.toUpperCase(),
        style: TextStyle(
          color: isActiveBool
              ? const Color(0xFF10B981)
              : const Color(0xFFEF4444),
          fontSize: fontSize ?? 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
