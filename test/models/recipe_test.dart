import 'package:flutter_test/flutter_test.dart';
import 'package:lakisidati/models/recipe.dart';
import 'package:lakisidati/data/recipe_catalog.dart';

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

  group('Starter recipe catalogue', () {
    test('provides at least one Arabic recipe for every app category', () {
      const categories = ['iraqi', 'eastern', 'western', 'desserts', 'appetizers', 'pastries'];
      for (final category in categories) {
        expect(
          starterRecipes.any((recipe) => recipe.categoryId == category && recipe.hasTranslation('ar')),
          isTrue,
          reason: 'Expected at least one Arabic recipe in $category',
        );
      }
    });

    test('every starter recipe has complete Arabic cooking details', () {
      for (final recipe in starterRecipes) {
        final content = recipe.translations['ar'];
        expect(content, isNotNull, reason: recipe.id);
        expect(content!.name.trim(), isNotEmpty, reason: recipe.id);
        expect(content.description.trim(), isNotEmpty, reason: recipe.id);
        expect(content.ingredients, isNotEmpty, reason: recipe.id);
        expect(content.steps, isNotEmpty, reason: recipe.id);
        expect(content.tips, isNotEmpty, reason: recipe.id);
        expect(recipe.servings, greaterThan(0), reason: recipe.id);
      }
    });

    test('recipe IDs are unique and non-empty', () {
      final ids = starterRecipes.map((recipe) => recipe.id).toList();
      expect(ids, everyElement(isNotEmpty));
      expect(ids.toSet().length, ids.length, reason: 'Recipe IDs must be unique');
    });

    test('every Iraqi recipe has an editorial meal-type classification', () {
      final iraqiRecipes = starterRecipes.where((recipe) => recipe.categoryId == 'iraqi');
      expect(iraqiRecipes, isNotEmpty);
      for (final recipe in iraqiRecipes) {
        expect(recipe.mealType, isNotNull, reason: recipe.id);
        expect(recipe.mealType!.trim(), isNotEmpty, reason: recipe.id);
      }
    });


    test('Iraqi recipe titles use dish names without forced regional labels', () {
      final iraqiRecipes = starterRecipes.where((recipe) => recipe.categoryId == 'iraqi');
      for (final recipe in iraqiRecipes) {
        final name = recipe.translations['ar']!.name;
        expect(name, isNot(contains(' عراقية')), reason: recipe.id);
        expect(name, isNot(contains(' عراقي')), reason: recipe.id);
      }
    });

    test('qaliya keeps its dish name and documents its known heritage in the description', () {
      final qaliya = starterRecipes.firstWhere((recipe) => recipe.id == 'iraqi_qaliya');
      expect(qaliya.translations['ar']!.name, 'القلية');
      expect(qaliya.translations['ar']!.description, contains('الموصل'));
      expect(qaliya.mealType, 'أكلات شعبية');
    });

    test('Iraqi catalogue contains the expanded recipe batch', () {
      final iraqiRecipes = starterRecipes.where((recipe) => recipe.categoryId == 'iraqi');
      expect(iraqiRecipes.length, greaterThanOrEqualTo(55));
      for (final recipe in iraqiRecipes) {
        expect(recipe.hasTranslation('ar'), isTrue, reason: recipe.id);
      }
    });

    test('every recipe uses a supported category and valid durations', () {
      const categories = {
        'iraqi',
        'eastern',
        'western',
        'desserts',
        'appetizers',
        'pastries',
      };
      for (final recipe in starterRecipes) {
        expect(categories, contains(recipe.categoryId), reason: recipe.id);
        expect(recipe.preparationMinutes, greaterThanOrEqualTo(0), reason: recipe.id);
        expect(recipe.cookingMinutes, greaterThanOrEqualTo(0), reason: recipe.id);
        expect(recipe.servings, greaterThan(0), reason: recipe.id);
      }
    });

    test('catalogue has the expected complete coverage across all six sections', () {
      expect(starterRecipes.length, greaterThanOrEqualTo(105));
      const categories = ['iraqi', 'eastern', 'western', 'desserts', 'appetizers', 'pastries'];
      for (final category in categories) {
        expect(starterRecipes.where((recipe) => recipe.categoryId == category).length, greaterThanOrEqualTo(category == 'iraqi' ? 55 : 5),
            reason: 'The $category section must contain recipes');
      }
    });

    test('all Arabic recipe details contain meaningful non-empty entries', () {
      for (final recipe in starterRecipes) {
        final content = recipe.translations['ar']!;
        for (final ingredient in content.ingredients) {
          expect(ingredient.trim(), isNotEmpty, reason: '${recipe.id}: empty ingredient');
        }
        for (final step in content.steps) {
          expect(step.trim(), isNotEmpty, reason: '${recipe.id}: empty preparation step');
        }
        for (final tip in content.tips) {
          expect(tip.trim(), isNotEmpty, reason: '${recipe.id}: empty cooking tip');
        }
        expect(recipe.preparationMinutes + recipe.cookingMinutes, greaterThan(0),
            reason: recipe.id);
      }
    });

    test('recipe translations have non-empty language keys and valid content', () {
      for (final recipe in starterRecipes) {
        for (final entry in recipe.translations.entries) {
          expect(entry.key.trim(), isNotEmpty, reason: recipe.id);
          expect(entry.value.name.trim(), isNotEmpty, reason: recipe.id);
          expect(entry.value.description.trim(), isNotEmpty, reason: recipe.id);
          expect(entry.value.ingredients, isNotEmpty, reason: recipe.id);
          expect(entry.value.steps, isNotEmpty, reason: recipe.id);
          expect(entry.value.tips, isNotEmpty, reason: recipe.id);
        }
      }
    });
  });
}
