/// Multilingual recipe content model.
///
/// Store a real translation for each supported locale code (ar, en, fr, tr,
/// de, es, ku, fa). This model does not perform automatic translation.
class Recipe {
  const Recipe({
    required this.id,
    required this.translations,
    required this.preparationMinutes,
    required this.cookingMinutes,
    required this.servings,
    this.categoryId = 'iraqi',
    this.countryId,
    this.mealType,
    this.imageUrl,
  });

  final String id;
  final String categoryId;
  /// Optional verified national cuisine tag for Eastern recipes.
  final String? countryId;
  /// Arabic editorial classification; show only with Arabic recipe content.
  final String? mealType;
  final Map<String, RecipeTranslation> translations;
  final int preparationMinutes;
  final int cookingMinutes;
  final int servings;
  final String? imageUrl;

  /// Returns the requested translation, or Arabic as an explicit fallback.
  RecipeTranslation? translationFor(String languageCode) {
    return translations[languageCode] ??
        translations[languageCode.split('_').first] ??
        translations['ar'];
  }

  /// True only when the recipe has a translation written for this language.
  bool hasTranslation(String languageCode) {
    final translation = translations[languageCode] ??
        translations[languageCode.split('_').first];
    return translation?.isComplete ?? false;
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

  /// A translation is available only when every user-facing recipe field
  /// contains real, non-empty content. This prevents partial translations
  /// from being presented as complete.
  bool get isComplete =>
      name.trim().isNotEmpty &&
      description.trim().isNotEmpty &&
      ingredients.isNotEmpty &&
      ingredients.every((item) => item.trim().isNotEmpty) &&
      steps.isNotEmpty &&
      steps.every((item) => item.trim().isNotEmpty) &&
      tips.isNotEmpty &&
      tips.every((item) => item.trim().isNotEmpty);
}
