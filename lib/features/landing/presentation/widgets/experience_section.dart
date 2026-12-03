import 'package:flutter/widgets.dart';
import 'package:mutta_web/core/layout/content_frame.dart';
import 'package:mutta_web/core/theme/mutta_theme.dart';
import 'package:mutta_web/core/widgets/brand_text.dart';
import 'package:mutta_web/core/widgets/mutta_button.dart';
import 'package:mutta_web/data/models/event_content.dart';

/// Misma medida de lectura que el título de datos del evento.
const _readingWidth = 720.0;

class ExperienceSection extends StatelessWidget {
  const new({
    required this.experience,
    required this.cta,
    required this.onTickets,
    super.key,
  });

  final ExperienceContent experience;
  final String cta;
  final VoidCallback onTickets;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewport = context.viewport;
    final colors = context.colors;
    final questionRole = viewport.compact
        ? BrandRole.headlineMd
        : BrandRole.headlineLg;
    final titleRole = viewport.compact
        ? BrandRole.headlineSm
        : BrandRole.headlineMd;
    return ContentFrame(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: viewport.sectionPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _readingWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BrandText(
                  experience.place,
                  role: BrandRole.labelMd,
                  color: colors.onSurfaceVariant,
                ),
                SizedBox(height: tokens.spacing.lg),
                BrandText(
                  experience.question,
                  role: questionRole,
                  heading: true,
                ),
                SizedBox(height: tokens.spacing.sm),
                BrandText(
                  experience.lead,
                  role: BrandRole.bodyLg,
                  color: colors.onSurfaceVariant,
                ),
                SizedBox(height: viewport.headingGap),
                BrandText(
                  experience.title,
                  role: titleRole,
                  color: colors.primary,
                ),
                SizedBox(height: tokens.spacing.xs),
                BrandText(experience.subtitle, role: BrandRole.headlineSm),
                SizedBox(height: tokens.spacing.md),
                BrandText(experience.body, role: BrandRole.bodyLg),
                SizedBox(height: tokens.spacing.lg),
                MuttaButton(
                  label: cta,
                  expand: viewport.compact,
                  onPressed: onTickets,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
