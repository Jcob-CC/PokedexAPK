import 'package:adtfinals_apk/models/pokemon_detail.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _pokemonJson({
  String? artworkUrl,
  String fallbackUrl = 'https://example.com/front.png',
}) {
  return {
    'name': 'bulbasaur',
    'id': 1,
    'height': 7,
    'weight': 69,
    'sprites': {
      'other': {
        'official-artwork': {'front_default': artworkUrl},
      },
      'front_default': fallbackUrl,
    },
    'types': [
      {
        'slot': 1,
        'type': {'name': 'grass'},
      },
      {
        'slot': 2,
        'type': {'name': 'poison'},
      },
    ],
    'stats': [
      {
        'base_stat': 45,
        'stat': {'name': 'hp'},
      },
      {
        'base_stat': 49,
        'stat': {'name': 'attack'},
      },
    ],
  };
}

void main() {
  test('parses nested types and base stats and prefers official artwork', () {
    final pokemon = PokemonDetail.fromJson(
      _pokemonJson(artworkUrl: 'https://example.com/art.png'),
    );

    expect(pokemon.name, 'bulbasaur');
    expect(pokemon.id, 1);
    expect(pokemon.imageUrl, 'https://example.com/art.png');
    expect(pokemon.types, ['grass', 'poison']);
    expect(pokemon.height, 7);
    expect(pokemon.weight, 69);
    expect(pokemon.stats, {'hp': 45, 'attack': 49});
  });

  test('uses the front sprite when official artwork is unavailable', () {
    final pokemon = PokemonDetail.fromJson(_pokemonJson());

    expect(pokemon.imageUrl, 'https://example.com/front.png');
  });
}
