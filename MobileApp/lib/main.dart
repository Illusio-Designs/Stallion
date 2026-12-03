import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sizer/sizer.dart';

import 'routes/router.dart';
import 'services/msg91/msg91_otp_service.dart';
import 'theme/app_colors.dart';
import 'utils/get_it_instance.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDependencies();
  Msg91OtpService.initialize();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, screenType) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.textOnPrimary,
              secondary: AppColors.primary,
              onSecondary: AppColors.textOnPrimary,
              surface: AppColors.surface,
              onSurface: AppColors.text,
              error: AppColors.error,
              onError: AppColors.textOnPrimary,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.text,
              elevation: 0,
              scrolledUnderElevation: 0,
              surfaceTintColor: AppColors.surface,
            ),
            dividerColor: AppColors.border,
            progressIndicatorTheme: const ProgressIndicatorThemeData(
              color: AppColors.primary,
            ),
            dropdownMenuTheme: const DropdownMenuThemeData(
              menuStyle: MenuStyle(
                backgroundColor: WidgetStatePropertyAll(AppColors.surface),
                surfaceTintColor: WidgetStatePropertyAll(AppColors.surface),
              ),
            ),
            popupMenuTheme: const PopupMenuThemeData(
              color: AppColors.surface,
              surfaceTintColor: AppColors.surface,
              textStyle: TextStyle(color: AppColors.text),
            ),
          ),
          routeInformationParser: router.routeInformationParser,
          routeInformationProvider: router.routeInformationProvider,
          routerDelegate: router.routerDelegate,
        );
      },
    );
  }
}
