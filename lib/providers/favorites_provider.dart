import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._favoritesBox);

  final Box<String> _favoritesBox;

  bool isFavorite(String name) => _favoritesBox.containsKey(name);

  List<String> get favoriteNames =>
      _favoritesBox.values.toList(growable: false);

  Future<void> toggle(String name) async {
    if (isFavorite(name)) {
      await _favoritesBox.delete(name);
    } else {
      await _favoritesBox.put(name, name);
    }
    notifyListeners();
  }
}
