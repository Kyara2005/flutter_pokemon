import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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
  List<dynamic> allPokemons = [];
  List<dynamic> filteredPokemons = [];
  final TextEditingController searchController = TextEditingController();
  Future<void> fetchPokemons() async {
    final response = await http.get(
      Uri.parse(
        'https://pokeapi.co/api/v2/pokemon?limit=50',
        ),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List pokemons = data['results'];
        List detailedPokemons = [];

        for (var pokemon in pokemons) {
          final detailResponse =
              await http.get(Uri.parse(pokemon['url']));

          if (detailResponse.statusCode == 200) {
            detailedPokemons.add(
              jsonDecode(detailResponse.body),
            );
          }
        }

        setState(() {
          allPokemons = detailedPokemons;
          filteredPokemons = detailedPokemons;
        });
      }
    }

  @override
  void initState() {
    super.initState();
    fetchPokemons();
  }

  void searchPokemon(String query) {
    setState(() {
      filteredPokemons = allPokemons.where((pokemon) {
        return pokemon['name'].toString().toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon API Flutter'),
        centerTitle: true,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: searchPokemon,
              decoration: InputDecoration(
                hintText: 'Buscar Pokémon...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: allPokemons.isEmpty ? const Center( child: CircularProgressIndicator(), ) : GridView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: filteredPokemons.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.82,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                  final name = filteredPokemons[index]['name'];
                  final id = filteredPokemons[index]['id'];
                  final image = filteredPokemons[index]['sprites']['front_default'];
                  final types = filteredPokemons[index]['types'] as List;
                  final baseExperience = filteredPokemons[index]['base_experience'];
                  final forms = filteredPokemons[index]['forms'] as List;
                  final height = filteredPokemons[index]['height'];
                  final weight = filteredPokemons[index]['weight'];
                  final abilities = filteredPokemons[index]['abilities'] as List;
                  final moves = filteredPokemons[index]['moves'] as List;
                  final stats = filteredPokemons[index]['stats'] as List;

                return Card(
                  elevation: 6,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular( 20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment .center,
                    children: [
                      Image.network(
                        image,
                        height: 100,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) {
                            return child;
                          }
                          return const SizedBox(
                            height: 100,
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                      ),
                      const SizedBox( height: 5),
                      Container(
                        padding: const EdgeInsets .symmetric( horizontal: 10, vertical: 4, ),
                        decoration: BoxDecoration(
                          color: Colors.red .shade100,
                          borderRadius: BorderRadius .circular( 20),
                        ),
                        child: Text(
                          '#$id',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox( height: 10),
                      Text(
                        name .toString() .toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Tipo: ${types.map((t) => t['type']['name']).join(', ')}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        'Experiencia Base: $baseExperience',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        'Formas: ${forms.map((f) => f['name']).join(', ')}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        'Altura: $height',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        'Peso: $weight',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        'Habilidades: ${abilities.map((a) => a['ability']['name']).join(', ')}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        'Movimientos: ${moves.take(4).map((m) => m['move']['name']).join(', ')}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        'Stats: ${stats.take(4).map((s) => '${s['stat']['name']}: ${s['base_stat']}').join(', ')}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
  
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}