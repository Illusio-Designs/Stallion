import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_screens.dart';
import 'routes.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<StatefulNavigationShellState> shellKey =
    GlobalKey<StatefulNavigationShellState>();

final GoRouter router = GoRouter(
  navigatorKey: navigatorKey,
  initialLocation: AppRoutes.splash.path,
  debugLogDiagnostics: false,
  routes: [
    AppScreens.mainShell,
    AppScreens.profile,
    AppScreens.signin,
    AppScreens.verifyOtp,
    AppScreens.signup,
    AppScreens.splash,
    AppScreens.productDetail,
    AppScreens.tray,
    AppScreens.orderHistory,
    AppScreens.orderDetail,
    AppScreens.expenseList,
    AppScreens.expenseAdd,
    AppScreens.expenseDetail,
    AppScreens.checkinList,
    AppScreens.checkinAdd,
    AppScreens.ordersDashboard,
    AppScreens.partyDashboard,
    AppScreens.addEditParty,
    AppScreens.analytics,
  ],
);
