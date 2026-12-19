import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:pokemon/extensions/string_capitalized.dart';
import 'package:pokemon/models/generation_info.dart';
import 'package:pokemon/models/series_list_item.dart';
import 'package:pokemon/models/type_info.dart';
import 'package:pokemon/screens/pokemon_favorite_screen.dart';
import 'package:pokemon/screens/pokemon_generation_screen.dart';
import 'package:pokemon/screens/pokemon_type_screen.dart';
import 'package:pokemon/screens/series_screen.dart';
import 'package:pokemon/services/tcgdex_api.dart';
import 'package:pokemon/theme/region_starters.dart';
import 'package:pokemon/theme/spacing.dart';
import 'package:pokemon/theme/type_colors.dart';
import 'package:pokemon/theme/type_mascots.dart';
import 'package:pokemon/widgets/pokemon_grid.dart';
import 'package:pokemon/widgets/section_header.dart';
import 'package:pokemon/widgets/series_card.dart';
import 'package:pokemon/widgets/skeletons/image_shimmer.dart';
import 'pokemon_detail_screen.dart';
import 'package:pokemon/services/api.dart';
import 'package:pokemon/models/pokemon_list_item.dart';
import 'package:pokemon/widgets/search_field.dart';

class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({
    super.key,
    required this.title,
    required this.onToggleTheme,
  });

  final String title;
  final VoidCallback onToggleTheme;

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  // search fn
  int _searchFieldKey = 0; // force rebuild of search field
  void _search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return;

    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (context) => PokemonDetailScreen(idOrName: q),
          ),
        )
        .then((_) {
          if (!mounted) return;
          setState(() {
            _searchFieldKey++;
          });
        });
  }

  // search query
  List<PokemonListItem> _catalog = [];
  Future<void> _loadNames() async {
    try {
      final catalog = await PokemonApi.getAllPokemon();
      setState(() {
        _catalog = catalog;
      });
    } catch (_) {}
  }

  // load all types
  List<TypeInfo> _types = [];
  Future<void> _loadTypes() async {
    try {
      final sortedTypes = await PokemonApi.getTypeInfoList();
      if (!mounted) return;
      setState(() {
        _types = sortedTypes;
      });
    } catch (_) {}
  }

  // load all generations
  List<GenerationInfo> _generations = [];
  Future<void> _loadGenerations() async {
    try {
      final generations = await PokemonApi.getAllGenerations();
      setState(() {
        _generations = generations;
      });
    } catch (_) {}
  }

  // placeholder for By series section
  static const int _seriesPlaceholderCount = 8;
  // placeholder for By type section
  static const int _typePlaceholderCount = 18;
  // load more pokémon
  final List<PokemonListItem> _pokemon = [];
  static const int _pageSize = 10;
  int _offset = 0;
  int _count = 0;
  bool _isLoading = false;
  bool _hasMore = true;
  String? _error;

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final page = await PokemonApi.getPokemon(
        limit: _pageSize,
        offset: _offset,
      );
      setState(() {
        _pokemon.addAll(page.items);
        _offset += page.items.length;
        _hasMore = page.items.length >= _pageSize;
        _count = page.totalCount;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // load Mega Evolution series
  List<SeriesListItem>? _allSeries;
  Future<void> _loadSeries() async {
    try {
      final allSeries = await TcgdexApi.getAllSeries();
      // remove series with no logo
      allSeries.removeWhere(
        (series) => series.logo == null || series.logo!.isEmpty,
      );

      setState(() {
        _allSeries = allSeries;
      });
    } catch (_) {
      setState(() {
        _allSeries = [];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSeries();
    _loadTypes();
    _loadGenerations();
    _loadNames();
    _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // search autocomplete
        title: SearchField(
          key: ValueKey(_searchFieldKey),
          catalog: _catalog,
          onSearch: _search,
        ),
        actions: [
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.bookmark_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PokemonFavoriteScreen(),
                ),
              );
            },
          ),
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Theme.of(context).brightness == Brightness.dark
                ? const Icon(Icons.light_mode)
                : const Icon(Icons.dark_mode),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // By series section
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'By series',
              subtitle: _allSeries == null
                  ? '' // empty space
                  : '${_allSeries!.length} series',
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.belowTitle,
                bottom: AppSpacing.betweenSections,
              ),
              child: SizedBox(
                height: 96,
                child: Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.screen),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _allSeries?.length ?? _seriesPlaceholderCount,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.gridGap),
                    itemBuilder: (context, index) {
                      // placeholder for By series section
                      if (_allSeries == null) {
                        return SizedBox(
                          width: 100,
                          child: Material(
                            color: cardSurface(Theme.of(context).colorScheme),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        );
                      }
                      final series = _allSeries![index];
                      return SizedBox(
                        width: 100,
                        child: SeriesCard(
                          id: series.id,
                          name: series.name,
                          logo: series.logo,
                          onTap: (seriesId) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    SeriesScreen(series: series),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          // By type section
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'By type',
              subtitle:
                  '${_types.isEmpty ? _typePlaceholderCount : _types.length} types',
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.belowTitle,
              AppSpacing.screen,
              AppSpacing.betweenSections,
            ),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.gridGap,
              crossAxisSpacing: AppSpacing.gridGap,
              childAspectRatio: 1.8,
              children: [
                // placeholder for By type section
                if (_types.isEmpty)
                  for (var i = 0; i < _typePlaceholderCount; i++)
                    Material(
                      color: cardSurface(Theme.of(context).colorScheme),
                      borderRadius: BorderRadius.circular(16),
                    )
                else
                  for (final type in _types) _typeCard(type),
              ],
            ),
          ),
          // By region section
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'By region',
              subtitle: _generations.isEmpty
                  ? null
                  : '${_generations.length} generations, each with its own starters',
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.belowTitle,
              AppSpacing.screen,
              AppSpacing.betweenSections,
            ),
            sliver: SliverList.separated(
              itemCount: _generations.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.gridGap),
              itemBuilder: (context, index) {
                final generation = _generations[index];

                return Material(
                  color: cardSurface(Theme.of(context).colorScheme),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PokemonGenerationScreen(
                            generation: generation,
                            generations: _generations,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            generation.generationLabel,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  generation.displayName,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                              for (final (i, id) in regionStarterId(
                                generation.id,
                              ).indexed)
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: i == 0 ? 0 : 10,
                                  ),
                                  child: SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: Transform.scale(
                                      scale: 1.35,
                                      child: Image.network(
                                        starterSpriteUrl(id),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          Text('${generation.count} Pokémon'),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // All Pokémon section
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'All Pokémon',
              subtitle: 'By Pokédex number',
              trailing: _count == 0
                  ? null
                  : '${NumberFormat('#,###', 'en_US').format(_count)} Pokemon',
            ),
          ),
          if (_error != null && _pokemon.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Could not load Pokémon')),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.belowTitle,
                AppSpacing.screen,
                0,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.gridGap,
                  crossAxisSpacing: AppSpacing.gridGap,
                  childAspectRatio: 1,
                ),
                itemCount: _pokemon.length,
                itemBuilder: (context, index) =>
                    PokemonGrid(pokemon: _pokemon[index]),
              ),
            ),
          // Load more button
          if (_hasMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Center(
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : TextButton.icon(
                          label: Text(
                            'Load more',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          onPressed: _loadMore,
                          icon: const Icon(Icons.arrow_downward),
                          iconAlignment: IconAlignment.end,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // type card widget
  Widget _typeCard(TypeInfo type) {
    final scheme = Theme.of(context).colorScheme;
    final hue = typeColor(type.name);

    return Material(
      color: cardSurface(scheme),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  PokemonTypeScreen(type: type.name, typeInfo: _types),
            ),
          );
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                hue.withValues(alpha: 0.2), // grow at title
                hue.withValues(alpha: 0), // fade at sprite
              ],
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.name.capitalized,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      '${type.count} Pokémon',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 4,
                bottom: 0,
                child: Image.network(
                  typeMascotUrl(type.name),
                  width: 88,
                  height: 88,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
