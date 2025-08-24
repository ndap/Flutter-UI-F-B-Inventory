import 'package:flutter/material.dart';
import 'status_badge.dart';

class MaterialRequestInfoSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool isMobile;

  const MaterialRequestInfoSection({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFFE91E63),
                size: isMobile ? 20 : 24,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class MaterialRequestInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isStatus;
  final String? status;
  final bool isMobile;

  const MaterialRequestInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.isStatus = false,
    this.status,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 12 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: isMobile ? 80 : 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: isMobile ? 13 : 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: isStatus && status != null
                ? MaterialRequestStatusBadge(status: status!)
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: isMobile ? 13 : 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF111827),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
