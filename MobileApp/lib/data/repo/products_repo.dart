import '../../domain/services/shared_pref_service.dart';
import '../api/api_task.dart';
import '../api/product_api_service.dart';
import '../models/collection_model.dart';
import '../models/product_filter_model.dart';
import '../models/product_model.dart';

class PaginatedProductsResult {
  final List<ProductModel> products;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final bool hasMore;

  PaginatedProductsResult({
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.hasMore,
  });
}

class ProductsRepo {
  final SharedPrefService sharedPrefService;
  final ProductApiService productsApiService;
  ProductsRepo({
    required this.sharedPrefService,
    required this.productsApiService,
  });

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  List<ProductModel> _filterProducts = [];
  List<ProductModel> get filterProducts => _filterProducts;

  List<ProductModel> _featuredProducts = [];
  List<ProductModel> get featuredProducts => _featuredProducts;

  final Map<String, List<ProductModel>> _productsByCollection = {};
  Map<String, List<ProductModel>> get productsByCollection =>
      _productsByCollection;

  // Pagination state
  int _currentPage = 1;
  int get currentPage => _currentPage;

  int _totalPages = 1;
  int get totalPages => _totalPages;

  int _totalItems = 0;
  int get totalItems => _totalItems;

  bool _hasMore = false;
  bool get hasMore => _hasMore;

  static const int defaultLimit = 10;

  Future<PaginatedProductsResult> getProducts({
    ProductFilterModel? productFilterModel,
    int page = 1,
    int limit = defaultLimit,
    bool appendResults = false,
  }) async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return PaginatedProductsResult(
        products: _products,
        currentPage: _currentPage,
        totalPages: _totalPages,
        totalItems: _totalItems,
        hasMore: _hasMore,
      );
    }
    final response = await productsApiService.getProducts(
      accessToken: accessToken,
      page: page,
      limit: limit,
      productFilterModel: productFilterModel ?? const ProductFilterModel(),
    );
    if (response.status == ApiStatus.success && response.data != null) {
      final paginated = response.data!;
      if (appendResults && page > 1) {
        _products = [..._products, ...paginated.data];
      } else {
        _products = paginated.data;
      }
      _currentPage = paginated.pagination.page;
      _totalPages = paginated.pagination.totalPages;
      _totalItems = paginated.pagination.total;
      _hasMore = paginated.pagination.hasMore;

      return PaginatedProductsResult(
        products: _products,
        currentPage: _currentPage,
        totalPages: _totalPages,
        totalItems: _totalItems,
        hasMore: _hasMore,
      );
    } else {
      _errorMessage = response.errorMessage;
      return PaginatedProductsResult(
        products: _products,
        currentPage: _currentPage,
        totalPages: _totalPages,
        totalItems: _totalItems,
        hasMore: _hasMore,
      );
    }
  }

  Future<List<ProductModel>> getFilterProducts() async {
    final accessToken = await sharedPrefService.getAccessToken();
    if (accessToken.isEmpty) {
      _errorMessage = 'Access token is empty';
      return _filterProducts;
    }
    final response = await productsApiService.getProducts(
      accessToken: accessToken,
      page: 1,
      limit: defaultLimit,
      productFilterModel: const ProductFilterModel(),
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _filterProducts = response.data!.data;
      return _filterProducts;
    } else {
      _errorMessage = response.errorMessage;
      return _filterProducts;
    }
  }

  void resetPagination() {
    _currentPage = 1;
    _totalPages = 1;
    _totalItems = 0;
    _hasMore = false;
    _products = [];
  }

  Future<List<ProductModel>> getFeaturedProducts({
    String? collectionId,
    List<CollectionModel>? collections,
  }) async {
    final response = await productsApiService.getFeaturedProducts(
      collectionId: collectionId ?? 'all',
    );
    if (response.status == ApiStatus.success && response.data != null) {
      _featuredProducts = response.data!;
      _bufferProductsByCollection(_featuredProducts, collections ?? []);
      return _featuredProducts;
    } else {
      _errorMessage = response.errorMessage;
      return _featuredProducts;
    }
  }

  void _bufferProductsByCollection(
    List<ProductModel> products,
    List<CollectionModel> collections,
  ) {
    _productsByCollection.clear();

    // Create a map from collection ID to collection name for quick lookup
    final collectionIdToName = {
      for (var collection in collections)
        collection.collectionId: collection.collectionName,
    };

    // Store all products (including duplicates) in 'All'
    _productsByCollection['All'] = products;

    // Track which modelNos have been added to each collection
    final Map<String, Set<String>> modelNosByCollection = {};

    // Process each product
    for (var product in products) {
      if (product.collectionId != null) {
        final collectionName = collectionIdToName[product.collectionId];
        if (collectionName != null) {
          // Initialize the set for this collection if it doesn't exist
          modelNosByCollection.putIfAbsent(collectionName, () => <String>{});

          // Check if we've already added a product with this modelNo to this collection
          if (!modelNosByCollection[collectionName]!.contains(
            product.modelNo,
          )) {
            // First occurrence of this modelNo for this collection - add it
            _productsByCollection
                .putIfAbsent(collectionName, () => [])
                .add(product);
            modelNosByCollection[collectionName]!.add(product.modelNo);
          }
          // If duplicate modelNo, it's already in 'All', so we skip adding it to the collection
        }
      }
    }
  }
}
