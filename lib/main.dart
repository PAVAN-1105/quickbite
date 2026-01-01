import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:quickbite/common/theme/app_theme.dart';
import 'package:quickbite/common/theme/theme_provider.dart';
import 'package:quickbite/features/splash/splash_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const QuickBiteApp(),
    ),
  );
}

class QuickBiteApp extends StatelessWidget {
  const QuickBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'QuickBite',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeProvider.themeMode,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

/// ✅ Global image loader usable across the app
/// Use this anywhere instead of Image.network()
/// It auto-detects base64 vs normal URL and works on web + mobile
Widget buildImage(String imageUrl, {BoxFit fit = BoxFit.cover, double? width, double? height}) {
  if (imageUrl.isEmpty) {
    return const Icon(Icons.broken_image, color: Colors.grey, size: 60);
  }

  if (imageUrl.startsWith('data:image')) {
    try {
      final base64String = imageUrl.split(',').last;
      final bytes = base64Decode(base64String);
      return Image.memory(
        bytes,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) =>
        const Icon(Icons.broken_image, color: Colors.grey, size: 60),
      );
    } catch (e) {
      return const Icon(Icons.broken_image, color: Colors.grey, size: 60);
    }
  } else {
    return Image.network(
      imageUrl,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) =>
      const Icon(Icons.broken_image, color: Colors.grey, size: 60),
    );
  }
}