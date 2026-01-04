import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/wish.dart';
import 'providers/wish_provider.dart';
import 'providers/settings_provider.dart';
import 'repositories/wish_repository.dart';
import 'repositories/settings_repository.dart';
import 'services/validation_service.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_edit_wish_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize repositories
  final wishRepository = WishRepository();
  final settingsRepository = SettingsRepository();
  final validationService = ValidationService(
    wishRepository: wishRepository,
    settingsRepository: settingsRepository,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WishProvider(
            repository: wishRepository,
            validationService: validationService,
          )..loadWishes(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsProvider(repository: settingsRepository)..loadSettings(),
        ),
      ],
      child: const WisherApp(),
    ),
  );
}

class WisherApp extends StatelessWidget {
  const WisherApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return MaterialApp(
          title: 'Wisher',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey[200],
              foregroundColor: Colors.black87,
            ),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF2d2d2d),
              foregroundColor: Colors.white,
            ),
          ),
          themeMode: settingsProvider.settings.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const SplashScreen(),
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/add-edit-wish':
                final wish = settings.arguments as Wish?;
                return MaterialPageRoute(
                  builder: (_) => AddEditWishScreen(wish: wish),
                );
              case '/settings':
                return MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                );
              default:
                return MaterialPageRoute(builder: (_) => const HomeScreen());
            }
          },
        );
      },
    );
  }
}
