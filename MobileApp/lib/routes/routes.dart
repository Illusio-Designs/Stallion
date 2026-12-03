enum AppRoutes {
  splash('/splash', 'splash'),
  signin('/signin', 'signin'),
  signup('/signup', 'signup'),
  home('/home', 'home'),
  verifyOtp('/verifyOtp', 'verifyOtp'),
  cart('/cart', 'cart'),
  tray('/tray', 'tray'),
  shop('/shop', 'shop'),
  profile('/profile', 'profile'),
  productDetail('/productDetail', 'productDetail'),
  orderHistory('/orderHistory', 'orderHistory'),
  orderDetail('/orderDetail', 'orderDetail'),
  expenseList('/expenses', 'expenseList'),
  expenseAdd('/expense_add', 'expenseAdd'),
  expenseDetail('/expense_detail', 'expenseDetail'),
  checkinList('/checkins', 'checkinList'),
  checkinListShell('/visit', 'checkinListShell'),
  checkinAdd('/checkin_add', 'checkinAdd'),
  checkinDetail('/checkin_detail', 'checkinDetail'),
  ordersDashboard('/orders', 'ordersDashboard'),
  partyDashboard('/parties', 'partyDashboard'),
  addEditParty('/party_add_edit', 'addEditParty'),
  analytics('/analytics', 'analytics');

  const AppRoutes(this.path, this.name);

  final String path;
  final String name;
}
