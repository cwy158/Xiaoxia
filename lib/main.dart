import 'package:flutter/material.dart';

import 'core/favorites.dart';
import 'core/widgets.dart';
import 'home/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final favorites = await Favorites.load();
  runApp(XiaoxiaApp(favorites: favorites));
}

class XiaoxiaApp extends StatelessWidget {
  const XiaoxiaApp({super.key, required this.favorites});

  final Favorites favorites;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    return FavoritesScope(
      favorites: favorites,
      child: MaterialApp(
        title: '小匣',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kAccent),
          scaffoldBackgroundColor: kPaper,
          appBarTheme: const AppBarTheme(
            backgroundColor: kPaper,
            surfaceTintColor: Colors.transparent,
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Color(0xFFFBF9F4),
            surfaceTintColor: Colors.transparent,
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: kAccent,
              minimumSize: const Size.fromHeight(52),
              shape: shape,
              textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: kInk,
              minimumSize: const Size.fromHeight(48),
              shape: shape,
              side: const BorderSide(color: kField),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        home: const HomePage(),
      ),
    );
  }
}
