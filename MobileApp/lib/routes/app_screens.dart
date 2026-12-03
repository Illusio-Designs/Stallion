import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models/order_model.dart';
import '../data/models/party_model.dart';
import '../data/models/product_model.dart';
import '../data/models/salesman_checkins.dart';
import '../data/models/salesman_expense.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/auth/screens/verify_otp_screen.dart';
import '../features/cart/screens/cart_view.dart';
import '../features/cart/screens/order_detail_screen.dart';
import '../features/cart/screens/order_history_screen.dart';
import '../features/checkins/add_edit_checkin_screen.dart';
import '../features/checkins/checkin_list_screen.dart';
import '../features/expenses/expense_add_screen.dart';
import '../features/expenses/expense_detail_screen.dart';
import '../features/expenses/expense_list_screen.dart';
import '../features/home/screens/home_navigation.dart';
import '../features/home/screens/home_view.dart';
import '../features/home/screens/role_fourth_tab_view.dart';
import '../features/orders/orders_dashboard.dart';
import '../features/party/add_edit_party_screen.dart';
import '../features/party/party_dashboard.dart';
import '../features/product/screens/product_detail_screen.dart';
import '../features/profile/screens/profile_view.dart';
import '../features/shop/screens/shop_view.dart';
import '../features/splash/screens/splash_screen.dart';
import '../features/tray/screens/tray_products_view.dart';
import 'router.dart';
import 'routes.dart';

class AppScreens {
  static final splash = GoRoute(
    path: AppRoutes.splash.path,
    name: AppRoutes.splash.name,
    builder: (context, state) => const SplashScreen(),
  );

  static final signin = GoRoute(
    path: AppRoutes.signin.path,
    name: AppRoutes.signin.name,
    builder: (context, state) => const LoginScreen(),
  );

  static final signup = GoRoute(
    path: AppRoutes.signup.path,
    name: AppRoutes.signup.name,
    builder: (context, state) => const SignupScreen(),
  );

  static final mainShell = StatefulShellRoute.indexedStack(
    key: shellKey,
    builder:
        (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return MainShellScreen(navigationShell: navigationShell);
        },
    branches: <StatefulShellBranch>[
      StatefulShellBranch(
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.home.path,
            name: AppRoutes.home.name,
            builder: (BuildContext context, GoRouterState state) {
              return const HomeView();
            },
          ),
        ],
      ),
      StatefulShellBranch(
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.cart.path,
            name: AppRoutes.cart.name,
            builder: (BuildContext context, GoRouterState state) =>
                const CartView(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.shop.path,
            name: AppRoutes.shop.name,
            builder: (BuildContext context, GoRouterState state) =>
                const ShopView(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.checkinListShell.path,
            name: AppRoutes.checkinListShell.name,
            builder: (BuildContext context, GoRouterState state) =>
                const RoleFourthTabView(),
          ),
        ],
      ),
    ],
  );

  static final profile = GoRoute(
    path: AppRoutes.profile.path,
    name: AppRoutes.profile.name,
    builder: (context, state) => const ProfileView(),
  );

  static final verifyOtp = GoRoute(
    path: AppRoutes.verifyOtp.path,
    name: AppRoutes.verifyOtp.name,
    builder: (context, state) => const VerifyOtpScreen(),
    routes: [],
  );

  static final productDetail = GoRoute(
    path: AppRoutes.productDetail.path,
    name: AppRoutes.productDetail.name,
    builder: (context, state) {
      final extra = state.extra as Map<String, dynamic>?;
      final products = extra?['products'] as List<ProductModel>? ?? [];
      final collectionName = extra?['collectionName'] as String? ?? '';
      return ProductDetailScreen(
        products: products,
        collectionName: collectionName,
      );
    },
  );

  static final orderHistory = GoRoute(
    path: AppRoutes.orderHistory.path,
    name: AppRoutes.orderHistory.name,
    builder: (context, state) => const OrderHistoryScreen(),
  );

  static final tray = GoRoute(
    path: AppRoutes.tray.path,
    name: AppRoutes.tray.name,
    builder: (context, state) => const TrayProductsView(),
  );

  static final orderDetail = GoRoute(
    path: AppRoutes.orderDetail.path,
    name: AppRoutes.orderDetail.name,
    builder: (context, state) {
      final order = state.extra as OrderModel?;
      if (order == null) {
        return const Scaffold(body: Center(child: Text('Order not found')));
      }
      return OrderDetailScreen(order: order);
    },
  );

  static final expenseList = GoRoute(
    path: AppRoutes.expenseList.path,
    name: AppRoutes.expenseList.name,
    builder: (context, state) => const ExpenseListScreen(),
  );

  static final expenseAdd = GoRoute(
    path: AppRoutes.expenseAdd.path,
    name: AppRoutes.expenseAdd.name,
    builder: (context, state) {
      final expense = state.extra as SalesmanExpenseModel?;
      return ExpenseAddScreen(expense: expense);
    },
  );

  static final expenseDetail = GoRoute(
    path: AppRoutes.expenseDetail.path,
    name: AppRoutes.expenseDetail.name,
    builder: (context, state) {
      final expense = state.extra as SalesmanExpenseModel?;
      if (expense == null) {
        return const Scaffold(body: Center(child: Text('Expense not found')));
      }
      return ExpenseDetailScreen(expense: expense);
    },
  );

  static final checkinList = GoRoute(
    path: AppRoutes.checkinList.path,
    name: AppRoutes.checkinList.name,
    builder: (context, state) => const CheckinListScreen(),
  );

  static final checkinAdd = GoRoute(
    path: AppRoutes.checkinAdd.path,
    name: AppRoutes.checkinAdd.name,
    builder: (context, state) {
      final checkin = state.extra as SalesmanCheckInModel?;
      return AddEditCheckinScreen(checkin: checkin);
    },
  );

  static final ordersDashboard = GoRoute(
    path: AppRoutes.ordersDashboard.path,
    name: AppRoutes.ordersDashboard.name,
    builder: (context, state) => const OrdersDashboard(),
  );

  static final partyDashboard = GoRoute(
    path: AppRoutes.partyDashboard.path,
    name: AppRoutes.partyDashboard.name,
    builder: (context, state) => const PartyDashboard(),
  );

  static final addEditParty = GoRoute(
    path: AppRoutes.addEditParty.path,
    name: AppRoutes.addEditParty.name,
    builder: (context, state) {
      final party = state.extra as PartyModel?;
      return AddEditPartyScreen(editParty: party);
    },
  );

  static final analytics = GoRoute(
    path: AppRoutes.analytics.path,
    name: AppRoutes.analytics.name,
    builder: (context, state) => const AnalyticsScreen(),
  );
}
