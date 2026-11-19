import 'package:flutter_test/flutter_test.dart';
import 'package:aideen/core/utils/madhhab_comparison_parser.dart';

void main() {
  group('MadhhabComparisonParser Tests', () {
    test('parses heading with classical school bullet points and verdicts', () {
      const text = '''
Shortening the four-rak'ah obligatory prayers (Qasr) is an established Sunnah according to scholarly consensus once a traveler traverses beyond the outer boundaries of their city.

### Consensus of the Four Schools
- **Hanafi School**: Emphatic Sunnah approaching obligation (Wajib / 'Azimah). (Verdict: Emphatic)
- **Shafi'i & Maliki**: Virtuous divine dispensation (Rukhsah). (Verdict: Dispensation)
- **Threshold Distance**: 4 burud (~48 statutory miles or 77–81 kilometers) from city limits. (Verdict: ~80 km)

And Allah knows best.
''';

      final parts = MadhhabComparisonParser.split(text);

      expect(parts.length, equals(3));
      expect(parts[0].type, equals(ContentPartType.text));
      expect(parts[0].text, contains('Shortening the four-rak'));

      expect(parts[1].type, equals(ContentPartType.comparison));
      final comp = parts[1].comparisonData!;
      expect(comp.title, equals('Consensus of the Four Schools'));
      expect(comp.opinions.length, equals(3));

      expect(comp.opinions[0].schoolName, equals('Hanafi School'));
      expect(comp.opinions[0].ruling, contains('Emphatic Sunnah'));
      expect(comp.opinions[0].verdict, equals('Emphatic'));

      expect(comp.opinions[1].schoolName, equals('Shafi\'i & Maliki'));
      expect(comp.opinions[1].verdict, equals('Dispensation'));

      expect(comp.opinions[2].schoolName, equals('Threshold Distance'));
      expect(comp.opinions[2].verdict, equals('~80 km'));

      expect(parts[2].type, equals(ContentPartType.text));
      expect(parts[2].text, contains('And Allah knows best.'));
    });

    test('parses markdown table with school rulings and verdicts', () {
      const tableText = '''
| School | Ruling | Verdict |
| :--- | :--- | :--- |
| Hanafi | Flowing blood invalidates wudu | Invalidates |
| Shafi'i | Bleeding from non-private parts does not break wudu | Valid |
| Maliki | Bleeding does not break wudu | Valid |
| Hanbali | Copious blood invalidates wudu | Conditional |
''';

      final parts = MadhhabComparisonParser.split(tableText);

      expect(parts.length, equals(1));
      expect(parts[0].type, equals(ContentPartType.comparison));
      final comp = parts[0].comparisonData!;
      expect(comp.opinions.length, equals(4));
      expect(comp.opinions[0].schoolName, equals('Hanafi School'));
      expect(comp.opinions[0].verdict, equals('Invalidates'));
      expect(comp.opinions[1].schoolName, equals('Shafi\'i School'));
      expect(comp.opinions[2].schoolName, equals('Maliki School'));
      expect(comp.opinions[3].schoolName, equals('Hanbali School'));
    });

    test('extracts trailing parentheses fiqh tags as verdicts', () {
      const text = '''
### Comparison of the Four Schools
- **Hanafi**: Witr is considered mandatory (Wajib)
- **Maliki**: Witr is an emphasized Sunnah (Sunnah Mu'akkadah)
- **Shafi'i**: Witr is a Sunnah prayer (Sunnah)
- **Hanbali**: Witr is an emphasized Sunnah (Sunnah)
''';

      final parts = MadhhabComparisonParser.split(text);

      expect(parts.length, equals(1));
      expect(parts[0].type, equals(ContentPartType.comparison));
      final comp = parts[0].comparisonData!;
      expect(comp.opinions.length, equals(4));
      expect(comp.opinions[0].verdict?.toLowerCase(), contains('wajib'));
      expect(comp.opinions[1].verdict?.toLowerCase(), contains('sunnah'));
      expect(comp.opinions[2].verdict?.toLowerCase(), contains('sunnah'));
      expect(comp.opinions[3].verdict?.toLowerCase(), contains('sunnah'));
    });

    test('preserves plain text when no madhhab comparison exists', () {
      const text = 'The intention (niyyah) is a pillar of prayer according to all scholars.';
      final parts = MadhhabComparisonParser.split(text);
      expect(parts.length, equals(1));
      expect(parts[0].type, equals(ContentPartType.text));
      expect(parts[0].text, equals(text));
    });
  });
}
