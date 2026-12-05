import 'package:material_ui/material_ui.dart';

import '../models/pokemon.dart';
import '../services/pokemon_service.dart';

const Color _darkRed = Color(0xFF5B0000);
const Color _cardRed = Color(0xFF761010);
const Color _lightBlue = Color(0xFFADD8E6);
const Color _buttonText = Color(0xFF2B0000);

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  final PokemonService _pokemonService = PokemonService();
  late Future<List<Pokemon>> _pokemonFuture;

  @override
  void initState() {
    super.initState();
    _pokemonFuture = _pokemonService.fetchPokemon();
  }

  void _retry() {
    setState(() {
      _pokemonFuture = _pokemonService.fetchPokemon();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkRed,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: _darkRed,
      foregroundColor: Colors.white,
      title: const Text('Pokédex'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: IconButton(
            onPressed: () {},
            tooltip: 'Favorites',
            style: IconButton.styleFrom(
              backgroundColor: _lightBlue,
              foregroundColor: _buttonText,
            ),
            icon: const Icon(Icons.favorite_border),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return FutureBuilder<List<Pokemon>>(
      future: _pokemonFuture,
      builder: (context, snapshot) => _buildContent(snapshot),
    );
  }

  Widget _buildContent(AsyncSnapshot<List<Pokemon>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _buildLoadingState();
    }
    if (snapshot.hasError || !snapshot.hasData) {
      return _buildErrorState();
    }
    if (snapshot.data!.isEmpty) {
      return const Center(
        child: Text('No Pokémon found.', style: TextStyle(color: Colors.white)),
      );
    }

    return _buildPokemonList(snapshot.data!);
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator(color: _lightBlue));
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Could not load Pokémon.',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _retry,
            style: ElevatedButton.styleFrom(
              backgroundColor: _lightBlue,
              foregroundColor: _buttonText,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildPokemonList(List<Pokemon> pokemon) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pokemon.length,
      itemBuilder: (context, index) =>
          _buildPokemonCard(pokemon[index], index + 1),
    );
  }

  Widget _buildPokemonCard(Pokemon pokemon, int number) {
    return Card(
      color: _cardRed,
      child: ListTile(
        onTap: () {},
        leading: Text(
          '#${number.toString().padLeft(3, '0')}',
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
  }
}
