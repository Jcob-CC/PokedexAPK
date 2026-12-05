import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';

class PokemonService {
  static final Uri _endpoint = Uri.parse(
    'https://pokeapi.co/api/v2/pokemon?limit=151',
  );

  Future<List<Pokemon>> fetchPokemon() async {
    final response = await http.get(_endpoint);
    if (response.statusCode != 200) {
      throw Exception('PokéAPI request failed (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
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

  Future<PokemonDetail> fetchPokemonDetail(String name) async {
    final endpoint = Uri.https(
      'pokeapi.co',
      '/api/v2/pokemon/${Uri.encodeComponent(name)}',
    );
    final response = await http.get(endpoint);
    if (response.statusCode != 200) {
      throw Exception('PokéAPI request failed (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('PokéAPI returned invalid Pokémon details.');
    }
    return PokemonDetail.fromJson(decoded);
  }
}
