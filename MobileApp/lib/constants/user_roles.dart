enum UserRoles {
  salesManager(roleName: 'sales_manager', value: 'Sales Manager'),
  expenseManager(roleName: 'expense_manager', value: 'Expense Manager'),
  trayManager(roleName: 'tray_manager', value: 'Tray Manager'),
  orderManager(roleName: 'order_manager', value: 'Order Manager'),
  reportsManager(roleName: 'reports_manager', value: 'Reports Manager'),
  productManager(roleName: 'product_manager', value: 'Product Manager'),
  partyManager(roleName: 'party_manager', value: 'Party Manager'),
  distributorManager(
    roleName: 'distributor_manager',
    value: 'Distributor Manager',
  ),
  salesman(roleName: 'salesman', value: 'Salesman'),
  admin(roleName: 'admin', value: 'Admin'),
  party(roleName: 'party', value: 'Party'),
  distributor(roleName: 'distributor', value: 'Distributor');

  const UserRoles({required this.roleName, required this.value});
  final String roleName;
  final String value;
}

const allowedRoles = [
  UserRoles.salesman,
  UserRoles.party,
  UserRoles.distributor,
];

/// Picks an assigned role that the mobile app supports.
UserRoles? selectMobileRole(
  Iterable<String?> assignedRoles, {
  String? preferred,
}) {
  final names = assignedRoles.toSet();
  UserRoles? firstSupported;
  for (final role in allowedRoles) {
    if (!names.contains(role.roleName)) continue;
    if (role.roleName == preferred) return role;
    firstSupported ??= role;
  }
  return firstSupported;
}
