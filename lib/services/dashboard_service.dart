class DashboardService {
  // Get dashboard statistics
  static Future<Map<String, dynamic>> getDashboardStats() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    // Generate dummy dashboard statistics
    final dummyStats = {
      'total_items': 1250,
      'low_stock_items': 15,
      'out_of_stock_items': 3,
      'total_value': '125000000',
      'pending_requests': 8,
      'pending_approvals': 12,
      'monthly_transfers': 45,
      'monthly_waste': 5,
      'recent_activities': [
        {
          'id': 1,
          'type': 'material_request',
          'title': 'Material Request Approved',
          'description': 'MR-2024-015 has been approved by Manager A',
          'timestamp': '2024-01-17T14:30:00Z',
          'user': 'John Doe',
        },
        {
          'id': 2,
          'type': 'direct_purchase',
          'title': 'Direct Purchase Created',
          'description': 'DP-2024-023 created by Jane Smith',
          'timestamp': '2024-01-17T13:15:00Z',
          'user': 'Jane Smith',
        },
        {
          'id': 3,
          'type': 'transfer',
          'title': 'Transfer Completed',
          'description': 'Transfer TI-2024-008 completed successfully',
          'timestamp': '2024-01-17T12:45:00Z',
          'user': 'Bob Wilson',
        },
        {
          'id': 4,
          'type': 'stock_opname',
          'title': 'Stock Opname Started',
          'description': 'Stock opname SO-2024-012 initiated',
          'timestamp': '2024-01-17T11:20:00Z',
          'user': 'Alice Johnson',
        },
        {
          'id': 5,
          'type': 'waste',
          'title': 'Waste Report Submitted',
          'description': 'Waste report WS-2024-009 submitted',
          'timestamp': '2024-01-17T10:30:00Z',
          'user': 'Charlie Brown',
        },
      ],
      'top_items': [
        {
          'id': 1,
          'item_code': 'ITM001',
          'item_name': 'Kertas A4',
          'current_stock': 50,
          'min_stock': 10,
          'unit': 'Rim',
          'status': 'normal',
        },
        {
          'id': 2,
          'item_code': 'ITM002',
          'item_name': 'Tinta Printer',
          'current_stock': 25,
          'min_stock': 5,
          'unit': 'Botol',
          'status': 'normal',
        },
        {
          'id': 3,
          'item_code': 'ITM003',
          'item_name': 'Banner Spanduk',
          'current_stock': 10,
          'min_stock': 2,
          'unit': 'Pcs',
          'status': 'normal',
        },
        {
          'id': 4,
          'item_code': 'ITM004',
          'item_name': 'Obeng Set',
          'current_stock': 8,
          'min_stock': 2,
          'unit': 'Set',
          'status': 'normal',
        },
        {
          'id': 5,
          'item_code': 'ITM005',
          'item_name': 'Stapler',
          'current_stock': 15,
          'min_stock': 3,
          'unit': 'Pcs',
          'status': 'normal',
        },
      ],
      'low_stock_items': [
        {
          'id': 6,
          'item_code': 'ITM006',
          'item_name': 'Kalkulator',
          'current_stock': 2,
          'min_stock': 2,
          'unit': 'Pcs',
          'status': 'low',
        },
        {
          'id': 7,
          'item_code': 'ITM007',
          'item_name': 'Pulpen',
          'current_stock': 3,
          'min_stock': 5,
          'unit': 'Box',
          'status': 'low',
        },
        {
          'id': 8,
          'item_code': 'ITM008',
          'item_name': 'Paper Clip',
          'current_stock': 1,
          'min_stock': 3,
          'unit': 'Box',
          'status': 'low',
        },
      ],
      'out_of_stock_items': [
        {
          'id': 9,
          'item_code': 'ITM009',
          'item_name': 'Sticky Notes',
          'current_stock': 0,
          'min_stock': 2,
          'unit': 'Pack',
          'status': 'out_of_stock',
        },
        {
          'id': 10,
          'item_code': 'ITM010',
          'item_name': 'Whiteboard Marker',
          'current_stock': 0,
          'min_stock': 5,
          'unit': 'Pcs',
          'status': 'out_of_stock',
        },
        {
          'id': 11,
          'item_code': 'ITM011',
          'item_name': 'Scissors',
          'current_stock': 0,
          'min_stock': 2,
          'unit': 'Pcs',
          'status': 'out_of_stock',
        },
      ],
      'monthly_chart_data': [
        {'month': 'Jan', 'value': 1200000},
        {'month': 'Feb', 'value': 1350000},
        {'month': 'Mar', 'value': 1100000},
        {'month': 'Apr', 'value': 1400000},
        {'month': 'May', 'value': 1250000},
        {'month': 'Jun', 'value': 1300000},
        {'month': 'Jul', 'value': 1450000},
        {'month': 'Aug', 'value': 1200000},
        {'month': 'Sep', 'value': 1350000},
        {'month': 'Oct', 'value': 1400000},
        {'month': 'Nov', 'value': 1250000},
        {'month': 'Dec', 'value': 1500000},
      ],
    };

    return dummyStats;
  }

  // Get quick actions
  static Future<List<Map<String, dynamic>>> getQuickActions() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Generate dummy quick actions
    final dummyActions = [
      {
        'id': 1,
        'title': 'Create Material Request',
        'description': 'Request new materials',
        'icon': 'add_shopping_cart',
        'route': '/material_request',
        'color': '#3B82F6',
      },
      {
        'id': 2,
        'title': 'Direct Purchase',
        'description': 'Create direct purchase',
        'icon': 'shopping_bag',
        'route': '/direct_purchase',
        'color': '#10B981',
      },
      {
        'id': 3,
        'title': 'Transfer Stock',
        'description': 'Transfer between outlets',
        'icon': 'swap_horiz',
        'route': '/transfer_stock',
        'color': '#F59E0B',
      },
      {
        'id': 4,
        'title': 'Stock Opname',
        'description': 'Physical stock counting',
        'icon': 'inventory',
        'route': '/stock_opname',
        'color': '#8B5CF6',
      },
      {
        'id': 5,
        'title': 'Waste Management',
        'description': 'Report damaged/expired items',
        'icon': 'delete',
        'route': '/waste',
        'color': '#EF4444',
      },
      {
        'id': 6,
        'title': 'GRPO',
        'description': 'Goods Receipt PO',
        'icon': 'receipt',
        'route': '/grpo',
        'color': '#06B6D4',
      },
    ];

    return dummyActions;
  }

  // Get notifications
  static Future<List<Map<String, dynamic>>> getNotifications() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate dummy notifications
    final dummyNotifications = [
      {
        'id': 1,
        'title': 'Low Stock Alert',
        'message': 'Kalkulator stock is running low (2 remaining)',
        'type': 'warning',
        'timestamp': '2024-01-17T15:30:00Z',
        'read': false,
      },
      {
        'id': 2,
        'title': 'Material Request Approved',
        'message': 'Your material request MR-2024-015 has been approved',
        'type': 'success',
        'timestamp': '2024-01-17T14:30:00Z',
        'read': false,
      },
      {
        'id': 3,
        'title': 'Transfer Completed',
        'message': 'Transfer TI-2024-008 has been completed successfully',
        'type': 'info',
        'timestamp': '2024-01-17T13:45:00Z',
        'read': true,
      },
      {
        'id': 4,
        'title': 'Out of Stock Alert',
        'message': 'Sticky Notes is now out of stock',
        'type': 'error',
        'timestamp': '2024-01-17T12:15:00Z',
        'read': false,
      },
      {
        'id': 5,
        'title': 'Waste Report Submitted',
        'message': 'Waste report WS-2024-009 has been submitted for approval',
        'type': 'info',
        'timestamp': '2024-01-17T11:30:00Z',
        'read': true,
      },
    ];

    return dummyNotifications;
  }

  // Mark notification as read
  static Future<Map<String, dynamic>> markNotificationAsRead(
    int notificationId,
  ) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 300));

    return {'success': true, 'message': 'Notification marked as read'};
  }

  // Mark all notifications as read
  static Future<Map<String, dynamic>> markAllNotificationsAsRead() async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    return {'success': true, 'message': 'All notifications marked as read'};
  }
}
