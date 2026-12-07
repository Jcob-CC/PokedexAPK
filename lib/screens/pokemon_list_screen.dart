import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/pokemon.dart';
import '../services/pokemon_service.dart';
import 'pokemon_detail_screen.dart';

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
  late final PokemonService _pokemonService;
  late Future<PokemonListResult> _pokemonFuture;

  @override
  void initState() {
    super.initState();
    _pokemonService = context.read<PokemonService>();
    _pokemonService.addListener(_handleServiceChanged);
    _pokemonFuture = _pokemonService.fetchPokemon();
  }

  @override
  void dispose() {
    _pokemonService.removeListener(_handleServiceChanged);
    super.dispose();
  }

  void _handleServiceChanged() {
    if (mounted) {
      setState(() {});
    }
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
    );
  }

  Widget _buildBody() {
    return FutureBuilder<PokemonListResult>(
      future: _pokemonFuture,
      builder: (context, snapshot) => _buildContent(snapshot),
    );
  }

  Widget _buildContent(AsyncSnapshot<PokemonListResult> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _buildLoadingState();
    }
    if (snapshot.hasError || !snapshot.hasData) {
      return _buildErrorState(isOffline: _pokemonService.isOffline);
    }
    if (snapshot.data!.pokemon.isEmpty) {
      return Column(
        children: [
          if (_pokemonService.isOffline) _buildOfflineIndicator(),
          const Expanded(
            child: Center(
              child: Text(
                'No Pokémon found.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      );
    }

    return _buildPokemonList(
      snapshot.data!.pokemon,
      isOffline: _pokemonService.isOffline,
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator(color: _lightBlue));
  }

  Widget _buildErrorState({required bool isOffline}) {
    return Column(
      children: [
        if (isOffline) _buildOfflineIndicator(),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Could not load 151 Pokémons.',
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
          ),
        ),
      ],
    );
  }

  Widget _buildPokemonList(List<Pokemon> pokemon, {required bool isOffline}) {
    return Column(
      children: [
        if (isOffline) _buildOfflineIndicator(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pokemon.length,
            itemBuilder: (context, index) =>
                _buildPokemonCard(pokemon[index], index + 1),
          ),
        ),
      ],
    );
  }

  Widget _buildPokemonCard(Pokemon pokemon, int number) {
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
          '#${number.toString().padLeft(3, '0')}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                pokemon.displayName,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            if (_pokemonService.hasCachedDetails(pokemon.name))
              const Text(
                'cached',
                style: TextStyle(color: _lightBlue, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineIndicator() {
    return Container(
      width: double.infinity,
      color: _lightBlue,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: const Text(
        'Offline - showing saved data',
        textAlign: TextAlign.center,
        style: TextStyle(color: _buttonText, fontWeight: FontWeight.bold),
      ),
    );
  }
}
