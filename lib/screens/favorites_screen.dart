import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pokemon.dart';
import '../providers/favorites_provider.dart';
import 'pokemon_detail_screen.dart';

const Color _darkRed = Color(0xFF5B0000);
const Color _cardRed = Color(0xFF761010);

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkRed,
      appBar: AppBar(
        backgroundColor: _darkRed,
        foregroundColor: Colors.white,
        title: const Text('Favorites'),
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, favorites, _) {
          final names = favorites.favoriteNames;
          if (names.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No favorites yet. Open a Pokémon and tap the heart to save it.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: names.length,
            itemBuilder: (context, index) {
              final pokemon = Pokemon(name: names[index]);
              return Card(
                color: _cardRed,
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PokemonDetailScreen(pokemonName: pokemon.name),
                      ),
                    );
                  },
                  leading: Text(
                    '#${(index + 1).toString().padLeft(3, '0')}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  title: Text(
                    pokemon.displayName,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
