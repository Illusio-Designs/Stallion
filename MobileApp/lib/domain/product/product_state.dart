import 'package:equatable/equatable.dart';

import '../../data/models/brand_model.dart';
import '../../data/models/collection_model.dart';
import '../../data/models/color_code_model.dart';
import '../../data/models/frame_color_model.dart';
import '../../data/models/frame_material_model.dart';
import '../../data/models/frame_type_model.dart';
import '../../data/models/lens_color_model.dart';
import '../../data/models/lens_material_model.dart';
import '../../data/models/product_filter_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/shape_model.dart';
import '../../data/repo/collection_repo.dart';
import '../../data/repo/products_repo.dart';

class ProductState extends Equatable {
  final List<ProductModel> products;
  final List<ProductModel> featuredProducts;
  final List<CollectionModel> collections;
  final String errorMessage;
  final Map<String, List<ProductModel>> productsByCollection;
  final List<ColorCodeModel> colorCodes;
  final List<BrandModel> brands;
  final List<FrameColorModel> frameColors;
  final List<FrameMaterialModel> frameMaterials;
  final List<FrameTypeModel> frameTypes;
  final List<LensColorModel> lensColors;
  final List<LensMaterialModel> lensMaterials;
  final List<ShapeModel> shapes;

  // Pagination fields
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final bool hasMore;
  final bool isLoading;
  final ProductFilterModel? currentFilter;

  const ProductState({
    this.products = const [],
    this.featuredProducts = const [],
    this.collections = const [],
    this.errorMessage = '',
    this.productsByCollection = const {},
    this.colorCodes = const [],
    this.brands = const [],
    this.frameColors = const [],
    this.frameMaterials = const [],
    this.frameTypes = const [],
    this.lensColors = const [],
    this.lensMaterials = const [],
    this.shapes = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.currentFilter,
  });

  ProductState copyWith({
    List<ProductModel>? products,
    List<ProductModel>? featuredProducts,
    List<CollectionModel>? collections,
    String? errorMessage,
    Map<String, List<ProductModel>>? productsByCollection,
    List<ColorCodeModel>? colorCodes,
    List<BrandModel>? brands,
    List<FrameColorModel>? frameColors,
    List<FrameMaterialModel>? frameMaterials,
    List<FrameTypeModel>? frameTypes,
    List<LensColorModel>? lensColors,
    List<LensMaterialModel>? lensMaterials,
    List<ShapeModel>? shapes,
    int? currentPage,
    int? totalPages,
    int? totalItems,
    bool? hasMore,
    bool? isLoading,
    ProductFilterModel? currentFilter,
    bool clearFilter = false,
  }) {
    return ProductState(
      products: products ?? this.products,
      featuredProducts: featuredProducts ?? this.featuredProducts,
      collections: collections ?? this.collections,
      errorMessage: errorMessage ?? this.errorMessage,
      productsByCollection: productsByCollection ?? this.productsByCollection,
      colorCodes: colorCodes ?? this.colorCodes,
      brands: brands ?? this.brands,
      frameColors: frameColors ?? this.frameColors,
      frameMaterials: frameMaterials ?? this.frameMaterials,
      frameTypes: frameTypes ?? this.frameTypes,
      lensColors: lensColors ?? this.lensColors,
      lensMaterials: lensMaterials ?? this.lensMaterials,
      shapes: shapes ?? this.shapes,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalItems: totalItems ?? this.totalItems,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      currentFilter: clearFilter ? null : (currentFilter ?? this.currentFilter),
    );
  }

  factory ProductState.fromRepo(
    ProductsRepo productsRepo,
    CollectionRepo collectionRepo, {
    int currentPage = 1,
    int totalPages = 1,
    int totalItems = 0,
    bool hasMore = false,
    ProductFilterModel? currentFilter,
  }) {
    return ProductState(
      products: productsRepo.products,
      featuredProducts: productsRepo.featuredProducts,
      collections: collectionRepo.collections,
      errorMessage: productsRepo.errorMessage,
      productsByCollection: productsRepo.productsByCollection,
      currentPage: currentPage,
      totalPages: totalPages,
      totalItems: totalItems,
      hasMore: hasMore,
      currentFilter: currentFilter,
    );
  }

  @override
  List<Object?> get props => [
        products,
        featuredProducts,
        collections,
        errorMessage,
        productsByCollection,
        colorCodes,
        brands,
        frameColors,
        frameMaterials,
        frameTypes,
        lensColors,
        lensMaterials,
        shapes,
        currentPage,
        totalPages,
        totalItems,
        hasMore,
        isLoading,
        currentFilter,
      ];

  @override
  String toString() {
    return 'ProductState(products: ${products.length}, featuredProducts: ${featuredProducts.length}, collections: ${collections.length}, errorMessage: $errorMessage, currentPage: $currentPage, totalPages: $totalPages, hasMore: $hasMore)';
  }
}
