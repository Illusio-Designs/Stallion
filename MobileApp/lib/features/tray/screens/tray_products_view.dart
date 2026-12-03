import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/repo/salesman_tray_repo.dart';
import '../../../domain/product/product_provider.dart';
import '../../../domain/tray/tray_provider.dart';
import '../../../domain/user/user_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/extension/list_utility.dart';
import '../../../utils/get_it_instance.dart';
import '../../../utils/product_image_url.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';

class TrayProductsView extends ConsumerStatefulWidget {
  const TrayProductsView({super.key});

  @override
  ConsumerState<TrayProductsView> createState() => _TrayProductsViewState();
}

class _TrayProductsViewState extends ConsumerState<TrayProductsView> {
  String? _trayName;
  String? _trayId;
  bool _traysLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTray());
  }

  Future<void> _loadTray() async {
    final salesmanId = ref.read(userProvider).salesman?.salesmanId;
    if (salesmanId == null || salesmanId.isEmpty) {
      if (mounted) {
        setState(() {
          _trayName = null;
          _trayId = null;
          _traysLoading = false;
        });
      }
      return;
    }
    final repo = getIt.get<SalesmanTrayRepo>();
    final trayWithDetails = await repo.getSalesmanTray(salesmanId);
    if (mounted) {
      setState(() {
        _traysLoading = false;
        if (trayWithDetails != null) {
          _trayId = trayWithDetails.trayId;
          _trayName =
              trayWithDetails.tray?.trayName ??
              'Tray ${trayWithDetails.trayId.substring(0, 8)}...';
          ref
              .read(trayProvider.notifier)
              .loadTrayProducts(trayWithDetails.trayId);
        } else {
          _trayId = null;
          _trayName = null;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final trayState = ref.watch(trayProvider);
    final trayProducts = trayState.trayProducts;
    final isLoading = trayState.isLoading;
    final products = ref.watch(productsProvider).products;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Text(
                    'Tray Products',
                    style: AppTypography.b5Regular.copyWith(
                      color: AppColors.text,
                    ),
                  ),
                ),
                if (_traysLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(color: AppColors.text),
                    ),
                  )
                else if (_trayId == null || _trayName == null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: AppColors.textSubtle,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No tray assigned',
                            style: AppTypography.b3Medium.copyWith(
                              color: AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppCardDecoration.padding),
                      decoration: AppCardDecoration.decoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tray Summary',
                            style: AppTypography.h5Bold.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _trayName!,
                            style: AppTypography.b4Medium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isLoading && trayProducts.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: AppColors.text),
                      ),
                    )
                  else if (trayProducts.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'No products in this tray',
                          style: AppTypography.b5Regular.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Products (${trayProducts.length})',
                            style: AppTypography.b4Bold.copyWith(
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...trayProducts.map((item) {
                            final product = products.firstWhereOrNull(
                              (p) => p.productId == item.productId,
                            );
                            final imageUrl =
                                product != null &&
                                    product.imageUrls != null &&
                                    product.imageUrls!.isNotEmpty
                                ? productImageUrl(product.imageUrls!.first)
                                : null;
                            final name =
                                product?.modelNo ??
                                (item.productId.length > 8
                                    ? 'Product ${item.productId.substring(0, 8)}...'
                                    : 'Product');
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Container(
                                padding: const EdgeInsets.all(
                                  AppCardDecoration.paddingCompact,
                                ),
                                decoration: AppCardDecoration.decoration(),
                                child: _TrayProductItemWidget(
                                  imageUrl: imageUrl,
                                  name: name,
                                  quantity: item.qty,
                                  status: item.status,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrayProductItemWidget extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final int quantity;
  final String status;

  const _TrayProductItemWidget({
    this.imageUrl,
    required this.name,
    required this.quantity,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: AppColors.grey100,
            image: imageUrl != null
                ? DecorationImage(
                    image: NetworkImage(imageUrl!),
                    fit: BoxFit.contain,
                  )
                : null,
          ),
          child: imageUrl == null
              ? const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.grey400,
                )
              : null,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTypography.b5Medium.copyWith(
                  color: AppColors.primary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Qty: $quantity',
                    style: AppTypography.b5Regular.copyWith(
                      color: AppColors.grey700,
                    ),
                  ),
                  Text(
                    status,
                    style: AppTypography.b5Bold.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
