import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/pokemon_list_item.dart';
import 'package:pokemon/services/favorites_store.dart';
import 'package:pokemon/theme/spacing.dart';
import 'package:pokemon/widgets/pokemon_grid.dart';
import 'package:pokemon/widgets/section_header.dart';

class PokemonFavoriteScreen extends StatefulWidget {
  const PokemonFavoriteScreen({super.key});

  @override
  State<PokemonFavoriteScreen> createState() => _PokemonFavoriteScreenState();
}

class _PokemonFavoriteScreenState extends State<PokemonFavoriteScreen> {
  late Future<List<PokemonListItem>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    // get favorites
    _favoritesFuture = FavoritesStore.getItems();
  }

  void _reloadFavorites() {
    final future = FavoritesStore.getItems();
    setState(() {
      _favoritesFuture = future;
    });
  }

  Future<void> _confirmClearFavorites() async {
    final confirmed = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('Clear favorites'),
        content: const Text('Clear all?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    // either close dialog or click no button
    if (confirmed != true) return;

    await FavoritesStore.clear();
    if (!mounted) return;
    _reloadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PokemonListItem>>(
      future: _favoritesFuture,
      builder: (context, snapshot) {
        final favorites = snapshot.data ?? [];

        Widget body;

        if (snapshot.hasError) {
          body = Center(child: Text('Error: ${snapshot.error}'));
        } else if (snapshot.connectionState == ConnectionState.waiting) {
          body = const Center(child: CircularProgressIndicator());
        } else {
          body = Column(
            children: [
              SectionHeader(
                title: 'Favorites',
                trailing: '${favorites.length} Pokémon',
              ),
              SizedBox(height: AppSpacing.belowTitle),
              Expanded(
                child: favorites.isEmpty
                    ? const Center(child: Text('No favorites yet'))
                    : GridView.builder(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.screen,
                          0,
                          AppSpacing.screen,
                          AppSpacing.betweenSections,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: AppSpacing.gridGap,
                          crossAxisSpacing: AppSpacing.gridGap,
                          childAspectRatio: 1,
                        ),
                        itemCount: favorites.length,
                        itemBuilder: (context, index) {
                          return PokemonGrid(
                            pokemon: favorites[index],
                            onReturned: _reloadFavorites,
                          );
                        },
                      ),
              ),
            ],
          );
        }

        return Scaffold(
          appBar: AppBar(
            actions: [
              if (favorites.isNotEmpty) ...[
                IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: 'Clear favorites',
                  onPressed: _confirmClearFavorites,
                ),
              ],
              IconButton(
                icon: const Icon(Icons.home_outlined),
                tooltip: 'Home',
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
          body: body,
        );
      },
    );
  }
}
