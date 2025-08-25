import 'package:flutter/material.dart';

class InfoMessage extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
  final bool isMobile;

  const InfoMessage({
    super.key,
    required this.message,
    this.icon = Icons.info_outline,
    this.backgroundColor = const Color(0xFFF3E8FF),
    this.iconColor = const Color(0xFF7C3AED),
    this.textColor = const Color(0xFF7C3AED),
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: isMobile ? 12 : 13, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

class DirectPurchaseInfoMessage extends StatelessWidget {
  final bool isMobile;

  const DirectPurchaseInfoMessage({super.key, this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    return InfoMessage(
      message:
          'Purchases will require approval from the Area Manager and Head Office before being processed.',
      icon: Icons.info_outline,
      backgroundColor: const Color(0xFFF3E8FF),
      iconColor: const Color(0xFF7C3AED),
      textColor: const Color(0xFF7C3AED),
      isMobile: isMobile,
    );
  }
}

class WarningMessage extends StatelessWidget {
  final String message;
  final bool isMobile;

  const WarningMessage({
    super.key,
    required this.message,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return InfoMessage(
      message: message,
      icon: Icons.warning_amber_outlined,
      backgroundColor: const Color(0xFFFFFBEB),
      iconColor: const Color(0xFFD97706),
      textColor: const Color(0xFFD97706),
      isMobile: isMobile,
    );
  }
}

class ErrorMessage extends StatelessWidget {
  final String message;
  final bool isMobile;

  const ErrorMessage({super.key, required this.message, this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    return InfoMessage(
      message: message,
      icon: Icons.error_outline,
      backgroundColor: const Color(0xFFFEF2F2),
      iconColor: const Color(0xFFDC2626),
      textColor: const Color(0xFFDC2626),
      isMobile: isMobile,
    );
  }
}

class SuccessMessage extends StatelessWidget {
  final String message;
  final bool isMobile;

  const SuccessMessage({
    super.key,
    required this.message,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return InfoMessage(
      message: message,
      icon: Icons.check_circle_outline,
      backgroundColor: const Color(0xFFF0FDF4),
      iconColor: const Color(0xFF16A34A),
      textColor: const Color(0xFF16A34A),
      isMobile: isMobile,
    );
  }
}
