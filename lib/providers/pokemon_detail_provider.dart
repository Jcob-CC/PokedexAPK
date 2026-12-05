import 'package:flutter/foundation.dart';

import '../models/pokemon_detail.dart';
import '../services/pokemon_service.dart';

class PokemonDetailProvider extends ChangeNotifier {
  PokemonDetailProvider(this._pokemonService);

  final PokemonService _pokemonService;
  PokemonDetail? _pokemon;
  String? _error;
  bool _isLoading = false;
  bool _disposed = false;

  PokemonDetail? get pokemon => _pokemon;
  String? get error => _error;
  bool get isLoading => _isLoading;

  Future<void> fetchPokemonDetail(String name) async {
    _isLoading = true;
    _error = null;
    _pokemon = null;
    notifyListeners();

    try {
      final pokemon = await _pokemonService.fetchPokemonDetail(name);
      if (!_disposed) {
        _pokemon = pokemon;
      }
    } catch (error) {
      if (!_disposed) {
        _error = error.toString();
      }
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
