import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionButtonText;
  final VoidCallback? onActionPressed;
  final bool isSearchActive;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionButtonText,
    this.onActionPressed,
    this.isSearchActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: isSearchActive ? Colors.grey[400] : Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          if (actionButtonText != null && onActionPressed != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onActionPressed,
              icon: Icon(isSearchActive ? Icons.clear : Icons.add),
              label: Text(actionButtonText!),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Specialized empty state for Direct Purchase
class DirectPurchaseEmptyState extends StatelessWidget {
  final String message;
  final VoidCallback? onAddNew;
  final bool isSearchActive;

  const DirectPurchaseEmptyState({
    super.key,
    required this.message,
    this.onAddNew,
    this.isSearchActive = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isSearchActive) {
      return EmptyState(
        title: 'No results found',
        subtitle:
            'Try adjusting your search terms or clear the search to see all purchases.',
        icon: Icons.search_off,
        actionButtonText: 'Clear Search',
        onActionPressed: onAddNew,
        isSearchActive: true,
      );
    }

    return EmptyState(
      title: message,
      subtitle: 'Create a new direct purchase request to get started',
      icon: Icons.receipt_long_outlined,
      actionButtonText: 'Add New Purchase',
      onActionPressed: onAddNew,
    );
  }
}

class DirectPurchaseGenericEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  final bool isMobile;

  const DirectPurchaseGenericEmptyState({
    super.key,
    required this.message,
    required this.icon,
    this.isMobile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 32 : 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: isMobile ? 64 : 80,
              color: const Color(0xFFD1D5DB),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: isMobile ? 16 : 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B7280),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
