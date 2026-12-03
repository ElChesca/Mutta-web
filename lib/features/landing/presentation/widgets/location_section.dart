import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mutta_web/core/icons/mutta_icons.dart';
import 'package:mutta_web/core/layout/content_frame.dart';
import 'package:mutta_web/core/theme/mutta_theme.dart';
import 'package:mutta_web/core/widgets/mutta_button.dart';
import 'package:mutta_web/core/widgets/section_heading.dart';
import 'package:mutta_web/core/widgets/text_runs_view.dart';
import 'package:mutta_web/data/models/event_content.dart';

/// Relación del plano exportado (1080×1350).
const double _mapAspect = 1080 / 1350;

/// Alcance del visor para leer las etiquetas chicas en el teléfono.
const _mapMaxScale = 6.0;

class LocationSection extends StatelessWidget {
  const new({required this.location, required this.onOpenMap, super.key});

  final LocationContent location;
  final VoidCallback onOpenMap;

  void _openViewer(BuildContext context) {
    final image = location.mapImage;
    final alt = location.mapAlt;
    showDialog<void>(
      context: context,
      builder: (context) => _MapDialog(asset: image, alt: alt),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewport = context.viewport;
    return ContentFrame(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: viewport.sectionPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(eyebrow: location.eyebrow, title: location.title),
            SizedBox(height: tokens.spacing.md),
            TextRunsView(location.body, role: context.texts.bodyLarge),
            SizedBox(height: tokens.spacing.lg),
            _VenueMap(location: location, onOpen: () => _openViewer(context)),
            SizedBox(height: tokens.spacing.md),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.sm,
              children: [
                MuttaButton(
                  label: location.mapZoomCta,
                  icon: muttaIcon('fullscreen'),
                  variant: MuttaButtonVariant.tonal,
                  onPressed: () => _openViewer(context),
                ),
                MuttaButton(
                  label: location.mapCta,
                  icon: muttaIcon('near_me'),
                  hint: 'Se abre en una pestaña nueva',
                  variant: MuttaButtonVariant.tonal,
                  onPressed: onOpenMap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VenueMap extends StatelessWidget {
  const new({required this.location, required this.onOpen});

  final LocationContent location;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: tokens.borderCard),
        borderRadius: radius,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpen,
          child: _DeferredAsset(
            asset: location.mapImage,
            alt: location.mapAlt,
            aspectRatio: _mapAspect,
          ),
        ),
      ),
    );
  }
}

class _MapDialog extends StatelessWidget {
  const new({required this.asset, required this.alt});

  final String asset;
  final String alt;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Dialog.fullscreen(
      backgroundColor: tokens.surfaceBase,
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Cerrar',
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(muttaIcon('close'), color: context.colors.onSurface),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return InteractiveViewer(
                    minScale: 1,
                    maxScale: _mapMaxScale,
                    trackpadScrollCausesScale: true,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      child: Semantics(
                        label: alt,
                        image: true,
                        child: Image.asset(
                          asset,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carga el plano recién cuando entra en el scroll, no con el primer frame.
class _DeferredAsset extends StatefulWidget {
  const new({
    required this.asset,
    required this.alt,
    required this.aspectRatio,
  });

  final String asset;
  final String alt;
  final double aspectRatio;

  @override
  State<_DeferredAsset> createState() => _DeferredAssetState();
}

class _DeferredAssetState extends State<_DeferredAsset> {
  ScrollPosition? _position;
  bool _ready = false;
  bool _queued = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (!identical(next, _position)) {
      _position?.removeListener(_evaluate);
      _position = next;
      _position?.addListener(_evaluate);
    }
    _schedule();
  }

  @override
  void dispose() {
    _position?.removeListener(_evaluate);
    super.dispose();
  }

  void _schedule() {
    if (_ready || _queued) {
      return;
    }
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      _evaluate();
    });
  }

  void _evaluate() {
    if (_ready || !mounted) {
      return;
    }
    final object = context.findRenderObject();
    if (object is! RenderBox || !object.attached || !object.hasSize) {
      _schedule();
      return;
    }
    final position = _position;
    final viewport = RenderAbstractViewport.maybeOf(object);
    if (position == null ||
        viewport == null ||
        !position.hasContentDimensions) {
      _position?.removeListener(_evaluate);
      setState(() => _ready = true);
      return;
    }
    final top = viewport.getOffsetToReveal(object, 0).offset;
    final bottom = top + object.size.height;
    final lead = position.viewportDimension * 0.5;
    final viewTop = position.pixels;
    final viewBottom = viewTop + position.viewportDimension;
    final above = bottom < viewTop - lead;
    final below = top > viewBottom + lead;
    if (above || below) {
      return;
    }
    _position?.removeListener(_evaluate);
    setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(color: context.tokens.surfaceElevated);
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: _ready
          ? Semantics(
              label: widget.alt,
              image: true,
              child: Image.asset(
                widget.asset,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) => placeholder,
              ),
            )
          : placeholder,
    );
  }
}
