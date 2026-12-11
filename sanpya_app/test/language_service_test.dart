import 'package:flutter_test/flutter_test.dart';
import 'package:sanpya_app/core/language_service.dart';

void main() {
  final service = LanguageService();

  // The singleton keeps its language between tests; always reset it.
  setUp(() => service.currentLanguage.value = 'en');
  tearDown(() => service.currentLanguage.value = 'my');

  group('LanguageService', () {
    test('defaults to Myanmar', () {
      expect(LanguageService().currentLanguage.value, 'my');
    });

    test('translates into both languages', () {
      service.currentLanguage.value = 'en';
      final english = tr('app_name');

      service.currentLanguage.value = 'my';
      final myanmar = tr('app_name');

      expect(english, isNotEmpty);
      expect(myanmar, isNotEmpty);
      expect(myanmar, isNot(english));
    });

    test('switching language is observable', () {
      var notified = 0;
      void listener() => notified++;
      service.currentLanguage.addListener(listener);
      addTearDown(() => service.currentLanguage.removeListener(listener));

      service.currentLanguage.value = 'my';
      expect(notified, 1);
    });

    test('interpolates named arguments', () {
      expect(tr('courses_found', args: {'count': '12'}), '12 courses');
      expect(tr('lessons_count', args: {'count': '5'}), '5 lessons');
      expect(tr('sections_count', args: {'count': '3'}), '3 sections');
    });

    test('interpolates Myanmar placeholders too', () {
      service.currentLanguage.value = 'my';
      final value = tr('courses_found', args: {'count': '12'});
      expect(value, contains('12'));
      expect(value, isNot(contains('{count}')));
    });

    test('an unknown key falls back to the key itself', () {
      expect(tr('__definitely_not_a_key__'), '__definitely_not_a_key__');
    });

    test('profile keys resolve (regression: duplicate map keys)', () {
      // These three were each declared twice in both maps; a duplicate key
      // silently shadows the earlier one.
      expect(tr('full_name'), 'Full Name');
      expect(tr('enter_name'), 'Enter your full name');
      expect(tr('name_required'), 'Name is required');

      service.currentLanguage.value = 'my';
      expect(tr('full_name'), 'နာမည်အပြည့်အစုံ');
    });

    test('every English key also exists in Myanmar', () {
      final english = LanguageService.localizedValues['en']!;
      final myanmar = LanguageService.localizedValues['my']!;

      final missing = english.keys.where((k) => !myanmar.containsKey(k)).toList();
      expect(missing, isEmpty,
          reason: 'these keys would render as raw identifiers in Myanmar');
    });

    test('no key maps to an empty string', () {
      for (final entry in LanguageService.localizedValues.entries) {
        final empty = entry.value.entries
            .where((e) => e.value.trim().isEmpty)
            .map((e) => e.key)
            .toList();
        expect(empty, isEmpty, reason: 'empty translations in ${entry.key}');
      }
    });
  });
}
