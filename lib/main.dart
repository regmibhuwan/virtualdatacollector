// ─────────────────────────────────────────────────────────────────────────────
// main.dart – TrayLog AI entry point.
//
// A rugged, factory-friendly Android app that watches a digital scale via
// the camera, reads the weight with on-device OCR, and logs every tray.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/shift_provider.dart';
import 'screens/splash_screen.dart';
import 'services/settings_service.dart';
import 'services/storage_service.dart';
import 'utils/constants.dart';

void main() async {
  // Ensure Flutter is initialised before calling platform channels.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise persistent storage.
  await SettingsService.init();
  await StorageService.init();

  // Lock to portrait and landscape (worker's choice).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Dark status / nav bars.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const TrayLogApp());
}

class TrayLogApp extends StatelessWidget {
  const TrayLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShiftProvider(),
      child: MaterialApp(
        title: 'TrayLog AI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.background,
          primaryColor: AppColors.primary,
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            secondary: AppColors.accent,
            surface: AppColors.surface,
          ),
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.surface,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(
                fontSize: AppFonts.button,
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(AppSizes.borderRadius),
              ),
            ),
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: AppColors.surface,
            contentTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
