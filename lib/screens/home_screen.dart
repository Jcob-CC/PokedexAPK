import 'package:material_ui/material_ui.dart';

import 'favorites_screen.dart';
import 'pokemon_list_screen.dart';

const Color _darkRed = Color(0xFF5B0000);
const Color _lightBlue = Color(0xFFADD8E6);
const Color _buttonText = Color(0xFF2B0000);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<Widget> _screens = [PokemonListScreen(), FavoritesScreen()];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkRed,
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        backgroundColor: _darkRed,
        indicatorColor: _lightBlue,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.catching_pokemon),
            selectedIcon: Icon(Icons.catching_pokemon, color: _buttonText),
            label: 'Pokédex',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: _buttonText),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
