import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mutta_web/core/layout/content_frame.dart';
import 'package:mutta_web/core/theme/mutta_theme.dart';
import 'package:mutta_web/core/widgets/brand_text.dart';
import 'package:mutta_web/core/widgets/section_heading.dart';
import 'package:mutta_web/data/models/event_content.dart';

/// Recorte nativo del afiche (438×270). No se estira por encima de eso.
const double _mellinoAspect = 438 / 270;
const _mellinoMaxWidth = 438.0;
const _stackAt = 760.0;

class LineupSection extends StatelessWidget {
  const new({required this.lineup, super.key});

  final LineupContent lineup;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewport = context.viewport;
    final headliner = lineup.headliner;
    return ContentFrame(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: viewport.sectionPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              eyebrow: lineup.eyebrow,
              title: lineup.title,
              subtitle: lineup.intro.isEmpty ? null : lineup.intro,
            ),
            SizedBox(height: viewport.headingGap),
            _HeadlinerFeature(headliner: headliner),
            if (lineup.support.isNotEmpty) ...[
              SizedBox(height: tokens.spacing.xxl),
              _SupportOrder(artists: lineup.support),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeadlinerFeature extends StatelessWidget {
  const new({required this.headliner});

  final Headliner headliner;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < _stackAt;
        final room = constraints.maxWidth;
        final photoWidth = math.min(
          _mellinoMaxWidth,
          stacked ? room : room * 0.42,
        );
        final photo = headliner.image.isEmpty
            ? null
            : _HeadlinerPhoto(
                asset: headliner.image,
                alt: headliner.imageAlt,
                width: photoWidth,
              );
        final copy = _HeadlinerCopy(headliner: headliner);
        if (photo == null) {
          return copy;
        }
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              photo,
              SizedBox(height: tokens.spacing.lg),
              copy,
            ],
          );
        }
        return Row(
          children: [
            photo,
            SizedBox(width: tokens.spacing.xl),
            Expanded(child: copy),
          ],
        );
      },
    );
  }
}

class _HeadlinerPhoto extends StatelessWidget {
  const new({required this.asset, required this.alt, required this.width});

  final String asset;
  final String alt;
  final double width;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radii.card);
    return Semantics(
      label: alt,
      image: true,
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          width: width,
          child: AspectRatio(
            aspectRatio: _mellinoAspect,
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
              gaplessPlayback: true,
              errorBuilder: (context, error, stackTrace) {
                return ColoredBox(color: context.tokens.surfaceElevated);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HeadlinerCopy extends StatelessWidget {
  const new({required this.headliner});

  final Headliner headliner;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = context.colors;
    final badge = headliner.badge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: tokens.spacing.xl,
          height: 2,
          child: ColoredBox(color: colors.primary),
        ),
        if (badge.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.md),
          BrandText(badge, role: BrandRole.kicker, color: colors.primary),
        ],
        SizedBox(height: tokens.spacing.sm),
        _ArtistName(name: headliner.name),
        if (headliner.tags.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.md),
          BrandText(
            headliner.tags,
            role: BrandRole.bodyMd,
            color: colors.onSurfaceVariant,
          ),
        ],
        if (headliner.time.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.sm),
          BrandText(
            headliner.time,
            role: BrandRole.kicker,
            color: colors.onSurface,
          ),
        ],
      ],
    );
  }
}

class _ArtistName extends StatelessWidget {
  const new({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final style = artistNameStyle(compact: context.viewport.compact);
    final markSize = (style.fontSize ?? 40) * 0.32;
    final words = name.trim().split(RegExp(r'\s+'));
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < words.length; i++)
            Text.rich(
              TextSpan(
                text: words[i].toUpperCase(),
                style: style,
                children: [
                  if (i == words.length - 1)
                    WidgetSpan(
                      alignment: PlaceholderAlignment.top,
                      child: Text(
                        '™',
                        style: style.copyWith(
                          fontSize: markSize,
                          height: 1,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SupportOrder extends StatelessWidget {
  const new({required this.artists});

  final List<SupportArtist> artists;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < _stackAt;
        final tiles = [
          for (final artist in artists) _SupportAct(artist: artist),
        ];
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) SizedBox(height: tokens.spacing.xl),
                tiles[i],
              ],
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) SizedBox(width: tokens.spacing.xl),
              Expanded(child: tiles[i]),
            ],
          ],
        );
      },
    );
  }
}

class _SupportAct extends StatelessWidget {
  const new({required this.artist});

  final SupportArtist artist;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = context.colors;
    final nameRole = context.viewport.compact
        ? BrandRole.headlineSm
        : BrandRole.headlineMd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandText(artist.time, role: BrandRole.kicker, color: colors.primary),
        SizedBox(height: tokens.spacing.sm),
        BrandText(artist.name, role: nameRole),
        if (artist.style.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.xs),
          BrandText(
            artist.style,
            role: BrandRole.bodyMd,
            color: colors.onSurfaceVariant,
          ),
        ],
      ],
    );
  }
}
