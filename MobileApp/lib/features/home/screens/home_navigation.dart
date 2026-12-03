import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/user_roles.dart';
import '../../../domain/cart/cart_provider.dart';
import '../../../domain/user/user_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/logger.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';
import '../../../widgets/dialogs/confirmation_dialog.dart';
import '../widgets/app_bar_profile_trail.dart';
import '../widgets/distributor_drawer.dart';
import '../widgets/party_drawer.dart';
import '../widgets/salesman_drawer.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    var role = ref.watch(userProvider).role;
    final cartCount = ref.watch(cartProvider).totalItems;
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        logger.d('didPop: $didPop');
        if (didPop) {
          ConfirmationDialog.show(
            context: context,
            message: 'Are you sure you want to exit?',
            primaryButtonText: 'Yes',
            onPrimaryButtonPressed: () {
              exit(0);
            },
            secondaryButtonText: 'No',
            onSecondaryButtonPressed: () {
              Navigator.of(context).pop();
            },
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        appBar: CommonAppBar.getAppBar(
          context,
          hideBackButton: widget.navigationShell.currentIndex == 0,
          leading: _hamburgerButton(context, role),
          trailWidget: const AppBarProfileTrail(),
        ),
        drawer: _getDrawer(role),
        body: Padding(
          // Keep Home / Cart / Shop content above the floating nav
          // so actions like Checkout stay fully tappable.
          padding: EdgeInsets.only(
            bottom: FloatingNavMetrics.clearance(context),
          ),
          child: widget.navigationShell,
        ),
        bottomNavigationBar: _FloatingCapsuleBottomBar(
          currentIndex: _bottomNavIndex(
            widget.navigationShell.currentIndex,
            role,
          ),
          cartCount: cartCount,
          role: role,
          onTap: (index) => _onBottomNavTap(index, role),
        ),
      ),
    );
  }

  static int _bottomNavTabCount(UserRoles? role) {
    if (role == UserRoles.salesman || role == UserRoles.distributor) {
      return 4;
    }
    return 3;
  }

  /// Bottom nav covers Home / Cart / Shop, plus Visit or Order by role.
  static int _bottomNavIndex(int shellIndex, UserRoles? role) {
    final tabCount = _bottomNavTabCount(role);
    return shellIndex < tabCount ? shellIndex : -1;
  }

  void _onBottomNavTap(int index, UserRoles? role) {
    final shell = widget.navigationShell;
    final tabCount = _bottomNavTabCount(role);
    if (index < 0 || index >= tabCount) {
      return;
    }

    HapticFeedback.selectionClick();

    if (shell.currentIndex == index) {
      shell.goBranch(index, initialLocation: true);
      return;
    }

    shell.goBranch(index);
  }

  Widget? _hamburgerButton(BuildContext context, UserRoles? role) {
    if (role == UserRoles.salesman ||
        role == UserRoles.distributor ||
        role == UserRoles.party) {
      return Builder(
        builder: (ctx) {
          return IconButton(
            onPressed: () {
              Scaffold.of(ctx).openDrawer();
            },
            icon: const Icon(Icons.menu, color: AppColors.text),
          );
        },
      );
    }
    return null;
  }

  Widget? _getDrawer(UserRoles? role) {
    if (role == UserRoles.salesman) {
      return const SalesmanDrawer();
    } else if (role == UserRoles.distributor) {
      return const DistributorDrawer();
    } else if (role == UserRoles.party) {
      return const PartyDrawer();
    }
    return null;
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool showCartBadge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.showCartBadge = false,
  });
}

/// Bottom nav clearance when [Scaffold.extendBody] is true.
class FloatingNavMetrics {
  FloatingNavMetrics._();

  static const double barContentHeight = 8 + 12 + 8 + 56 + 8;

  static double clearance(BuildContext context) {
    return MediaQuery.viewPaddingOf(context).bottom + barContentHeight;
  }
}

class _FloatingCapsuleBottomBar extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final UserRoles? role;
  final void Function(int) onTap;

  const _FloatingCapsuleBottomBar({
    required this.currentIndex,
    required this.cartCount,
    required this.role,
    required this.onTap,
  });

  static const _homeItem = _NavItem(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'Home',
  );

  static const _cartItem = _NavItem(
    icon: Icons.shopping_cart_outlined,
    activeIcon: Icons.shopping_cart_rounded,
    label: 'Cart',
    showCartBadge: true,
  );

  static const _shopItem = _NavItem(
    icon: Icons.shopping_bag_outlined,
    activeIcon: Icons.shopping_bag_rounded,
    label: 'Shop',
  );

  static const _visitItem = _NavItem(
    icon: Icons.location_on_outlined,
    activeIcon: Icons.location_on_rounded,
    label: 'Visit',
  );

  static const _orderItem = _NavItem(
    icon: Icons.receipt_long_outlined,
    activeIcon: Icons.receipt_long_rounded,
    label: 'Order',
  );

  List<_NavItem> get _items {
    final items = [_homeItem, _cartItem, _shopItem];
    if (role == UserRoles.salesman) {
      items.add(_visitItem);
    } else if (role == UserRoles.distributor) {
      items.add(_orderItem);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: DecoratedBox(
          decoration: AppCardDecoration.decoration(
            radiusOverride: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / _items.length;
                final activeIndex =
                    currentIndex >= 0 && currentIndex < _items.length
                    ? currentIndex
                    : null;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (activeIndex != null)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        left: activeIndex * itemWidth + 2,
                        width: itemWidth - 4,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.primary50,
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    Row(
                      children: List.generate(_items.length, (index) {
                        final item = _items[index];
                        return Expanded(
                          child: _CapsuleNavButton(
                            item: item,
                            active: currentIndex == index,
                            badgeCount: item.showCartBadge ? cartCount : 0,
                            onTap: () => onTap(index),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CapsuleNavButton extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  const _CapsuleNavButton({
    required this.item,
    required this.active,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = active ? AppColors.primary : AppColors.textSubtle;
    final labelColor = active ? AppColors.text : AppColors.textMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: AppColors.primary50,
        highlightColor: AppColors.primary50.withValues(alpha: 0.6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: active ? 1.05 : 1,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Icon(
                        active ? item.activeIcon : item.icon,
                        key: ValueKey(active),
                        size: 24,
                        color: iconColor,
                      ),
                    ),
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -10,
                      top: -4,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.surface,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: AppTypography.c2Bold.copyWith(
                            color: AppColors.textOnPrimary,
                            fontSize: 10,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                style: (active
                        ? AppTypography.c2Bold
                        : AppTypography.c2Medium)
                    .copyWith(color: labelColor, height: 1.1),
                child: Text(item.label, maxLines: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
