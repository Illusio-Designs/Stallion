import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/repo/brand_repo.dart';
import '../../data/repo/collection_repo.dart';
import '../../data/repo/color_codes_repo.dart';
import '../../data/repo/frame_color_repo.dart';
import '../../data/repo/frame_material_repo.dart';
import '../../data/repo/frame_type_repo.dart';
import '../../data/repo/lens_color_repo.dart';
import '../../data/repo/lens_material_repo.dart';
import '../../data/repo/products_repo.dart';
import '../../data/repo/shapes_repo.dart';
import '../../utils/get_it_instance.dart';
import 'product_notifier.dart';
import 'product_state.dart';

final productsProvider = StateNotifierProvider<ProductNotifier, ProductState>((
  ref,
) {
  final productsRepo = getIt.get<ProductsRepo>();
  final collectionRepo = getIt.get<CollectionRepo>();
  final colorCodeRepo = getIt.get<ColorCodesRepo>();
  final brandRepo = getIt.get<BrandRepo>();
  final frameColorRepo = getIt.get<FrameColorRepo>();
  final frameMaterialRepo = getIt.get<FrameMaterialRepo>();
  final frameTypeRepo = getIt.get<FrameTypeRepo>();
  final lensColorRepo = getIt.get<LensColorRepo>();
  final lensMaterialRepo = getIt.get<LensMaterialRepo>();
  final shapesRepo = getIt.get<ShapesRepo>();
  return ProductNotifier(
    productsRepo: productsRepo,
    collectionRepo: collectionRepo,
    colorCodeRepo: colorCodeRepo,
    brandRepo: brandRepo,
    frameColorRepo: frameColorRepo,
    frameMaterialRepo: frameMaterialRepo,
    frameTypeRepo: frameTypeRepo,
    lensColorRepo: lensColorRepo,
    lensMaterialRepo: lensMaterialRepo,
    shapesRepo: shapesRepo,
  );
});
