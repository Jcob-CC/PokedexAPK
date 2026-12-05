class PokemonDetail {
  const PokemonDetail({
    required this.name,
    required this.id,
    required this.imageUrl,
    required this.types,
    required this.height,
    required this.weight,
    required this.stats,
  });

  final String name;
  final int id;
  final String? imageUrl;
  final List<String> types;
  final int height;
  final int weight;
  final Map<String, int> stats;

  String get displayName =>
      name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final id = json['id'];
    final height = json['height'];
    final weight = json['weight'];
    final sprites = json['sprites'];

    if (name is! String ||
        id is! int ||
        height is! int ||
        weight is! int ||
        sprites is! Map<String, dynamic>) {
      throw const FormatException('PokéAPI returned invalid Pokémon details.');
    }

    final other = sprites['other'];
    final artwork = other is Map<String, dynamic>
        ? other['official-artwork']
        : null;
    final artworkUrl = artwork is Map<String, dynamic>
        ? artwork['front_default']
        : null;
    final fallbackUrl = sprites['front_default'];
    final imageUrl = artworkUrl is String
        ? artworkUrl
        : fallbackUrl is String
        ? fallbackUrl
        : null;

    final rawTypes = json['types'];
    if (rawTypes is! List) {
      throw const FormatException('PokéAPI returned invalid Pokémon types.');
    }
    final types = <String>[];
    for (final item in rawTypes) {
      if (item is! Map<String, dynamic> ||
          item['type'] is! Map<String, dynamic>) {
        throw const FormatException(
          'PokéAPI returned an invalid Pokémon type.',
        );
      }
      final typeName = (item['type'] as Map<String, dynamic>)['name'];
      if (typeName is! String) {
        throw const FormatException(
          'PokéAPI returned an invalid Pokémon type.',
        );
      }
      types.add(typeName);
    }

    final rawStats = json['stats'];
    if (rawStats is! List) {
      throw const FormatException('PokéAPI returned invalid Pokémon stats.');
    }
    final stats = <String, int>{};
    for (final item in rawStats) {
      if (item is! Map<String, dynamic> ||
          item['stat'] is! Map<String, dynamic> ||
          item['base_stat'] is! int) {
        throw const FormatException(
          'PokéAPI returned an invalid Pokémon stat.',
        );
      }
      final statName = (item['stat'] as Map<String, dynamic>)['name'];
      if (statName is! String) {
        throw const FormatException(
          'PokéAPI returned an invalid Pokémon stat.',
        );
      }
      stats[statName] = item['base_stat'] as int;
    }

    return PokemonDetail(
      name: name,
      id: id,
      imageUrl: imageUrl,
      types: List.unmodifiable(types),
      height: height,
      weight: weight,
      stats: Map.unmodifiable(stats),
    );
  }
}
