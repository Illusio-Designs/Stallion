import 'package:get_it/get_it.dart';

import '../data/api/auth_api_service.dart';
import '../data/api/brand_api_service.dart';
import '../data/api/city_api_service.dart';
import '../data/api/collection_api_service.dart';
import '../data/api/color_code_api_service.dart';
import '../data/api/countries_api_service.dart';
import '../data/api/distributor_api_service.dart';
import '../data/api/event_api_service.dart';
import '../data/api/frame_color_api_service.dart';
import '../data/api/frame_material_api_service.dart';
import '../data/api/frame_type_api_service.dart';
import '../data/api/lens_color_api_service.dart';
import '../data/api/lens_material_api_service.dart';
import '../data/api/offer_api_service.dart';
import '../data/api/order_api_service.dart';
import '../data/api/parties_api_service.dart';
import '../data/api/product_api_service.dart';
import '../data/api/roles_api_service.dart';
import '../data/api/salesman_api_service.dart';
import '../data/api/salesman_checkin_api_service.dart';
import '../data/api/salesman_expense_api_service.dart';
import '../data/api/salesman_target_api_service.dart';
import '../data/api/salesman_tray_api_service.dart';
import '../data/api/shapes_api_service.dart';
import '../data/api/state_api_service.dart';
import '../data/api/trays_api_service.dart';
import '../data/api/user_api_service.dart';
import '../data/api/zone_api_service.dart';
import '../data/repo/auth_repo.dart';
import '../data/repo/brand_repo.dart';
import '../data/repo/city_repo.dart';
import '../data/repo/collection_repo.dart';
import '../data/repo/color_codes_repo.dart';
import '../data/repo/country_repo.dart';
import '../data/repo/distributor_repo.dart';
import '../data/repo/event_repo.dart';
import '../data/repo/frame_color_repo.dart';
import '../data/repo/frame_material_repo.dart';
import '../data/repo/frame_type_repo.dart';
import '../data/repo/lens_color_repo.dart';
import '../data/repo/lens_material_repo.dart';
import '../data/repo/offer_repo.dart';
import '../data/repo/order_repo.dart';
import '../data/repo/party_repo.dart';
import '../data/repo/products_repo.dart';
import '../data/repo/salesman_checkin_repo.dart';
import '../data/repo/salesman_repo.dart';
import '../data/repo/salesman_targets_repo.dart';
import '../data/repo/salesman_tray_repo.dart';
import '../data/repo/shapes_repo.dart';
import '../data/repo/state_repo.dart';
import '../data/repo/tray_repo.dart';
import '../data/repo/user_repo.dart';
import '../domain/services/location_service.dart';
import '../domain/services/shared_pref_service.dart';

final getIt = GetIt.instance;

void initializeDependencies() {
  var locationService = LocationService();
  getIt.registerSingleton<LocationService>(locationService);
  var sharedPrefService = SharedPrefService();
  getIt.registerSingleton<SharedPrefService>(sharedPrefService);

  var authApiService = AuthApiService();
  getIt.registerSingleton<AuthApiService>(authApiService);
  final authRepo = AuthRepo(
    sharedPrefService: sharedPrefService,
    authApiService: authApiService,
  );
  getIt.registerSingleton<AuthRepo>(authRepo);
  var productApiService = ProductApiService();
  getIt.registerSingleton<ProductApiService>(productApiService);
  getIt.registerSingleton<ProductsRepo>(
    ProductsRepo(
      sharedPrefService: sharedPrefService,
      productsApiService: productApiService,
    ),
  );

  var collectionApiService = CollectionApiService();
  getIt.registerSingleton<CollectionApiService>(collectionApiService);
  getIt.registerSingleton<CollectionRepo>(
    CollectionRepo(
      sharedPrefService: sharedPrefService,
      collectionApiService: collectionApiService,
    ),
  );

  var colorCodeApiService = ColorCodeApiService();
  getIt.registerSingleton<ColorCodeApiService>(colorCodeApiService);
  getIt.registerSingleton<ColorCodesRepo>(
    ColorCodesRepo(
      sharedPrefService: sharedPrefService,
      colorCodeApiService: colorCodeApiService,
    ),
  );

  var brandApiService = BrandApiService();
  getIt.registerSingleton<BrandApiService>(brandApiService);
  getIt.registerSingleton<BrandRepo>(
    BrandRepo(
      sharedPrefService: sharedPrefService,
      brandApiService: brandApiService,
    ),
  );

  var frameColorApiService = FrameColorApiService();
  getIt.registerSingleton<FrameColorApiService>(frameColorApiService);
  getIt.registerSingleton<FrameColorRepo>(
    FrameColorRepo(
      sharedPrefService: sharedPrefService,
      frameColorApiService: frameColorApiService,
    ),
  );

  var frameMaterialApiService = FrameMaterialApiService();
  getIt.registerSingleton<FrameMaterialApiService>(frameMaterialApiService);
  getIt.registerSingleton<FrameMaterialRepo>(
    FrameMaterialRepo(
      sharedPrefService: sharedPrefService,
      frameMaterialApiService: frameMaterialApiService,
    ),
  );

  var frameTypeApiService = FrameTypeApiService();
  getIt.registerSingleton<FrameTypeApiService>(frameTypeApiService);
  getIt.registerSingleton<FrameTypeRepo>(
    FrameTypeRepo(
      sharedPrefService: sharedPrefService,
      frameTypeApiService: frameTypeApiService,
    ),
  );

  var lensColorApiService = LensColorApiService();
  getIt.registerSingleton<LensColorApiService>(lensColorApiService);
  getIt.registerSingleton<LensColorRepo>(
    LensColorRepo(
      sharedPrefService: sharedPrefService,
      lensColorApiService: lensColorApiService,
    ),
  );

  var lensMaterialApiService = LensMaterialApiService();
  getIt.registerSingleton<LensMaterialApiService>(lensMaterialApiService);
  getIt.registerSingleton<LensMaterialRepo>(
    LensMaterialRepo(
      sharedPrefService: sharedPrefService,
      lensMaterialApiService: lensMaterialApiService,
    ),
  );

  var shapesApiService = ShapesApiService();
  getIt.registerSingleton<ShapesApiService>(shapesApiService);
  getIt.registerSingleton<ShapesRepo>(
    ShapesRepo(
      sharedPrefService: sharedPrefService,
      shapesApiService: shapesApiService,
    ),
  );

  var distributorApiService = DistributorApiService();
  getIt.registerSingleton<DistributorApiService>(distributorApiService);
  getIt.registerSingleton<DistributorRepo>(
    DistributorRepo(
      sharedPrefService: sharedPrefService,
      distributorApiService: distributorApiService,
    ),
  );

  var partyApiService = PartiesApiService();
  getIt.registerSingleton<PartiesApiService>(partyApiService);
  getIt.registerSingleton<PartyRepo>(
    PartyRepo(
      sharedPrefService: sharedPrefService,
      partyApiService: partyApiService,
    ),
  );

  var salesmanApiService = SalesmanApiService();
  getIt.registerSingleton<SalesmanApiService>(salesmanApiService);
  var salesmanExpenseApiService = SalesmanExpenseApiService();
  getIt.registerSingleton<SalesmanExpenseApiService>(salesmanExpenseApiService);
  getIt.registerSingleton<SalesmanRepo>(
    SalesmanRepo(
      sharedPrefService: sharedPrefService,
      salesmanApiService: salesmanApiService,
      salesmanExpenseApiService: salesmanExpenseApiService,
    ),
  );

  var userApiService = UserApiService();
  getIt.registerSingleton<UserApiService>(userApiService);
  var userRepo = UserRepo(
    sharedPrefService: sharedPrefService,
    userApiService: userApiService,
  );
  getIt.registerSingleton<UserRepo>(userRepo);

  var eventApiService = EventApiService();
  getIt.registerSingleton<EventApiService>(eventApiService);
  getIt.registerSingleton<EventRepo>(
    EventRepo(
      sharedPrefService: sharedPrefService,
      eventApiService: eventApiService,
    ),
  );
  var orderApiService = OrderApiService();
  getIt.registerSingleton<OrderApiService>(orderApiService);
  getIt.registerSingleton<OrderRepo>(
    OrderRepo(
      sharedPrefService: sharedPrefService,
      orderApiService: orderApiService,
    ),
  );
  var offerApiService = OfferApiService();
  getIt.registerSingleton<OfferApiService>(offerApiService);
  getIt.registerSingleton<OfferRepo>(
    OfferRepo(
      sharedPrefService: sharedPrefService,
      offerApiService: offerApiService,
    ),
  );
  getIt.registerSingleton<RolesApiService>(RolesApiService());
  var salesmanTrayApiService = SalesmanTrayApiService();
  getIt.registerSingleton<SalesmanTrayApiService>(salesmanTrayApiService);
  var traysApiService = TraysApiService();
  getIt.registerSingleton<TraysApiService>(traysApiService);
  getIt.registerSingleton<TrayRepo>(
    TrayRepo(
      sharedPrefService: sharedPrefService,
      traysApiService: traysApiService,
    ),
  );

  getIt.registerSingleton<SalesmanTrayRepo>(
    SalesmanTrayRepo(
      sharedPrefService: sharedPrefService,
      salesmanTrayApiService: salesmanTrayApiService,
    ),
  );

  getIt.registerSingleton<ZoneApiService>(ZoneApiService());

  var salesmanTargetApiService = SalesmanTargetApiService();
  getIt.registerSingleton<SalesmanTargetApiService>(salesmanTargetApiService);
  getIt.registerSingleton<SalesmanTargetsRepo>(
    SalesmanTargetsRepo(
      salesmanTargetApiService: salesmanTargetApiService,
      sharedPrefService: sharedPrefService,
    ),
  );

  var salesmanCheckinApiService = SalesmanCheckinApiService();
  getIt.registerSingleton<SalesmanCheckinApiService>(salesmanCheckinApiService);
  getIt.registerSingleton<SalesmanCheckinRepo>(
    SalesmanCheckinRepo(
      sharedPrefService: sharedPrefService,
      salesmanCheckinApiService: salesmanCheckinApiService,
    ),
  );
  var stateApiService = StateApiService();
  getIt.registerSingleton<StateApiService>(stateApiService);
  getIt.registerSingleton<StateRepo>(
    StateRepo(
      sharedPrefService: sharedPrefService,
      stateApiService: stateApiService,
    ),
  );

  var cityApiService = CityApiService();
  getIt.registerSingleton<CityApiService>(cityApiService);
  getIt.registerSingleton<CityRepo>(
    CityRepo(
      sharedPrefService: sharedPrefService,
      cityApiService: cityApiService,
    ),
  );
  var countriesApiService = CountriesApiService();
  getIt.registerSingleton<CountriesApiService>(countriesApiService);
  getIt.registerSingleton<CountryRepo>(
    CountryRepo(
      sharedPrefService: sharedPrefService,
      countriesApiService: countriesApiService,
    ),
  );
}
