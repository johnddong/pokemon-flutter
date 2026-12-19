import 'package:material_ui/material_ui.dart';
import 'package:pokemon/theme/type_colors.dart';
import 'package:pokemon/widgets/skeletons/image_shimmer.dart';

class SeriesCard extends StatelessWidget {
  const SeriesCard({
    super.key,
    required this.id,
    required this.name,
    this.logo,
    this.cardCount,
    required this.onTap,
  });

  final String id;
  final String name;
  final String? logo;
  final int? cardCount;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isLightMode = colorScheme.brightness == Brightness.light;

    return GestureDetector(
      onTap: () => onTap(id),
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Material(
              color: isLightMode
                  ? Colors.transparent
                  : cardSurface(colorScheme),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Image.network(
                  '$logo.webp',
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) {
                      return child;
                    }
                    return const ImageShimmer();
                  },
                ),
              ),
            ),
          ),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          // metadata
          if (cardCount != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$cardCount cards',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                Text(' • ', style: TextStyle(color: colorScheme.outline)),
                Text(id, style: TextStyle(color: colorScheme.outline)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
