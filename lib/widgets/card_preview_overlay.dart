import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/card_list_item.dart';
import 'package:pokemon/widgets/skeletons/image_shimmer.dart';

const double _previewPadding = 4;

void showCardPreview({
  required BuildContext context,
  required List<CardListItem> cards,
  required int initialIndex,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close card preview',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) =>
        CardPreviewOverlay(cards: cards, initialIndex: initialIndex),
    transitionBuilder: (context, animation, secondaryAnimation, child) =>
        ScaleTransition(scale: animation, child: child),
  );
}

class CardPreviewOverlay extends StatefulWidget {
  const CardPreviewOverlay({
    super.key,
    required this.cards,
    required this.initialIndex,
  });

  final List<CardListItem> cards;
  final int initialIndex;

  @override
  State<CardPreviewOverlay> createState() => _CardPreviewOverlayState();
}

class _CardPreviewOverlayState extends State<CardPreviewOverlay> {
  late final PageController _pageController;
  late int _index;
  // transformation controller for zoom and pan
  late TransformationController _transformationController;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _transformationController = TransformationController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  // sync zoom state
  void _syncZoom() {
    final zoomed = _transformationController.value.getMaxScaleOnAxis() > 1;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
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
                        setState(() {
                          _index = index;
                          // reset pan and zoom to default
                          _transformationController.value = Matrix4.identity();
                          _zoomed = false;
                        });
                      },
                      itemBuilder: (context, index) => _CardPreviewPage(
                        previewImageUrl: widget.cards[index].previewImageUrl,
                        transformationController: _transformationController,
                        onInteraction: _syncZoom,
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
