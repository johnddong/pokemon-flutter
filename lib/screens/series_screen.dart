import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/card_list_item.dart';
import 'package:pokemon/models/series.dart';
import 'package:pokemon/models/series_list_item.dart';
import 'package:pokemon/screens/card_detail.dart';
import 'package:pokemon/services/tcgdex_api.dart';
import 'package:pokemon/theme/spacing.dart';
import 'package:pokemon/theme/type_colors.dart';
import 'package:pokemon/widgets/card_preview_overlay.dart';
import 'package:pokemon/widgets/section_header.dart';
import 'package:pokemon/widgets/skeletons/image_shimmer.dart';

class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key, required this.series, this.initialSetId});

  final SeriesListItem series;
  final String? initialSetId;

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  String? _selectedSetId;
  late Future<Series> _seriesFuture;
  final _pageController = PageController();
  final _tabScrollController = ScrollController();
  final Map<String, Future<Set>> _setFuture = {};
  bool _animatingToPage = false;
  bool _didJumpToInitialSet = false;

  @override
  void initState() {
    super.initState();
    // series future
    _seriesFuture = TcgdexApi.getSeriesById(widget.series.id);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabScrollController.dispose();
    super.dispose();
  }

  void _scrollTabIntoView(int index) {
    if (!_tabScrollController.hasClients) return;
    const itemExtent = 100.0 + AppSpacing.gridGap;
    final viewport = _tabScrollController.position.viewportDimension;
    final max = _tabScrollController.position.maxScrollExtent;
    // put item center under viewport center
    final target = itemExtent * index + 100 / 2 - viewport / 2;

    _tabScrollController.animateTo(
      target.clamp(0.0, max),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _animateToSetPage(int index) async {
    _animatingToPage = true;
    try {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } finally {
      if (mounted) {
        _animatingToPage = false;
      }
    }
  }

  // get cards by set id
  Future<Set> _cacheSet(String setId) {
    return _setFuture.putIfAbsent(setId, () async {
      try {
        return await TcgdexApi.getSetById(setId);
      } catch (_) {
        // remove from cache if error
        _setFuture.remove(setId);
        rethrow;
      }
    });
  }

  // max 3 initials of set name
  Widget logoFallback(BuildContext context, String name) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Text(
        name
            .split(' ')
            .where((w) => w.isNotEmpty)
            .map((w) => w[0])
            .take(3)
            .join()
            .toUpperCase(),
        style: textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.series.name)),
      body: FutureBuilder<Series>(
        future: _seriesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load series ${snapshot.error}'),
            );
          }

          if (snapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final series = snapshot.data;
          // api bug, due to no match found with passing seriesId on series.sets
          // set the selected set id to the first set id
          _selectedSetId ??= widget.initialSetId ?? series!.sets.first.id;

          // selected set
          final selectedSet = series!.sets.firstWhere(
            (set) => set.id == _selectedSetId,
            orElse: () => series.sets.first,
          );

          // get index of selected set for jumping to initial set
          final index = series.sets.indexWhere(
            (set) => set.id == selectedSet.id,
          );

          // jump to initial set if initial set id is provided
          if (!_didJumpToInitialSet && index > 0) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || _didJumpToInitialSet) return;
              // wait for pageview to be attached
              if (!_pageController.hasClients) return;

              _didJumpToInitialSet = true;
              _pageController.jumpToPage(index);
              _scrollTabIntoView(index);
            });
          }

          final colorScheme = Theme.of(context).colorScheme;
          final textTheme = Theme.of(context).textTheme;

          return Column(
            children: [
              SizedBox(
                height: 96,
                child: Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.screen),
                  child: ListView.separated(
                    controller: _tabScrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: series.sets.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.gridGap),
                    itemBuilder: (context, index) {
                      final set = series.sets[index];
                      final selected = set.id == selectedSet.id;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSetId = set.id;
                          });
                          // scroll tab into view
                          _scrollTabIntoView(index);
                          // animate to set page
                          _animateToSetPage(index);
                        },
                        child: SizedBox(
                          width: 100,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Material(
                                  color: cardSurface(colorScheme),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: selected
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child:
                                        set.logo != null && set.logo!.isNotEmpty
                                        ? Image.network(
                                            '${set.logo}.webp',
                                            fit: BoxFit.contain,
                                            loadingBuilder:
                                                (context, child, progress) {
                                                  if (progress == null) {
                                                    return child;
                                                  }
                                                  return const ImageShimmer();
                                                },
                                            errorBuilder: (_, _, _) =>
                                                Image.network(
                                                  '${set.logo}.png',
                                                  fit: BoxFit.contain,
                                                  errorBuilder: (_, _, _) =>
                                                      logoFallback(
                                                        context,
                                                        set.name,
                                                      ),
                                                ),
                                          )
                                        // max 3 initials of set name
                                        : logoFallback(context, set.name),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                set.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: selected
                                      ? colorScheme.onSurface
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.belowTitle),
              FutureBuilder<Set>(
                future: _cacheSet(selectedSet.id),
                builder: (context, snapshot) {
                  final data = snapshot.data;
                  final date = data != null && data.id == selectedSet.id
                      ? data.formattedReleaseDate
                      : null;
                  final symbol = selectedSet.symbol;
                  return SectionHeader(
                    leading: symbol != null
                        ? Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Image.network(
                              '$symbol.webp',
                              fit: BoxFit.contain,
                              width: 24,
                              height: 24,
                              // fallback to initial of set name
                              errorBuilder: (_, _, _) {
                                return _leadingInitial(
                                  context,
                                  selectedSet.name,
                                );
                              },
                            ),
                          )
                        : null,
                    title: selectedSet.name,
                    subtitle: 'Cards: ${selectedSet.cardCount.total}',
                    trailing: date == null ? null : 'Released $date',
                  );
                },
              ),
              const SizedBox(height: AppSpacing.belowTitle),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: series.sets.length,
                  onPageChanged: (index) {
                    // if animating to page, don't change the selected set
                    if (_animatingToPage) return;

                    setState(() {
                      _selectedSetId = series.sets[index].id;
                    });

                    // scroll tab into view
                    _scrollTabIntoView(index);
                  },
                  itemBuilder: (_, index) {
                    final setId = series.sets[index].id;
                    return FutureBuilder<Set>(
                      future: _cacheSet(setId),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Could not load cards ${snapshot.error}',
                            ),
                          );
                        }

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final set = snapshot.data!;
                        final cards = set.cards ?? const <CardListItem>[];

                        return GridView.builder(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.screen,
                            0,
                            AppSpacing.screen,
                            AppSpacing.betweenSections,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: AppSpacing.gridGap,
                                crossAxisSpacing: AppSpacing.gridGap,
                                childAspectRatio: .65,
                              ),
                          itemCount: cards.length,
                          itemBuilder: (context, index) {
                            final card = cards[index];

                            return _CardGridTile(
                              card: card,
                              totalCards: cards.length,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => CardDetailScreen(
                                      cardId: card.id,
                                      series: widget.series,
                                    ),
                                  ),
                                );
                              },
                              onPreview: card.previewImageUrl == null
                                  ? null
                                  : () {
                                      showCardPreview(
                                        context: context,
                                        cards: cards,
                                        initialIndex: index,
                                        series: widget.series,
                                      );
                                    },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// leading initial of set name
Widget _leadingInitial(BuildContext context, String setName) {
  final textTheme = Theme.of(context).textTheme;
  final colorScheme = Theme.of(context).colorScheme;

  return DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: colorScheme.onSurface),
    ),
    child: SizedBox(
      width: 24,
      height: 24,
      child: Center(
        child: Text(
          setName.isNotEmpty ? setName[0].toUpperCase() : '',
          style: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
            height: 1,
          ),
        ),
      ),
    ),
  );
}

// card grid tile
class _CardGridTile extends StatelessWidget {
  const _CardGridTile({
    required this.card,
    required this.totalCards,
    required this.onTap,
    required this.onPreview,
  });

  final CardListItem card;
  final int totalCards;
  final VoidCallback onTap;
  final VoidCallback? onPreview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: cardSurface(colorScheme),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        onLongPress: onPreview,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Expanded(
                child: card.imageUrl != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            card.imageUrl!,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const ImageShimmer();
                            },
                            errorBuilder: (_, _, _) {
                              return Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 38,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              );
                            },
                          ),
                          if (onPreview != null)
                            Positioned(
                              right: 7,
                              bottom: 7,
                              child: IconButton(
                                visualDensity: VisualDensity.compact,
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black12,
                                  foregroundColor: Colors.white,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                onPressed: onPreview,
                                icon: const Icon(Icons.open_in_full, size: 16),
                                tooltip: 'Preview card',
                              ),
                            ),
                        ],
                      )
                    : Center(child: Text(card.name)),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        card.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${card.formattedLocalId}/$totalCards',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
