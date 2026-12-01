import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/app_colors.dart';
import 'widgets/main_navigation.dart';
import 'screens/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase belum dikonfigurasi: $e');
  }
  runApp(const LabRiasApp());
}

class LabRiasApp extends StatelessWidget {
  const LabRiasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab Rias',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.dmSerifDisplay(
            color: AppColors.textDark,
            fontSize: 30,
          ),
          displayMedium: GoogleFonts.dmSerifDisplay(
            color: AppColors.textDark,
            fontSize: 22,
          ),
          titleLarge: GoogleFonts.dmSerifDisplay(
            color: AppColors.textDark,
            fontSize: 18,
          ),
          bodyLarge: GoogleFonts.dmSans(
            color: AppColors.textDark,
            fontSize: 14,
          ),
          bodyMedium: GoogleFonts.dmSans(
            color: AppColors.textLight,
            fontSize: 10,
          ),
          labelSmall: GoogleFonts.dmSans(
            color: AppColors.primary,
            fontSize: 9,
            letterSpacing: 2,
            fontWeight: FontWeight.w500,
          ),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
