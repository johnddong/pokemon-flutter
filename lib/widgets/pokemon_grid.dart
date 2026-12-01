import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/pokemon.dart';
import 'package:pokemon/models/pokemon_list_item.dart';
import 'package:pokemon/screens/pokemon_detail_screen.dart';
import 'package:pokemon/services/api.dart';
import 'package:pokemon/theme/type_colors.dart';
import 'package:pokemon/widgets/skeletons/type_badge_skeleton.dart';
import 'package:pokemon/widgets/type_badge.dart';

class PokemonGrid extends StatefulWidget {
  const PokemonGrid({super.key, required this.pokemon, this.onReturned});

  final PokemonListItem pokemon;
  final VoidCallback? onReturned;

  @override
  State<PokemonGrid> createState() => _PokemonGridState();
}

class _PokemonGridState extends State<PokemonGrid> {
  late Future<Pokemon> _pokemonDetailFuture;

  @override
  void initState() {
    super.initState();
    // fetch the pokemon details (pass id or name both work)
    _pokemonDetailFuture = PokemonApi.getPokemonByName('${widget.pokemon.id}');
  }

  @override
  void didUpdateWidget(PokemonGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pokemon.id != widget.pokemon.id) {
      _pokemonDetailFuture = PokemonApi.getPokemonByName(
        '${widget.pokemon.id}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pokemon = widget.pokemon;
    final idLabel = '#${pokemon.id.toString().padLeft(4, '0')}';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: cardSurface(Theme.of(context).colorScheme),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PokemonDetailScreen(
                idOrName: '${widget.pokemon.id}',
                title: widget.pokemon.displayName,
              ),
            ),
          );
          if (!mounted) return;
          widget.onReturned?.call();
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          child: FutureBuilder<Pokemon>(
            future: _pokemonDetailFuture,
            builder: (context, snapshot) {
              final types = snapshot.data?.id == pokemon.id
                  ? snapshot.data!.types
                  : null;

              // glow color for image
              final glow = types != null
                  ? typeColor(types.first).withValues(alpha: 0.2)
                  : Colors.transparent;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    idLabel,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final artwork = constraints.biggest.shortestSide;
                        return Center(
                          child: SizedBox(
                            width: artwork,
                            height: artwork,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                ImageFiltered(
                                  imageFilter: ImageFilter.blur(
                                    sigmaX: 8,
                                    sigmaY: 8,
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: glow,
                                    ),
                                  ),
                                ),
                                Image.network(
                                  pokemon.spriteUrl,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Center(
                    child: Text(
                      pokemon.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // circle of types
                  SizedBox(
                    height: 20,
                    child: Center(
                      child: types == null
                          ? const _TypeRowSkeleton()
                          : _TypeRow(types: types),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({required this.types});
  final List<String> types;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < types.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            TypeBadge(type: types[i], radius: 10),
          ],
        ],
      ),
    );
  }
}

class _TypeRowSkeleton extends StatelessWidget {
  const _TypeRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 2; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          const TypeBadgeSkeleton(),
        ],
      ],
    );
  }
}
