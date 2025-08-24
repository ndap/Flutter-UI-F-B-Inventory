import 'package:flutter/material.dart';

class WasteEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onActionPressed;
  final bool isMobile;

  const WasteEmptyState({
    super.key,
    required this.message,
    this.onActionPressed,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 32 : 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.delete_outline,
              size: isMobile ? 80 : 100,
              color: Colors.grey[400],
            ),
            SizedBox(height: isMobile ? 24 : 32),
            Text(
              message,
              style: TextStyle(
                fontSize: isMobile ? 20 : 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            if (onActionPressed != null) ...[
              SizedBox(height: isMobile ? 12 : 16),
              Text(
                'Start by adding a new waste request',
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isMobile ? 32 : 40),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton.icon(
                  onPressed: onActionPressed,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: Text(
                    isMobile ? 'Add Waste' : 'Add Waste Request',
                    style: const TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 20 : 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class WasteGenericEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  final bool isMobile;

  const WasteGenericEmptyState({
    super.key,
    required this.message,
    required this.icon,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
