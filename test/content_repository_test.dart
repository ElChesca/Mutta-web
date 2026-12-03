import 'package:flutter_test/flutter_test.dart';
import 'package:mutta_web/data/repositories/event_repository.dart';

import 'support/harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el JSON conserva los textos de MUTTÖ', () async {
    expect(EventRepository.assetPath, 'assets/content/event.v2.json');
    final content = await loadEventContent();
    expect(content.event.name, 'MUTTÖ');
    expect(content.chrome.brand, 'MUTTÖ');
    expect(content.hero.dateLine, 'Sábado 19 de diciembre');
    expect(content.tagline.lead, 'Todo muta.');
    expect(content.tagline.mark, 'Hasta nuestro nombre.');
    expect(content.footer.quote, 'Nos vemos al atardecer.');
    expect(content.facts.title, contains('progressive house'));
    expect(
      content.navigation.map((item) => item.section),
      isNot(contains('passes')),
    );
    expect(
      content.navigation.map((item) => item.section),
      isNot(contains('entradas')),
    );
    expect(
      content.faq.items.map((item) => item.answer).join(' '),
      isNot(contains('pulsera')),
    );
    expect(content.event.startsAt.toUtc(), DateTime.utc(2026, 12, 19, 20));
    expect(content.event.ticketsUrl, 'https://tuentrada.com/muttaexp-sl');
    expect(content.location.mapImage, 'assets/images/plano-predio.webp');
    expect(content.location.mapAlt, contains('Experiencia Mellino'));
    expect(content.location.mapZoomCta, 'Ampliar plano');
    expect(content.experience.title, 'Experiencia General');
    expect(content.experience.image, 'assets/images/experiencia-general.webp');
    expect(content.experience.imageAlt, contains('Potrero'));
    expect(
      content.lineup.headliner.image,
      'assets/images/mellino-atardecer.webp',
    );
    expect(content.experience.subtitle, 'El corazón de MUTTÖ.');
    expect(content.experience.question, contains('entrada'));
    expect(content.experience.body, contains('shows en vivo'));
    expect(content.footer.legal, contains('MUTTÖ'));
    expect(content.footer.sponsors, containsAll(['Corona', 'Aperol']));
    expect(content.footer.producers, contains('Puerto Chapas'));
  });
}
