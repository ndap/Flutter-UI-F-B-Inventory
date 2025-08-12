class Routes {
  static const String dashboard = '/dashboard';

  // Purchasing routes
  static const String directPurchase = '/purchasing/direct-purchase';
  static const String inboundMtp = '/purchasing/inbound-mtp';
  static const String grpo = '/purchasing/grpo';

  // Stock Management routes
  static const String transferStock = '/stock/transfer';
  static const String materialRequest = '/stock/material-request';
  static const String stockOpname = '/stock/opname';
  static const String materialCalculate = '/stock/calculate';
  static const String waste = '/stock/waste';

  // Admin routes
  static const String adminSettings = '/admin_settings';
  static const String approveUser = '/approve_user';
  static const String manageRole = '/manage_role';
  static const String managePosition = '/manage_position';

  // Other routes
  static const String inventoryReport = '/inventory-report';
  static const String accountSettings = '/settings';
  static const String helpSupport = '/help';
}
