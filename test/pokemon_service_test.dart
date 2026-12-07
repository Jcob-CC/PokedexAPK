import 'dart:io';

import 'package:adtfinals_apk/providers/favorites_provider.dart';
import 'package:adtfinals_apk/providers/pokemon_detail_provider.dart';
import 'package:adtfinals_apk/screens/pokemon_detail_screen.dart';
import 'package:adtfinals_apk/screens/pokemon_list_screen.dart';
import 'package:adtfinals_apk/services/pokemon_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

const String _pokemonListJson =
    '{"results":[{"name":"pikachu","url":"https://pokeapi.co/api/v2/pokemon/25/"}]}';

String _pokemonDetailJson({int weight = 60}) {
  return '''
    {
      "name": "pikachu",
      "id": 25,
      "height": 4,
      "weight": $weight,
      "sprites": {
        "other": {"official-artwork": {"front_default": null}},
        "front_default": null
      },
      "types": [{"type": {"name": "electric"}}],
      "stats": [{"base_stat": 35, "stat": {"name": "hp"}}]
    }
  ''';
}

void main() {
  late Directory tempDirectory;
  late Box<String> pokemonListCache;
  late Box<String> pokemonDetailCache;
  late Box<String> favorites;
  final clients = <MockClient>[];

  MockClient createClient(
    Future<http.Response> Function(http.Request) handler,
  ) {
    final client = MockClient(handler);
    clients.add(client);
    return client;
  }

  PokemonService createService(MockClient client) {
    return PokemonService(pokemonListCache, pokemonDetailCache, client: client);
  }

  setUp(() async {
    clients.clear();
    tempDirectory = await Directory.systemTemp.createTemp('pokedex_cache');
    Hive.init(tempDirectory.path);
    pokemonListCache = await Hive.openBox<String>('pokemon_list_cache');
    pokemonDetailCache = await Hive.openBox<String>('pokemon_detail_cache');
    favorites = await Hive.openBox<String>('favorites');
  });

  tearDown(() async {
    for (final client in clients) {
      client.close();
    }
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test(
    'refreshing the list caches it without deleting saved details',
    () async {
      await pokemonDetailCache.put('pikachu', _pokemonDetailJson());
      final client = createClient(
        (_) async => http.Response(_pokemonListJson, 200),
      );
      final service = createService(client);

      final result = await service.fetchPokemon();

      expect(result.pokemon.single.name, 'pikachu');
      expect(service.isOffline, isFalse);
      expect(service.hasCachedDetails('pikachu'), isTrue);
      expect(pokemonListCache.get('pokemon'), _pokemonListJson);
      expect(pokemonDetailCache.containsKey('pikachu'), isTrue);
    },
  );

  test(
    'uses persisted list and detail records after a request fails',
    () async {
      await pokemonListCache.put('pokemon', _pokemonListJson);
      await pokemonDetailCache.put('pikachu', _pokemonDetailJson());
      await pokemonListCache.close();
      await pokemonDetailCache.close();
      pokemonListCache = await Hive.openBox<String>('pokemon_list_cache');
      pokemonDetailCache = await Hive.openBox<String>('pokemon_detail_cache');
      final client = createClient((_) async {
        throw http.ClientException('offline');
      });
      final service = createService(client);

      final result = await service.fetchPokemon();

      expect(service.isOffline, isTrue);
      expect(result.pokemon.single.name, 'pikachu');
      expect(service.hasCachedDetails('pikachu'), isTrue);
    },
  );

  test('loads and labels saved detail data after a request fails', () async {
    final onlineClient = createClient(
      (_) async => http.Response(_pokemonDetailJson(weight: 60), 200),
    );
    await createService(onlineClient).fetchPokemonDetail('pikachu');

    final offlineClient = createClient((_) async {
      throw http.ClientException('offline');
    });
    final service = createService(offlineClient);
    final provider = PokemonDetailProvider(service);
    await provider.fetchPokemonDetail('pikachu');

    expect(provider.error, isNull);
    expect(provider.pokemon?.weight, 60);
    expect(provider.isFromCache, isTrue);
    expect(provider.isCached, isTrue);
    expect(service.isOffline, isTrue);

    provider.dispose();
  });

  test(
    'a successful detail fetch clears offline state and saves its tag',
    () async {
      var requestsSucceed = false;
      final client = createClient((request) async {
        if (!requestsSucceed) {
          throw http.ClientException('offline');
        }
        return http.Response(_pokemonDetailJson(), 200);
      });
      final service = createService(client);

      await expectLater(
        service.fetchPokemon(),
        throwsA(isA<http.ClientException>()),
      );
      expect(service.isOffline, isTrue);

      requestsSucceed = true;
      final provider = PokemonDetailProvider(service);
      await provider.fetchPokemonDetail('pikachu');

      expect(provider.error, isNull);
      expect(provider.isCached, isTrue);
      expect(provider.isFromCache, isFalse);
      expect(service.hasCachedDetails('pikachu'), isTrue);
      expect(service.isOffline, isFalse);

      provider.dispose();
    },
  );

  testWidgets('shows cached and offline indicators in the Pokémon list', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await pokemonListCache.put('pokemon', _pokemonListJson);
      await pokemonDetailCache.put('pikachu', _pokemonDetailJson());
    });
    final client = createClient((_) async {
      throw http.ClientException('offline');
    });

    await tester.pumpWidget(
      ChangeNotifierProvider<PokemonService>.value(
        value: createService(client),
        child: const MaterialApp(home: PokemonListScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('cached'), findsOneWidget);
    expect(find.text('Offline - showing saved data'), findsOneWidget);
  });

  testWidgets('updates list tags after details are fetched successfully', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await pokemonListCache.put('pokemon', _pokemonListJson);
    });
    var detailsAvailable = false;
    final client = createClient((request) async {
      if (detailsAvailable && request.url.path.endsWith('/pokemon/pikachu')) {
        return http.Response(_pokemonDetailJson(), 200);
      }
      throw http.ClientException('offline');
    });
    final service = createService(client);

    await tester.pumpWidget(
      ChangeNotifierProvider<PokemonService>.value(
        value: service,
        child: const MaterialApp(home: PokemonListScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('cached'), findsNothing);
    expect(find.text('Offline - showing saved data'), findsOneWidget);

    detailsAvailable = true;
    final detailProvider = PokemonDetailProvider(service);
    await tester.runAsync(() => detailProvider.fetchPokemonDetail('pikachu'));
    detailProvider.dispose();
    await tester.pump();

    expect(find.text('cached'), findsOneWidget);
    expect(find.text('Offline - showing saved data'), findsNothing);
  });

  testWidgets('shows cached and offline indicators on cached details', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await pokemonDetailCache.put('pikachu', _pokemonDetailJson());
    });
    final client = createClient((_) async {
      throw http.ClientException('offline');
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<PokemonService>.value(
            value: createService(client),
          ),
          ChangeNotifierProvider(create: (_) => FavoritesProvider(favorites)),
        ],
        child: const MaterialApp(
          home: PokemonDetailScreen(pokemonName: 'pikachu'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('cached'), findsOneWidget);
    expect(find.text('Offline - showing saved data'), findsOneWidget);
  });

  testWidgets('shows offline status after a detail request fails', (
    tester,
  ) async {
    final client = createClient((_) async {
      throw http.ClientException('offline');
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<PokemonService>.value(
            value: createService(client),
          ),
          ChangeNotifierProvider(create: (_) => FavoritesProvider(favorites)),
        ],
        child: const MaterialApp(
          home: PokemonDetailScreen(pokemonName: 'pikachu'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final errorMessage = tester.widget<Text>(
      find.text('Could not load Pokémon details.'),
    );
    expect(errorMessage.textAlign, TextAlign.center);
    expect(find.textContaining('ClientException'), findsNothing);
    expect(find.text('Offline - showing saved data'), findsOneWidget);
  });
}
