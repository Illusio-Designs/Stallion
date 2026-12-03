import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/product_filter_model.dart';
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
import 'product_state.dart';

class ProductNotifier extends StateNotifier<ProductState> {
  final ProductsRepo productsRepo;
  final CollectionRepo collectionRepo;
  final ColorCodesRepo colorCodeRepo;
  final BrandRepo brandRepo;
  final FrameColorRepo frameColorRepo;
  final FrameMaterialRepo frameMaterialRepo;
  final FrameTypeRepo frameTypeRepo;
  final LensColorRepo lensColorRepo;
  final LensMaterialRepo lensMaterialRepo;
  final ShapesRepo shapesRepo;

  ProductNotifier({
    required this.productsRepo,
    required this.collectionRepo,
    required this.colorCodeRepo,
    required this.brandRepo,
    required this.frameColorRepo,
    required this.frameMaterialRepo,
    required this.frameTypeRepo,
    required this.lensColorRepo,
    required this.lensMaterialRepo,
    required this.shapesRepo,
  }) : super(const ProductState());

  Future<void> getColorCodes() async {
    await colorCodeRepo.getColorCodes();
    state = state.copyWith(colorCodes: colorCodeRepo.colorCodes);
  }

  Future<void> getProducts(
    ProductFilterModel? productFilterModel, {
    int page = 1,
    int limit = ProductsRepo.defaultLimit,
    bool resetList = true,
  }) async {
    // Set loading state
    state = state.copyWith(isLoading: true);

    final result = await productsRepo.getProducts(
      productFilterModel: productFilterModel,
      page: page,
      limit: limit,
      appendResults: !resetList,
    );

    state = ProductState.fromRepo(
      productsRepo,
      collectionRepo,
      currentPage: result.currentPage,
      totalPages: result.totalPages,
      totalItems: result.totalItems,
      hasMore: result.hasMore,
      currentFilter: productFilterModel,
    ).copyWith(
      colorCodes: state.colorCodes,
      brands: state.brands,
      frameColors: state.frameColors,
      frameMaterials: state.frameMaterials,
      frameTypes: state.frameTypes,
      lensColors: state.lensColors,
      lensMaterials: state.lensMaterials,
      shapes: state.shapes,
      isLoading: false,
    );
  }

  /// Load next page of products with current filter
  Future<void> loadNextPage() async {
    if (!state.hasMore || state.isLoading) return;

    await getProducts(
      state.currentFilter,
      page: state.currentPage + 1,
      resetList: false,
    );
  }

  /// Apply filter and reset to page 1
  Future<void> applyFilter(ProductFilterModel? filter) async {
    productsRepo.resetPagination();
    await getProducts(filter, page: 1, resetList: true);
  }

  /// Clear all filters and reset products
  Future<void> clearFilter() async {
    productsRepo.resetPagination();
    await getProducts(null, page: 1, resetList: true);
  }

  Future<void> getFeaturedProducts({String? collectionId}) async {
    await productsRepo.getFeaturedProducts(
      collectionId: collectionId,
      collections: collectionRepo.collections,
    );
    state = ProductState.fromRepo(
      productsRepo,
      collectionRepo,
      currentPage: state.currentPage,
      totalPages: state.totalPages,
      totalItems: state.totalItems,
      hasMore: state.hasMore,
      currentFilter: state.currentFilter,
    ).copyWith(
      colorCodes: state.colorCodes,
      brands: state.brands,
      frameColors: state.frameColors,
      frameMaterials: state.frameMaterials,
      frameTypes: state.frameTypes,
      lensColors: state.lensColors,
      lensMaterials: state.lensMaterials,
      shapes: state.shapes,
    );
  }

  Future<void> getCollections() async {
    final collections = await collectionRepo.getCollections();
    state = state.copyWith(collections: collections);
  }

  Future<void> getBrands() async {
    final brands = await brandRepo.getBrands();
    state = state.copyWith(brands: brands);
  }

  Future<void> getFrameColors() async {
    final frameColors = await frameColorRepo.getFrameColors();
    state = state.copyWith(frameColors: frameColors);
  }

  Future<void> getFrameMaterials() async {
    final frameMaterials = await frameMaterialRepo.getFrameMaterials();
    state = state.copyWith(frameMaterials: frameMaterials);
  }

  Future<void> getFrameTypes() async {
    final frameTypes = await frameTypeRepo.getFrameTypes();
    state = state.copyWith(frameTypes: frameTypes);
  }

  Future<void> getLensColors() async {
    final lensColors = await lensColorRepo.getLensColors();
    state = state.copyWith(lensColors: lensColors);
  }

  Future<void> getLensMaterials() async {
    final lensMaterials = await lensMaterialRepo.getLensMaterials();
    state = state.copyWith(lensMaterials: lensMaterials);
  }

  Future<void> getShapes() async {
    final shapes = await shapesRepo.getShapes();
    state = state.copyWith(shapes: shapes);
  }
}
