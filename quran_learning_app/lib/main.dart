import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:quran_learning/firebase_options.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_theme.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_home_screen.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase (connected to alquranwithaudio project)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization info: $e");
  }

  // 2. Initialize Hive local storage
  await Hive.initFlutter();

  // 3. Configure Dependency Injection
  await configureDependencies();

  runApp(const QuranLearningApp());
}

class QuranLearningApp extends StatelessWidget {
  const QuranLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "সহজ কুরআন শিক্ষা (কায়দা)",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale("bn", "BD"),
        Locale("en", "US"),
      ],
      home: const QaidaHomeScreen(),
    );
  }
}
