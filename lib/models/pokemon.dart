class Pokemon {
  const Pokemon({required this.name});

  final String name;

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    if (name is! String) {
      throw const FormatException('Pokémon response is missing a name.');
    }

    return Pokemon(name: name);
  }

  String get displayName =>
      name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
}
