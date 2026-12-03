import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/product_model.dart';
import '../../../domain/cart/cart_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';
import '../../../widgets/buttons/primary_button.dart';
import '../widgets/product_detail_card.dart';

class ProductDetailScreen extends StatefulHookConsumerWidget {
  final List<ProductModel> products;
  final String collectionName;

  const ProductDetailScreen({
    super.key,
    required this.products,
    required this.collectionName,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      ProductDetailScreenState();
}

class ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).loadCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final variantCount = widget.products.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _BreadcrumbBar(
                            collectionName: widget.collectionName,
                            onNavigateBack: () => context.pop(),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.collectionName,
                            style: AppTypography.h5SemiBold.copyWith(
                              color: AppColors.text,
                            ),
                            textAlign: TextAlign.left,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$variantCount color variant${variantCount == 1 ? '' : 's'} available',
                            style: AppTypography.b5Regular.copyWith(
                              color: AppColors.textMuted,
                            ),
                            textAlign: TextAlign.left,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final wide =
                          constraints.crossAxisExtent >= Breakpoints.phone;
                      if (wide) {
                        return SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 0.68,
                              ),
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            return ProductDetailCard(
                              product: widget.products[index],
                              isCompact: true,
                            );
                          }, childCount: widget.products.length),
                        );
                      }
                      return SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: ProductDetailCard(
                              product: widget.products[index],
                              isCompact: false,
                            ),
                          );
                        }, childCount: widget.products.length),
                      );
                    },
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
          _BottomActionBar(
            cartItemCount: cartState.totalItems,
            onGoToCart: () {
              RouterHelper.go(context, AppRoutes.cart.name);
            },
          ),
        ],
      ),
    );
  }
}

class _BreadcrumbBar extends StatelessWidget {
  final String collectionName;
  final VoidCallback onNavigateBack;

  const _BreadcrumbBar({
    required this.collectionName,
    required this.onNavigateBack,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      children: [
        _BreadcrumbLink(label: 'Home', onTap: onNavigateBack),
        const _BreadcrumbSeparator(),
        _BreadcrumbLink(label: 'Shop', onTap: onNavigateBack),
        const _BreadcrumbSeparator(),
        Text(
          collectionName,
          style: AppTypography.b5Medium.copyWith(color: AppColors.text),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _BreadcrumbLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _BreadcrumbLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Text(
            label,
            style: AppTypography.b5Regular.copyWith(color: AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}

class _BreadcrumbSeparator extends StatelessWidget {
  const _BreadcrumbSeparator();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.chevron_right,
      size: 16,
      color: AppColors.textSubtle,
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final int cartItemCount;
  final VoidCallback onGoToCart;

  const _BottomActionBar({
    required this.cartItemCount,
    required this.onGoToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppCardDecoration.shadow,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _CartSummaryBadge(itemCount: cartItemCount),
            const SizedBox(width: 16),
            Expanded(
              child: PrimaryButton(
                text: cartItemCount > 0
                    ? 'Go to cart ($cartItemCount)'
                    : 'Go to cart',
                onPressed: onGoToCart,
                borderRadius: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartSummaryBadge extends StatelessWidget {
  final int itemCount;

  const _CartSummaryBadge({required this.itemCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.grey50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                size: 22,
                color: AppColors.text,
              ),
              if (itemCount > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      itemCount > 99 ? '99+' : '$itemCount',
                      textAlign: TextAlign.center,
                      style: AppTypography.c1Medium.copyWith(
                        color: AppColors.textOnPrimary,
                        fontSize: 10,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          Text(
            itemCount == 0 ? 'Cart' : '$itemCount items',
            style: AppTypography.b5Medium.copyWith(color: AppColors.text),
          ),
        ],
      ),
    );
  }
}
