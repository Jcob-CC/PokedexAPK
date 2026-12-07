import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';

class PokemonListResult {
  const PokemonListResult({required this.pokemon});

  final List<Pokemon> pokemon;
}

class PokemonDetailResult {
  const PokemonDetailResult({required this.pokemon, required this.isFromCache});

  final PokemonDetail pokemon;
  final bool isFromCache;
}

class PokemonService extends ChangeNotifier {
  PokemonService(
    this._pokemonListCache,
    this._pokemonDetailCache, {
    http.Client? client,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  static final Uri _endpoint = Uri.parse(
    'https://pokeapi.co/api/v2/pokemon?limit=151',
  );
  static const String _listCacheKey = 'pokemon';

  final Box<String> _pokemonListCache;
  final Box<String> _pokemonDetailCache;
  final http.Client _client;
  final bool _ownsClient;

  bool _isOffline = false;

  bool get isOffline => _isOffline;

  bool hasCachedDetails(String name) => _pokemonDetailCache.containsKey(name);

  @override
  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
    super.dispose();
  }

  Future<PokemonListResult> fetchPokemon() async {
    final response = await _fetchOrUseCached(
      _endpoint,
      () => _pokemonListCache.get(_listCacheKey),
    );
    if (response.isFromCache) {
      return PokemonListResult(
        pokemon: _decodePokemonList(response.body),
      );
    }

    final pokemon = _decodePokemonList(response.body);
    await _pokemonListCache.put(_listCacheKey, response.body);
    _setOffline(false);
    return PokemonListResult(pokemon: pokemon);
  }

  Future<PokemonDetailResult> fetchPokemonDetail(String name) async {
    final endpoint = Uri.https(
      'pokeapi.co',
      '/api/v2/pokemon/${Uri.encodeComponent(name)}',
    );
    final response = await _fetchOrUseCached(
      endpoint,
      () => _pokemonDetailCache.get(name),
    );
    if (response.isFromCache) {
      return PokemonDetailResult(
        pokemon: _decodePokemonDetail(response.body),
        isFromCache: true,
      );
    }

    final pokemon = _decodePokemonDetail(response.body);
    await _pokemonDetailCache.put(name, response.body);
    _isOffline = false;
    notifyListeners();
    return PokemonDetailResult(pokemon: pokemon, isFromCache: false);
  }

  Future<_ApiResponse> _fetchOrUseCached(
    Uri endpoint,
    String? Function() readCachedBody,
  ) async {
    try {
      final response = await _client.get(endpoint);
      if (response.statusCode != 200) {
        throw Exception('PokéAPI request failed (${response.statusCode}).');
      }
      return _ApiResponse(body: response.body, isFromCache: false);
    } on Exception {
      _setOffline(true);
      final cachedBody = readCachedBody();
      if (cachedBody != null) {
        return _ApiResponse(body: cachedBody, isFromCache: true);
      }
      rethrow;
    }
  }

  List<Pokemon> _decodePokemonList(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic> || decoded['results'] is! List) {
      throw const FormatException('PokéAPI returned an invalid response.');
    }

    final results = decoded['results'] as List<dynamic>;
    return results
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('PokéAPI returned an invalid Pokémon.');
          }
          return Pokemon.fromJson(item);
        })
        .toList(growable: false);
  }

  PokemonDetail _decodePokemonDetail(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('PokéAPI returned invalid Pokémon details.');
    }
    return PokemonDetail.fromJson(decoded);
  }

  void _setOffline(bool isOffline) {
    if (_isOffline == isOffline) {
      return;
    }
    _isOffline = isOffline;
    notifyListeners();
  }
}

class _ApiResponse {
  const _ApiResponse({required this.body, required this.isFromCache});

  final String body;
  final bool isFromCache;
}
