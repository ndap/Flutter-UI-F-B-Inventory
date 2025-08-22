import 'package:flutter/material.dart';
import '../../../../widgets/task_card.dart';

class TasksSection extends StatelessWidget {
  final bool isMobile;

  const TasksSection({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return _buildEnhancedTasksSection();
    } else {
      return _buildTasksSection();
    }
  }

  Widget _buildEnhancedTasksSection() {
    final tasks = [
      {
        'priority': 'High Priority',
        'title': 'Stock Opname has not been performed',
        'date': '12/03/2025 09:41',
        'status': 'Needs Attention',
        'statusColor': Colors.red,
        'icon': Icons.inventory_2_outlined,
        'iconColor': Colors.red,
        'bgColor': const Color(0xFFFFEBEE),
      },
      {
        'priority': 'Medium Priority',
        'title': 'PO-2024-0125 awaiting acceptance from PT. K...',
        'date': '12/03/2025 09:41',
        'status': 'Waiting for Action',
        'statusColor': Colors.orange,
        'icon': Icons.pending_actions_outlined,
        'iconColor': Colors.orange,
        'bgColor': const Color(0xFFFFF3E0),
      },
      {
        'priority': 'High Priority',
        'title': 'PO-2025-0222 awaiting acceptance from PT. K...',
        'date': '12/03/2025 09:41',
        'status': 'Needs Attention',
        'statusColor': Colors.red,
        'icon': Icons.priority_high_outlined,
        'iconColor': Colors.red,
        'bgColor': const Color(0xFFFFEBEE),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Enhanced section header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.task_alt_rounded,
                  color: Color(0xFFE91E63),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Recent Tasks',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE91E63).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${tasks.length} tasks',
                  style: const TextStyle(
                    color: Color(0xFFE91E63),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Enhanced task cards
        ...tasks.asMap().entries.map((entry) {
          final index = entry.key;
          final task = entry.value;
          return AnimatedContainer(
            duration: Duration(milliseconds: 300 + (index * 150)),
            child: _buildEnhancedTaskCard(task),
          );
        }),

        // View all tasks button
        Container(
          margin: const EdgeInsets.only(top: 20),
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFE91E63).withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.list_alt_outlined,
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'View All Tasks',
                    style: TextStyle(
                      color: Color(0xFFE91E63),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFFE91E63),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedTaskCard(Map<String, dynamic> task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: (task['statusColor'] as Color).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with priority and status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: task['bgColor'] as Color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        task['icon'] as IconData,
                        color: task['iconColor'] as Color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task['priority'],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: task['statusColor'] as Color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (task['statusColor'] as Color).withOpacity(
                                0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              task['status'],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: task['statusColor'] as Color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Task title
                Text(
                  task['title'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 12),

                // Date and action
                Row(
                  children: [
                    Icon(
                      Icons.schedule_outlined,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      task['date'],
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTasksSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tasks',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Text('Show All'),
                label: const Icon(Icons.arrow_forward, size: 16),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Task Cards
          const TaskCard(
            priority: 'High Priority',
            title: 'Stock Opname has not been performed',
            date: '12/03/2025 09:41',
            status: 'Needs Attention',
            statusColor: Colors.red,
            icon: Icons.error_outline,
            iconColor: Colors.red,
          ),
          const Divider(height: 24),
          const TaskCard(
            priority: 'Medium Priority',
            title: 'PO-2024-0125 awaiting acceptance from PT. K...',
            date: '12/03/2025 09:41',
            status: 'Waiting for Action',
            statusColor: Colors.orange,
            icon: Icons.warning_amber_outlined,
            iconColor: Colors.orange,
          ),
          const Divider(height: 24),
          const TaskCard(
            priority: 'High Priority',
            title: 'PO-2025-0222 awaiting acceptance from PT. K...',
            date: '12/03/2025 09:41',
            status: 'Needs Attention',
            statusColor: Colors.red,
            icon: Icons.error_outline,
            iconColor: Colors.red,
          ),
        ],
      ),
    );
  }
}
