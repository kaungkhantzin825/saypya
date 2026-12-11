import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'core/language_service.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Language Service (loads saved language, defaulting to Myanmar)
  await LanguageService().init();
  
  runApp(const SanpyaAcademyApp());
}

class SanpyaAcademyApp extends StatelessWidget {
  const SanpyaAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageService().currentLanguage,
      builder: (context, lang, child) {
        return MaterialApp(
          title: tr('app_name'),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const SplashScreen(),
        );
      },
    );
  }
}
