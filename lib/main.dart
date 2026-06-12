import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';


void main() {
  runApp(const PokemonApp());
}

class PokemonApp extends StatelessWidget {
  const PokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokémon API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.red,
        useMaterial3: true,
      ),
      home: const PokemonPage(),
    );
  }
}

class PokemonPage extends StatefulWidget {
  const PokemonPage({super.key});

  @override
  State<PokemonPage> createState() => _PokemonPageState();
}

class _PokemonPageState extends State<PokemonPage> {
  static const int _pageSize = 20;

  late final PagingController<int, dynamic> _pagingController =
      PagingController(
    getNextPageKey: (state) {
      if (state.lastPageIsEmpty) return null;
      return state.pages?.length ?? 0;
    },
    fetchPage: _fetchPage,
  );

  Future<List<dynamic>> _fetchPage(int pageKey) async {
    final offset = pageKey * _pageSize;

    final response = await http.get(
      Uri.parse(
        'https://pokeapi.co/api/v2/pokemon?limit=$_pageSize&offset=$offset',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al cargar Pokémon');
    }

    final data = jsonDecode(response.body);

    final List pokemons = data['results'];

    final detailedPokemons = await Future.wait(
      pokemons.map((pokemon) async {
        final detailResponse = await http.get(
          Uri.parse(pokemon['url']),
        );

        if (detailResponse.statusCode == 200) {
          return jsonDecode(detailResponse.body);
        }

        return null;
      }),
    );
    return detailedPokemons
    .where((pokemon) => pokemon != null)
    .toList();
    }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon API Flutter'),
        centerTitle: true,
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: PagingListener(
        controller: _pagingController,
        builder: (context, state, fetchNextPage) {
          return PagedGridView<int, dynamic>(
            state: state,
            fetchNextPage: fetchNextPage,
            padding: const EdgeInsets.all(10),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.82,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            builderDelegate: PagedChildBuilderDelegate<dynamic>(
              itemBuilder: (context, pokemon, index) {
                final name = pokemon['name'];
                final id = pokemon['id'];
                final image =
                    pokemon['sprites']['front_default'];
                final types = pokemon['types'] as List;
                final baseExperience =
                    pokemon['base_experience'];
                final forms = pokemon['forms'] as List;
                final height = pokemon['height'];
                final weight = pokemon['weight'];
                final abilities =
                    pokemon['abilities'] as List;
                final moves =
                    pokemon['moves'] as List;
                final stats =
                    pokemon['stats'] as List;

                return Card(
                  elevation: 6,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Image.network(
                          image,
                          height: 100,
                        ),

                        const SizedBox(height: 5),

                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade100,
                            borderRadius:
                                BorderRadius.circular(
                                    20),
                          ),
                          child: Text(
                            '#$id',
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          name
                              .toString()
                              .toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        Text(
                          'Tipo: ${types.map((t) => t['type']['name']).join(', ')}',
                          textAlign: TextAlign.center,
                        ),

                        Text(
                          'Experiencia: $baseExperience',
                          textAlign: TextAlign.center,
                        ),

                        Text(
                          'Formas: ${forms.map((f) => f['name']).join(', ')}',
                          textAlign: TextAlign.center,
                        ),

                        Text(
                          'Altura: $height',
                          textAlign: TextAlign.center,
                        ),

                        Text(
                          'Peso: $weight',
                          textAlign: TextAlign.center,
                        ),

                        Text(
                          'Habilidades: ${abilities.map((a) => a['ability']['name']).join(', ')}',
                          textAlign: TextAlign.center,
                        ),

                        Text(
                          'Movimientos: ${moves.take(4).map((m) => m['move']['name']).join(', ')}',
                          textAlign: TextAlign.center,
                        ),

                        Text(
                          'Stats: ${stats.take(4).map((s) => '${s['stat']['name']}: ${s['base_stat']}').join(', ')}',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
              firstPageProgressIndicatorBuilder:
                  (_) => const Center(
                child: CircularProgressIndicator(),
              ),

              newPageProgressIndicatorBuilder:
                  (_) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              ),

              firstPageErrorIndicatorBuilder:
                  (_) => const Center(
                child: Text(
                  'Error al cargar Pokémon',
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}