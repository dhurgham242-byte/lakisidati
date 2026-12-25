/// Multilingual recipe content model.
///
/// Store a translation for each supported locale code (ar, en, fr, tr,
/// de, es, ku, fa). Add real translated content before publishing a recipe
/// in a language; this model does not perform automatic translation.
class Recipe {
  const Recipe({
    required this.id,
    required this.translations,
    required this.preparationMinutes,
    required this.cookingMinutes,
    required this.servings,
    this.imageUrl,
  });

  final String id;
  final Map<String, RecipeTranslation> translations;
  final int preparationMinutes;
  final int cookingMinutes;
  final int servings;
  final String? imageUrl;

  RecipeTranslation? translationFor(String languageCode) {
    return translations[languageCode] ??
        translations[languageCode.split('_').first] ??
        translations['ar'];
  }
}

class RecipeTranslation {
  const RecipeTranslation({
    required this.name,
    required this.description,
    required this.ingredients,
    required this.steps,
    required this.tips,
  });

  final String name;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> tips;
}
