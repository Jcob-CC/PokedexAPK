import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/favorites_provider.dart';
import 'screens/home_screen.dart';
import 'services/pokemon_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox<String>('favorites');
  await Hive.openBox<String>('pokemon_list_cache');
  await Hive.openBox<String>('pokemon_detail_cache');

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(Hive.box<String>('favorites')),
        ),
        ChangeNotifierProvider<PokemonService>(
          create: (_) => PokemonService(
            Hive.box<String>('pokemon_list_cache'),
            Hive.box<String>('pokemon_detail_cache'),
          ),
        ),
      ],
      child: const MaterialApp(home: HomeScreen()),
    );
  }
}
