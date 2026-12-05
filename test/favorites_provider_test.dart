import 'dart:io';

import 'package:adtfinals_apk/providers/favorites_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('pokedex_favorites');
    Hive.init(tempDirectory.path);
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('favorite names remain saved after reopening the Hive box', () async {
    final box = await Hive.openBox<String>('favorites');
    final favorites = FavoritesProvider(box);

    await favorites.toggle('pikachu');

    expect(favorites.isFavorite('pikachu'), isTrue);
    expect(favorites.favoriteNames, ['pikachu']);

    await box.close();
    final reopenedBox = await Hive.openBox<String>('favorites');
    final reopenedFavorites = FavoritesProvider(reopenedBox);

    expect(reopenedFavorites.isFavorite('pikachu'), isTrue);
    expect(reopenedFavorites.favoriteNames, ['pikachu']);
  });
}
