import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/card_list_item.dart';
import 'package:pokemon/models/series_list_item.dart';
import 'package:pokemon/screens/card_detail.dart';
import 'package:pokemon/widgets/skeletons/image_shimmer.dart';

const double _previewPadding = 4;

void showCardPreview({
  required BuildContext context,
  required List<CardListItem> cards,
  required int initialIndex,
  required SeriesListItem series,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close card preview',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) => CardPreviewOverlay(
      cards: cards,
      initialIndex: initialIndex,
      series: series,
    ),
    transitionBuilder: (context, animation, secondaryAnimation, child) =>
        ScaleTransition(scale: animation, child: child),
  );
}

class CardPreviewOverlay extends StatefulWidget {
  const CardPreviewOverlay({
    super.key,
    required this.cards,
    required this.initialIndex,
    required this.series,
  });

  final List<CardListItem> cards;
  final int initialIndex;
  final SeriesListItem series;

  @override
  State<CardPreviewOverlay> createState() => _CardPreviewOverlayState();
}

class _CardPreviewOverlayState extends State<CardPreviewOverlay> {
  late final PageController _pageController;
  late int _index;
  // transformation controller for zoom and pan
  final Map<int, TransformationController> _transformationControllers = {};
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final controller in _transformationControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // sync zoom state
  void _syncZoom() {
    if (!mounted) return;
    final zoomed =
        _getTransformationController(_index).value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
  }

  TransformationController _getTransformationController(int index) {
    return _transformationControllers.putIfAbsent(
      index,
      TransformationController.new,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final card = widget.cards[_index];

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _previewPadding),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
                Flexible(
                  child: AspectRatio(
                    aspectRatio: 63 / 85,
                    child: PageView.builder(
                      controller: _pageController,
                      physics: _zoomed
                          ? const NeverScrollableScrollPhysics()
                          : const PageScrollPhysics(),
                      itemCount: widget.cards.length,
                      onPageChanged: (index) {
                        // reset pan and zoom on the left page
                        _transformationControllers[_index]?.value =
                            Matrix4.identity();
                        setState(() => _index = index);
                        _syncZoom();
                      },
                      itemBuilder: (context, index) => GestureDetector(
                        onTap: _zoomed
                            ? null
                            : () {
                                final card = widget.cards[index];
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => CardDetailScreen(
                                      cardId: card.id,
                                      series: widget.series,
                                    ),
                                  ),
                                );
                              },
                        child: _CardPreviewPage(
                          previewImageUrl: widget.cards[index].previewImageUrl,
                          transformationController:
                              _getTransformationController(index),
                          onInteraction: _syncZoom,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _previewPadding,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          card.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${card.formattedLocalId}/${widget.cards.length}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// build swipeable card preview page
class _CardPreviewPage extends StatelessWidget {
  const _CardPreviewPage({
    required this.previewImageUrl,
    required this.transformationController,
    required this.onInteraction,
  });

  final String? previewImageUrl;
  final TransformationController transformationController;
  final VoidCallback onInteraction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // No preview image
    if (previewImageUrl == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: _previewPadding),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black38,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.image_not_supported,
                size: 38,
                color: Colors.white38,
              ),
              Text(
                'No preview image',
                style: textTheme.bodyLarge?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    // card preview image
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _previewPadding),
      child: InteractiveViewer(
        maxScale: 3,
        minScale: 1,
        transformationController: transformationController,
        onInteractionUpdate: (_) => onInteraction(),
        onInteractionEnd: (_) => onInteraction(),
        child: Image.network(
          previewImageUrl!,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const ImageShimmer();
          },
        ),
      ),
    );
  }
}
