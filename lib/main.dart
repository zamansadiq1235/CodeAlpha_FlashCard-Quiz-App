// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/Utils/app_theme.dart';
import 'viewmodels/flashcard_viewmodel.dart';
import 'viewmodels/splash_viewmodel.dart';
import 'views/screens/deck_screen.dart';
import 'views/screens/splash_screen.dart';
import 'views/screens/study_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const FlashcardApp());
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SplashViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => FlashcardViewModel()..loadFlashcards(),
        ),
      ],
      
      child: MaterialApp(
        title: 'FlashCards',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/study': (_) => const StudyScreen(),
          '/deck': (_) => const DeckScreen(),
        },
      ),
    );
  }
}
