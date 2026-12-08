import 'package:cardoc/features/cars/name_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nameTokens', () {
    test(
      'unifies alef forms, taa marbuta, alef maqsura and drops tashkeel',
      () {
        expect(nameTokens('أَحْمَد'), ['احمد']);
        expect(nameTokens('إيمان'), ['ايمان']);
        expect(nameTokens('فاطمة'), ['فاطمه']);
        expect(nameTokens('مصطفى'), ['مصطفي']);
      },
    );

    test('drops «ال» and joins «عبد ال…»', () {
      expect(nameTokens('عبير الشاوي'), ['عبير', 'شاوي']);
      expect(nameTokens('عبد الله'), nameTokens('عبدالله'));
      expect(nameTokens('عبد الرحمن'), nameTokens('عبدالرحمن'));
    });

    test('collapses spaces and lowercases Latin', () {
      expect(nameTokens('  Sara   Ali '), ['sara', 'ali']);
    });
  });

  group('compareNames', () {
    test('match: same first and family name, middle names ignored', () {
      expect(
        compareNames('عبير الشاوي', 'عبير محمد سعد الشاوي'),
        NameMatch.match,
      );
      expect(compareNames('أحمد عبد الله', 'احمد عبدالله'), NameMatch.match);
      expect(compareNames('فاطمة العتيبي', 'فاطمه عتيبي'), NameMatch.match);
    });

    test('partial: only some names in common', () {
      expect(
        compareNames('سارة القحطاني', 'سارة محمد الغامدي'),
        NameMatch.partial,
      );
      expect(compareNames('خالد', 'خالد سعد الدوسري'), NameMatch.partial);
    });

    test('noMatch: nothing in common or empty', () {
      expect(
        compareNames('نورة السبيعي', 'محمد سعد الدوسري'),
        NameMatch.noMatch,
      );
      expect(compareNames('نورة', ''), NameMatch.noMatch);
      expect(compareNames('Sara Ali', 'سارة علي'), NameMatch.noMatch);
    });
  });
}
