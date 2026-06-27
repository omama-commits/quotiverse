import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quotiverse/services/notification_service.dart';
import 'package:quotiverse/services/ad_service.dart';
import 'package:quotiverse/services/database_service.dart'; // FIX 1: Added missing import
import 'package:quotiverse/views/home_screen.dart';
import 'firebase_options.dart';

// Global key for showing notifications via SnackBar in foreground
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 10));

    // RUN THIS ONCE: Populates Firestore instantly with your 400 quotes
    // After running the app once, you can put two slashes (//) back in front of it!
    await DatabaseService().seedDatabase();

    // 2. Initialize Notifications
    await NotificationService.initialize(scaffoldMessengerKey);
  } catch (e) {
    debugPrint('Firebase Initialization Error: $e');
  }

  // 3. Initialize Mobile Ads
  try {
    await MobileAds.instance.initialize();
    AdService.createInterstitialAd();
  } catch (e) {
    debugPrint('AdMob Initialization Error: $e');
  }

  runApp(const QuotiverseApp());
} // FIX 2: Cleaned up stray duplicate code and extra brackets below this

class QuotiverseApp extends StatelessWidget {
  const QuotiverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quotiverse',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}