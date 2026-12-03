import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/user_roles.dart';
import '../../../domain/product/product_provider.dart';
import '../../../domain/user/user_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/image_asset_paths.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/buttons/primary_button.dart';
import 'distributor_home_screen.dart';
import 'salesman_home_screen.dart';

class HomeView extends StatefulHookConsumerWidget {
  const HomeView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(productsProvider.notifier).getCollections();
      ref.read(productsProvider.notifier).getProducts(null);
      ref.read(productsProvider.notifier).getFeaturedProducts();
      ref.read(productsProvider.notifier).getColorCodes();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    // Role dashboards own their scroll view — avoid nesting scrollables.
    if (user.role == UserRoles.salesman) {
      return const SalesmanHomeScreen();
    }
    if (user.role == UserRoles.distributor || user.role == UserRoles.party) {
      return const DistributorHomeScreen();
    }

    return SingleChildScrollView(child: _HeroSection());
  }
}

class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final height = context.isLandscape
        ? context.screenHeight.clamp(280.0, 360.0)
        : 400.0;

    return Container(
      constraints: BoxConstraints(minHeight: height),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(ImageAssetPaths.ladyGlassImage),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withAlpha(200),
              AppColors.primary.withAlpha(230),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ResponsiveContent(
            maxWidth: 720,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bulk Safety Goggles Supply For Industries & Enterprises',
                  style: AppTypography.h3Bold.copyWith(
                    color: AppColors.textOnPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Certified eye protection solutions for businesses, delivered at scale with competitive pricing and reliable supply chain support.',
                  style: AppTypography.b4Regular.copyWith(
                    color: AppColors.textOnPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  text: 'SHOP NOW',
                  onPressed: () {
                    // Handle shop now
                  },
                  borderRadius: 12,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
