import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionButtonText;
  final VoidCallback? onActionPressed;
  final bool isSearchActive;

  const EmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inventory_2_outlined,
    this.actionButtonText,
    this.onActionPressed,
    this.isSearchActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isSearchActive
                  ? const Color(0xFFF9FAFB)
                  : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 64,
              color: isSearchActive
                  ? const Color(0xFF9CA3AF)
                  : const Color(0xFFE5E7EB),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
          if (actionButtonText != null && onActionPressed != null) ...[
            const SizedBox(height: 32),
            _buildActionButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    if (isSearchActive) {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE91E63)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ElevatedButton.icon(
          onPressed: onActionPressed,
          icon: const Icon(Icons.clear, color: Color(0xFFE91E63)),
          label: const Text('Clear Search'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFFE91E63),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton.icon(
        onPressed: onActionPressed,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(actionButtonText!),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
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
