class ApiRoutes {
  //   static const String baseUrl = 'http://10.0.2.2:3000';
  //   static const String baseUrl = 'https://stallion.nishree.com';
  static const String baseUrl = 'https://api.stallioneyewear.in';
  //   static const String baseUrl = 'http://192.168.1.7:3000';

  static const String authRoute = '$baseUrl/api/auth';
  static const String checkUserRoute = '$authRoute/check-user';
  static const String sendOtpRoute = '$authRoute/send-otp';
  static const String verifyOtpRoute = '$authRoute/verify-otp';
  static const String verifyTokenRoute = '$authRoute/verify-token';
  static const String loginRoute = '$authRoute/login';
  static const String checkTokenRoute = '$authRoute/check-token';
  static const String logoutRoute = '$authRoute/logout';
  static const String refreshTokenRoute = '$authRoute/refresh-token';

  static const String brandRoute = '$baseUrl/api/brands';
  static const String cityRoute = '$baseUrl/api/cities';
  static const String collectionRoute = '$baseUrl/api/collections';
  static const String colorCodeRoute = '$baseUrl/api/color_codes';
  static const String countriesRoute = '$baseUrl/api/countries';
  static const String distributorRoute = '$baseUrl/api/distributors';
  static const String distributorPartiesRoute = '$distributorRoute/parties';
  static const String eventRoute = '$baseUrl/api/events';
  static const String frameColorsRoute = '$baseUrl/api/frame_colors';
  static const String frameTypesRoute = '$baseUrl/api/frame_types';
  static const String frameMaterialRoute = '$baseUrl/api/frame_materials';
  static const String gendersRoute = '$baseUrl/api/genders';
  static const String lensColorRoute = '$baseUrl/api/lens_colors';
  static const String lensMaterialRoute = '$baseUrl/api/lens_materials';
  static const String orderRoute = '$baseUrl/api/orders';
  static const String myOrdersRoute = '$orderRoute/my';
  static const String orderQuoteRoute = '$orderRoute/quote';
  static const String offersRoute = '$baseUrl/api/offers';
  static const String offersAvailableRoute = '$offersRoute/available';
  static const String partiesRoute = '$baseUrl/api/parties';
  static String getSalesmanParties(String salesmanId) =>
      '$partiesRoute/salesman/$salesmanId';
  static String partyVerifyLocationRoute(String id) =>
      '$partiesRoute/$id/verify-location';
  static const String productsRoute = '$baseUrl/api/products';
  static const String featuredProductsRoute = '$productsRoute/featured';
  static const String rolesRoute = '$baseUrl/api/roles';
  static const String shapesRoute = '$baseUrl/api/shapes';
  static const String salesmanRoute = '$baseUrl/api/salesmen';
  static const String stateRoute = '$baseUrl/api/states';
  static const String countryRoute = '$baseUrl/api/countries';
  static const String zoneRoute = '$baseUrl/api/zones';
  static const String traysRoute = '$baseUrl/api/trays';
  static const String trayProductsRoutePrefix = '$baseUrl/api/tray_products';
  static String trayProductsRoute(String trayId) =>
      '$trayProductsRoutePrefix/$trayId';
  static const String salesmanTraysRoute = '$baseUrl/api/salesman_trays';
  static const String salesmanExpensesRoute = '$baseUrl/api/salesman_expenses';
  static const String salesmanExpensesUploadImagesRoute =
      '$salesmanExpensesRoute/upload-images';
  static String salesmanExpenseByIdRoute(String id) =>
      '$salesmanExpensesRoute/$id';

  static const String salesmanTargetsRoute = '$baseUrl/api/salesman_targets';
  static String salesmanTargetByIdRoute(String id) =>
      '$salesmanTargetsRoute/$id';
  static String salesmanTargetsBySalesmanIdRoute(String salesmanId) =>
      '$salesmanTargetsRoute/$salesmanId';

  static const String salesmanCheckinsRoute = '$baseUrl/api/salesman_checkins';
  static String salesmanCheckinsBySalesmanIdRoute(String salesmanId) =>
      '$salesmanCheckinsRoute/$salesmanId';
  static String salesmanCheckinByIdRoute(String id) =>
      '$salesmanCheckinsRoute/$id';

  static const String usersRoute = '$baseUrl/api/users';
  static const String uploadProfileRoute = '$usersRoute/upload-profile';
  static const String userRoute = '$usersRoute/me';
  static const String roleRoute = '$usersRoute/role';

  static const String zonesRoute = '$baseUrl/api/zones';

  static const String profileImagePrefix = '$baseUrl/uploads/profile/';
}
