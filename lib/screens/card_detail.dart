import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/card.dart' as tcgdex;
import 'package:pokemon/models/series_list_item.dart';
import 'package:pokemon/screens/pokemon_detail_screen.dart';
import 'package:pokemon/screens/series_screen.dart';
import 'package:pokemon/services/tcgdex_api.dart';
import 'package:pokemon/theme/type_colors.dart';
import 'package:pokemon/widgets/link_text.dart';
import 'package:pokemon/widgets/load_error_view.dart';
import 'package:pokemon/widgets/skeletons/image_shimmer.dart';
import 'package:pokemon/widgets/type_badge.dart';

class CardDetailScreen extends StatefulWidget {
  const CardDetailScreen({super.key, required this.cardId, this.series});

  final String cardId;
  final SeriesListItem? series;

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  late Future<tcgdex.Card> _cardFuture;

  @override
  void initState() {
    super.initState();
    _cardFuture = TcgdexApi.getCardById(widget.cardId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder<tcgdex.Card>(
        future: _cardFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return LoadErrorView(
              icon: Icons.style_outlined,
              errorMessage: 'Card not found',
            );
          }

          if (snapshot.data == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final card = snapshot.data!;
          final textTheme = Theme.of(context).textTheme;
          final colorScheme = Theme.of(context).colorScheme;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (card.imageUrl != null)
                Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: 337,
                    child: Image.network(
                      card.imageUrl!,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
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
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                spacing: 8,
                children: [
                  // Card name
                  Expanded(
                    child: Text(
                      card.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 4,
                    children: [
                      if (card.hp != null)
                        // HP
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: 4,
                          children: [
                            Text(
                              'HP',
                              style: textTheme.labelMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${card.hp}',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      // Types badges
                      if (card.types != null)
                        for (var type in card.types!)
                          TypeBadge(type: tcgTypeKey(type), radius: 12),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                spacing: 6,
                children: [
                  // Stage
                  if (card.stage != null)
                    Text(
                      card.stage!,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  // Circle icon
                  if (card.stage != null && card.evolveFrom != null)
                    Icon(
                      Icons.circle,
                      size: 4,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  // Evolves from
                  if (card.evolveFrom != null)
                    Flexible(
                      child: Text(
                        'Evolves from ${card.evolveFrom!}',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // Description
              if (card.description != null)
                Text(
                  card.description!,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              // Abilities
              if (card.validAbilities.isNotEmpty) ...[
                const SizedBox(height: 16),
                _AbilitySection(abilities: card.validAbilities),
              ],
              // Attacks
              if (card.attacks != null) ...[
                const SizedBox(height: 16),
                _AttackSection(attacks: card.attacks!),
              ],
              // Weaknesses / Resistances / Retreat
              if (card.category == 'Pokemon') ...[
                const SizedBox(height: 16),
                _BattleStatsSection(
                  weaknesses: card.weaknesses,
                  resistances: card.resistances,
                  retreat: card.retreat,
                ),
              ],
              // Details
              const SizedBox(height: 16),
              _DetailsSection(card: card, series: widget.series),
              // Link to pokemon detail screen
              if (card.dexId != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  label: const Text('View Pokémon'),
                  icon: const Icon(Icons.catching_pokemon),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => PokemonDetailScreen(
                          idOrName: '${card.dexId!.first}',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

// Abilities Section
class _AbilitySection extends StatelessWidget {
  const _AbilitySection({required this.abilities});

  final List<tcgdex.Ability> abilities;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: cardSurface(colorScheme),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final (index, ability) in abilities.indexed) ...[
              Row(
                spacing: 8,
                children: [
                  // Ability type
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: ShapeDecoration(
                      color: colorScheme.primaryContainer,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      ability.type,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Ability name
                  Expanded(
                    child: Text(
                      ability.name!,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                ability.effect!,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              // Separator
              if (index < abilities.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

// Attacks Section
class _AttackSection extends StatelessWidget {
  const _AttackSection({required this.attacks});

  final List<tcgdex.Attack> attacks;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attacks',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Material(
          color: cardSurface(colorScheme),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                for (final (index, attack) in attacks.indexed) ...[
                  Row(
                    spacing: 4,
                    children: [
                      // Attack badges
                      if (attack.cost != null)
                        for (var cost in attack.cost!)
                          TypeBadge(type: tcgTypeKey(cost), radius: 10),
                      // Attack name
                      if (attack.name != null) ...[
                        if (attack.cost != null) const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            attack.name!,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ] else
                        // keep Attack damage aligned to the right
                        const Spacer(),
                      // Attack damage
                      if (attack.damage != null)
                        Text(
                          attack.damage!,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  // Effect
                  if (attack.effect != null)
                    Text(
                      attack.effect!,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  // Separator
                  if (index < attacks.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Weaknesses / Resistances / Retreat Section
class _BattleStatsSection extends StatelessWidget {
  const _BattleStatsSection({this.weaknesses, this.resistances, this.retreat});

  final List<tcgdex.Weakness>? weaknesses;
  final List<tcgdex.Resistance>? resistances;
  final int? retreat;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Weaknesses
        Expanded(
          child: Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weakness',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              if (weaknesses != null)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var weakness in weaknesses!)
                      Row(
                        spacing: 4,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TypeBadge(
                            type: tcgTypeKey(weakness.type),
                            radius: 10,
                          ),
                          if (weakness.value != null) Text(weakness.value!),
                        ],
                      ),
                  ],
                )
              else
                const Text('None'),
            ],
          ),
        ),
        // Resistances
        Expanded(
          child: Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resistance',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              if (resistances != null)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var resistance in resistances!)
                      Row(
                        spacing: 4,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TypeBadge(
                            type: tcgTypeKey(resistance.type),
                            radius: 10,
                          ),
                          if (resistance.value != null) Text(resistance.value!),
                        ],
                      ),
                  ],
                )
              else
                const Text('None'),
            ],
          ),
        ),
        // Retreat
        Expanded(
          child: Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Retreat',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
              if (retreat != null && retreat! > 0)
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < retreat!; i++)
                      TypeBadge(type: tcgTypeKey('colorless'), radius: 10),
                  ],
                )
              else
                const Text('None'),
            ],
          ),
        ),
      ],
    );
  }
}

// Details Section
class _DetailsSection extends StatelessWidget {
  const _DetailsSection({required this.card, this.series});

  final tcgdex.Card card;
  final SeriesListItem? series;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Details',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Material(
          color: cardSurface(colorScheme),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 8,
              children: [
                Row(
                  children: [
                    const _DetailLabel('Set'),
                    if (card.set.symbol != null)
                      Image.network(
                        '${card.set.symbol}.webp',
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        frameBuilder: (_, child, frame, _) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: child,
                            ),
                          );
                        },
                      ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: series == null
                            ? Text(card.set.name)
                            : InkWell(
                                child: LinkText(card.set.name),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => SeriesScreen(
                                        series: series!,
                                        initialSetId: card.set.id,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const _DetailLabel('Number'),
                    Text('${card.localId} / ${card.set.cardCount.total}'),
                  ],
                ),
                Row(
                  children: [
                    const _DetailLabel('Rarity'),
                    Expanded(child: Text(card.rarity)),
                  ],
                ),
                if (card.illustrator != null)
                  Row(
                    children: [
                      const _DetailLabel('Illustrator'),
                      Expanded(child: Text(card.illustrator!)),
                    ],
                  ),
                if (card.regulationMark != null)
                  Row(
                    children: [
                      const _DetailLabel('Regulation'),
                      Text(card.regulationMark!),
                    ],
                  ),
                Row(
                  children: [
                    const _DetailLabel('Legal'),
                    if (card.legal.standard || card.legal.expanded)
                      Row(
                        spacing: 8,
                        children: [
                          if (card.legal.standard) Text('Standard'),
                          if (card.legal.expanded) Text('Expanded'),
                        ],
                      )
                    else
                      const Text('None'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Detail Label
class _DetailLabel extends StatelessWidget {
  const _DetailLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 100,
      child: Text(label, style: TextStyle(color: colorScheme.onSurfaceVariant)),
    );
  }
}
