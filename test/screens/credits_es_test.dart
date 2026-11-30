import 'package:flutter_test/flutter_test.dart';
import 'package:orbweaver/screens/credits_screen.dart';

/// The Spanish credits translate the prose only. Everything that identifies
/// a work, a person or a licence must match the English exactly. The WHO entry
/// keeps WHO's required wording verbatim in English (licence 202610340 clause 3,
/// and the AI-translation notice of licence 202611859, WHO-LICENCE.md), followed
/// by a Spanish rendering for readers of the Spanish.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Spanish credits: prose translated, citations and licences unchanged',
    () async {
      final en = await loadCredits();
      final es = await loadCredits(language: 'es');

      expect(es.intro, startsWith('Orbweaver incluye material'));
      expect(es.intro, isNot(en.intro));
      expect(es.privacyUrl, en.privacyUrl);

      expect(es.sources.length, en.sources.length);
      for (var i = 0; i < en.sources.length; i++) {
        expect(es.sources[i].title, en.sources[i].title);
        expect(es.sources[i].by, en.sources[i].by);
      }
      final whoEn = en.sources.firstWhere(
        (s) => s.by == 'World Health Organization',
      );
      final whoEs = es.sources.firstWhere(
        (s) => s.by == 'World Health Organization',
      );
      expect(whoEs.note, startsWith(whoEn.note));
      expect(whoEs.note, contains('202610340'));
      expect(whoEn.note, contains('202611859'));
      expect(
        whoEn.note,
        contains(
          'This translation was prepared with the assistance of artificial '
          'intelligence.',
        ),
      );
      expect(whoEs.note, contains('(En español:'));

      expect(es.images.length, en.images.length);
      for (var i = 0; i < en.images.length; i++) {
        final a = en.images[i];
        final b = es.images[i];
        // Only what the image shows ("use") is translated.
        expect(
          [b.file, b.source, b.sourceUrl, b.author, b.licence, b.licenceUrl],
          [a.file, a.source, a.sourceUrl, a.author, a.licence, a.licenceUrl],
          reason: a.file,
        );
      }
    },
  );

  test('English credits load from the English file', () async {
    final en = await loadCredits();
    expect(en.intro, startsWith('Orbweaver bundles material'));
  });
}
