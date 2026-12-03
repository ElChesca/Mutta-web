import 'package:flutter/widgets.dart';
import 'package:mutta_web/core/layout/content_frame.dart';
import 'package:mutta_web/core/theme/mutta_theme.dart';
import 'package:mutta_web/core/widgets/mutta_mark.dart';
import 'package:mutta_web/data/models/event_content.dart';
import 'package:mutta_web/features/landing/presentation/widgets/asset_cover.dart';

/// Columna de lectura del afiche, centrada sobre la foto.
const _copyWidth = 680.0;

const _emphasis = 'Experiencia General';

class ExperienceSection extends StatelessWidget {
  const new({required this.experience, required this.brand, super.key});

  final ExperienceContent experience;
  final String brand;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewport = context.viewport;
    final compact = viewport.compact;
    final base = tokens.surfaceBase;
    final lead = experienceLeadStyle(compact: compact);
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: experience.image.isEmpty
              ? ColoredBox(color: base)
              : AssetCover(
                  asset: experience.image,
                  alt: experience.imageAlt,
                  alignment: const Alignment(0, 0.42),
                ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  base.withValues(alpha: 0.58),
                  base.withValues(alpha: 0.32),
                  base.withValues(alpha: 0.38),
                  base.withValues(alpha: 0.66),
                ],
                stops: const [0, 0.34, 0.62, 1],
              ),
            ),
          ),
        ),
        ContentFrame(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: viewport.sectionPadding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _copyWidth),
                child: Column(
                  children: [
                    Text(
                      experience.place.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: kickerStyle(
                        compact: compact,
                        color: context.colors.onSurface,
                      ),
                    ),
                    SizedBox(height: tokens.spacing.md),
                    MuttaWordmark(
                      text: brand,
                      fontSize: experienceWordmarkSize(compact: compact),
                    ),
                    SizedBox(height: tokens.spacing.lg),
                    Text(
                      experience.question.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: experienceQuestionStyle(compact: compact),
                    ),
                    SizedBox(height: tokens.spacing.sm),
                    Text.rich(
                      TextSpan(
                        children: _leadSpans(
                          experience.lead,
                          lead,
                          experienceLeadStyle(compact: compact, emphasis: true),
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: tokens.spacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        experience.title.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: experienceTitleStyle(compact: compact),
                      ),
                    ),
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      experience.subtitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: experienceSubtitleStyle(compact: compact),
                    ),
                    SizedBox(height: tokens.spacing.lg),
                    Text(
                      experience.body.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: experienceBodyStyle(compact: compact),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

List<InlineSpan> _leadSpans(String lead, TextStyle base, TextStyle emphasis) {
  final index = lead.indexOf(_emphasis);
  if (index < 0) {
    return [TextSpan(text: lead, style: base)];
  }
  return [
    TextSpan(text: lead.substring(0, index), style: base),
    TextSpan(text: _emphasis, style: emphasis),
    TextSpan(text: lead.substring(index + _emphasis.length), style: base),
  ];
}
