import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pokemon_detail.dart';
import '../providers/favorites_provider.dart';
import '../providers/pokemon_detail_provider.dart';
import '../services/pokemon_service.dart';

const Color _darkRed = Color(0xFF5B0000);
const Color _cardRed = Color(0xFF761010);
const Color _lightBlue = Color(0xFFADD8E6);
const Color _buttonText = Color(0xFF2B0000);

class PokemonDetailScreen extends StatelessWidget {
  const PokemonDetailScreen({super.key, required this.pokemonName});

  final String pokemonName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          PokemonDetailProvider(context.read<PokemonService>())
            ..fetchPokemonDetail(pokemonName),
      child: _PokemonDetailView(pokemonName: pokemonName),
    );
  }
}

class _PokemonDetailView extends StatelessWidget {
  const _PokemonDetailView({required this.pokemonName});

  final String pokemonName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkRed,
      appBar: AppBar(
        backgroundColor: _darkRed,
        foregroundColor: Colors.white,
        title: const Text('Pokémon Details'),
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, favorites, _) {
              final isFavorite = favorites.isFavorite(pokemonName);
              return IconButton(
                tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: () async {
                  await favorites.toggle(pokemonName);
                },
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.pinkAccent : Colors.white,
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer2<PokemonDetailProvider, PokemonService>(
        builder: (context, provider, service, _) {
          if (provider.isLoading) {
            return _buildLoadingState(isOffline: service.isOffline);
          }
          if (provider.error != null) {
            return _buildErrorState(provider, isOffline: service.isOffline);
          }
          final pokemon = provider.pokemon;
          if (pokemon == null) {
            return const SizedBox.shrink();
          }
          return _buildDetails(
            pokemon,
            isCached: provider.isCached,
            isOffline: service.isOffline,
          );
        },
      ),
    );
  }

  Widget _buildLoadingState({required bool isOffline}) {
    return Column(
      children: [
        if (isOffline) _buildOfflineIndicator(),
        const Expanded(
          child: Center(
            child: CircularProgressIndicator(color: _lightBlue),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(
    PokemonDetailProvider provider, {
    required bool isOffline,
  }) {
    return Column(
      children: [
        if (isOffline) _buildOfflineIndicator(),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Could not load Pokémon details.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => provider.fetchPokemonDetail(pokemonName),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _lightBlue,
                    foregroundColor: _buttonText,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetails(
    PokemonDetail pokemon, {
    required bool isCached,
    required bool isOffline,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isOffline) _buildOfflineIndicator(),
          _buildImage(pokemon.imageUrl),
          Text(
            '${pokemon.displayName}  #${pokemon.id.toString().padLeft(3, '0')}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (isCached)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'cached',
                textAlign: TextAlign.center,
                style: TextStyle(color: _lightBlue, fontSize: 12),
              ),
            ),
          const SizedBox(height: 16),
          _buildTypes(pokemon.types),
          const SizedBox(height: 16),
          Card(
            color: _cardRed,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Height: ${(pokemon.height / 10).toStringAsFixed(1)} m\n'
                'Weight: ${(pokemon.weight / 10).toStringAsFixed(1)} kg',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildStats(pokemon.stats),
        ],
      ),
    );
  }

  Widget _buildOfflineIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: _lightBlue,
      child: const Text(
        'Offline - showing saved data',
        textAlign: TextAlign.center,
        style: TextStyle(color: _buttonText, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildImage(String? imageUrl) {
    if (imageUrl == null) {
      return const SizedBox(
        height: 220,
        child: Icon(Icons.catching_pokemon, color: _lightBlue, size: 120),
      );
    }
    return SizedBox(
      height: 220,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.contain,
        placeholder: (context, url) =>
            const Icon(Icons.catching_pokemon, color: _lightBlue, size: 100),
        errorWidget: (context, url, error) =>
            const Icon(Icons.catching_pokemon, color: _lightBlue, size: 100),
      ),
    );
  }

  Widget _buildTypes(List<String> types) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: types
          .map(
            (type) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _lightBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                type,
                style: const TextStyle(
                  color: _buttonText,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildStats(Map<String, int> stats) {
    const statNames = [
      'hp',
      'attack',
      'defense',
      'special-attack',
      'special-defense',
      'speed',
    ];
    return Card(
      color: _cardRed,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: statNames.map((name) {
            final value = stats[name] ?? 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        name.replaceAll('-', ' '),
                        style: const TextStyle(color: Colors.white),
                      ),
                      Text(
                        '$value',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: (value / 255).clamp(0.0, 1.0),
                    color: _lightBlue,
                    backgroundColor: Colors.white24,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
