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

    test('reports whether a real translation exists without using fallback', () {
      expect(recipe.hasTranslation('ar'), isTrue);
      expect(recipe.hasTranslation('fr'), isFalse);
    });

    test('uses the Iraqi category by default and supports explicit categories', () {
      expect(recipe.categoryId, 'iraqi');
      const dessert = Recipe(
        id: 'dessert',
        categoryId: 'desserts',
        translations: {'ar': arabic},
        preparationMinutes: 5,
        cookingMinutes: 20,
        servings: 4,
      );
      expect(dessert.categoryId, 'desserts');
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
