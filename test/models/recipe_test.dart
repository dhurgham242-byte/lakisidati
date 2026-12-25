import 'package:flutter_test/flutter_test.dart';
import 'package:lakisidati/models/recipe.dart';

void main() {
  const arabic = RecipeTranslation(
    name: 'دولمة عراقية',
    description: 'وصفة عراقية تقليدية',
    ingredients: ['ورق عنب', 'أرز'],
    steps: ['تحضير الحشوة', 'لف الورق', 'الطبخ'],
    tips: ['لا تكثري الماء'],
  );

  group('Recipe.translationFor', () {
    const recipe = Recipe(
      id: 'iraqi_dolma',
      translations: {'ar': arabic},
      preparationMinutes: 45,
      cookingMinutes: 90,
      servings: 6,
    );

    test('returns the requested language when available', () {
      expect(recipe.translationFor('ar')?.name, 'دولمة عراقية');
    });

    test('falls back to Arabic when a translation is not available', () {
      expect(recipe.translationFor('fr')?.name, 'دولمة عراقية');
    });

    test('returns null when neither requested nor Arabic translation exists', () {
      const untranslated = Recipe(
        id: 'empty',
        translations: {},
        preparationMinutes: 0,
        cookingMinutes: 0,
        servings: 1,
      );
      expect(untranslated.translationFor('en'), isNull);
    });
  });
}
