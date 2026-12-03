import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/product_model.dart';
import '../../../domain/product/product_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/buttons/primary_button.dart';
import '../../home/widgets/product_card.dart';
import '../widgets/filter_sidebar.dart';

class ShopView extends StatefulHookConsumerWidget {
  const ShopView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ShopViewState();
}

class _ShopViewState extends ConsumerState<ShopView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(productsProvider.notifier).getProducts(null);
    });

    // Add scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      ref.read(productsProvider.notifier).loadNextPage();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    // Trigger load when 200 pixels from bottom
    return currentScroll >= (maxScroll - 200);
  }

  void _showFilterSidebar() {
    final currentFilter = ref.read(productsProvider).currentFilter;
    showFilterSidebar(
      context,
      initialFilter: currentFilter,
      onApplyFilter: (filter) {
        ref.read(productsProvider.notifier).applyFilter(filter);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productsProvider);
    final products = productState.products;
    final isLoading = productState.isLoading;
    final hasMore = productState.hasMore;
    final currentFilter = productState.currentFilter;

    // Filter to show only unique products by modelNo (keep first occurrence)
    final uniqueProducts = <ProductModel>[];
    final seenModelNos = <String>{};
    for (var product in products) {
      if (!seenModelNos.contains(product.modelNo)) {
        uniqueProducts.add(product);
        seenModelNos.add(product.modelNo);
      }
    }

    final columns = context.productColumns();

    return SingleChildScrollView(
      controller: _scrollController,
      child: ResponsiveContent(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Home > Shop',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      if (currentFilter != null && currentFilter.hasFilters)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary400,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.filter_list,
                                size: 14,
                                color: AppColors.textOnPrimary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Active',
                                style: AppTypography.c1Medium.copyWith(
                                  color: AppColors.textOnPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () {
                                  ref
                                      .read(productsProvider.notifier)
                                      .clearFilter();
                                },
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: AppColors.textOnPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      PrimaryButton(
                        text: 'Filter',
                        onPressed: _showFilterSidebar,
                        borderRadius: 12,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isLoading && products.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: AppColors.text),
                ),
              ),

            if (!isLoading && products.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.search_off,
                        size: 64,
                        color: AppColors.textSubtle,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No products found',
                        style: AppTypography.b3Medium.copyWith(
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try adjusting your filters',
                        style: AppTypography.b5Regular.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      if (currentFilter != null && currentFilter.hasFilters)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: TextButton(
                            onPressed: () {
                              ref.read(productsProvider.notifier).clearFilter();
                            },
                            child: Text(
                              'Clear Filters',
                              style: AppTypography.b5Medium.copyWith(
                                color: AppColors.primary400,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  for (int i = 0; i < uniqueProducts.length; i += columns)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [
                            for (int c = 0; c < columns; c++)
                              Expanded(
                                child: i + c < uniqueProducts.length
                                    ? ProductCard(
                                        product: uniqueProducts[i + c],
                                      )
                                    : const SizedBox.shrink(),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            if (isLoading && uniqueProducts.isNotEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(color: AppColors.text),
                ),
              ),

            if (hasMore && !isLoading && uniqueProducts.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Scroll for more...',
                    style: AppTypography.c1Regular.copyWith(
                      color: AppColors.textSubtle,
                    ),
                  ),
                ),
              ),

            if (!hasMore && uniqueProducts.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No more products',
                    style: AppTypography.c1Regular.copyWith(
                      color: AppColors.textSubtle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
