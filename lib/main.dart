import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/recipe_catalog.dart';
import 'l10n/app_localizations.dart';
import 'models/recipe.dart';

const Color _forest = Color(0xFF29483D);
const Color _rose = Color(0xFFB97883);
const Color _cream = Color(0xFFFFF9F5);
const Color _gold = Color(0xFFC5A36A);

const List<Locale> _supportedLocales = [
  Locale('ar'), Locale('en'), Locale('fr'), Locale('tr'),
  Locale('de'), Locale('es'), Locale('ku'), Locale('fa'),
];

final List<Locale> _contentReadyLocales = _supportedLocales
    .where((locale) => fullyTranslatedLanguageCodes.contains(locale.languageCode))
    .toList(growable: false);

const Map<String, String> _languageNames = {
  'ar': 'العربية', 'en': 'English', 'fr': 'Français',
  'tr': 'Türkçe', 'de': 'Deutsch', 'es': 'Español',
  'ku': 'کوردی (سۆرانی)', 'fa': 'فارسی',
};

const Map<String, Map<String, String>> _ui = {
  'ar': {
    'recipes': 'الوصفات', 'mealType': 'نوع الطبق', 'ingredients': 'المقادير', 'steps': 'طريقة التحضير',
    'tips': 'نصائح وأسرار', 'prep': 'التحضير', 'cook': 'الطبخ',
    'minutes': 'دقيقة', 'servings': 'أشخاص', 'save': 'إضافة للمفضلة',
    'remove': 'إزالة من المفضلة', 'emptySearch': 'لم نعثر على وصفات مطابقة.',
    'notTranslated': 'لا تتوفر وصفات مترجمة إلى هذه اللغة حالياً.',
    'noFavorites': 'لم تحفظي وصفات بعد. اختاري قلب الوصفة لإضافتها هنا.',
    'all': 'كل الوصفات', 'searchResults': 'نتائج البحث',
  },
  'en': {
    'recipes': 'Recipes', 'mealType': 'Dish type', 'ingredients': 'Ingredients', 'steps': 'Preparation',
    'tips': 'Tips & secrets', 'prep': 'Prep', 'cook': 'Cook',
    'minutes': 'min', 'servings': 'servings', 'save': 'Add to favorites',
    'remove': 'Remove from favorites', 'emptySearch': 'No matching recipes found.',
    'notTranslated': 'Recipes are not translated into this language yet.',
    'noFavorites': 'No saved recipes yet. Tap a heart to save one here.',
    'all': 'All recipes', 'searchResults': 'Search results',
  },
  'fr': {
    'recipes': 'Recettes', 'mealType': 'Type de plat', 'ingredients': 'Ingrédients', 'steps': 'Préparation',
    'tips': 'Conseils', 'prep': 'Préparation', 'cook': 'Cuisson',
    'minutes': 'min', 'servings': 'personnes', 'save': 'Ajouter aux favoris',
    'remove': 'Retirer des favoris', 'emptySearch': 'Aucune recette trouvée.',
    'notTranslated': 'Les recettes ne sont pas encore traduites dans cette langue.',
    'noFavorites': 'Aucune recette enregistrée. Touchez le cœur pour en ajouter.',
    'all': 'Toutes les recettes', 'searchResults': 'Résultats',
  },
  'tr': {
    'recipes': 'Tarifler', 'mealType': 'Yemek türü', 'ingredients': 'Malzemeler', 'steps': 'Hazırlanışı',
    'tips': 'İpuçları', 'prep': 'Hazırlık', 'cook': 'Pişirme',
    'minutes': 'dk', 'servings': 'kişilik', 'save': 'Favorilere ekle',
    'remove': 'Favorilerden çıkar', 'emptySearch': 'Eşleşen tarif bulunamadı.',
    'notTranslated': 'Bu dilde henüz çevrilmiş tarif yok.',
    'noFavorites': 'Henüz favori tarif yok. Kalbe dokunarak kaydedin.',
    'all': 'Tüm tarifler', 'searchResults': 'Arama sonuçları',
  },
  'de': {
    'recipes': 'Rezepte', 'mealType': 'Gerichttyp', 'ingredients': 'Zutaten', 'steps': 'Zubereitung',
    'tips': 'Tipps', 'prep': 'Vorbereitung', 'cook': 'Kochzeit',
    'minutes': 'Min.', 'servings': 'Portionen', 'save': 'Zu Favoriten',
    'remove': 'Aus Favoriten entfernen', 'emptySearch': 'Keine passenden Rezepte.',
    'notTranslated': 'Für diese Sprache gibt es noch keine übersetzten Rezepte.',
    'noFavorites': 'Noch keine Favoriten. Tippe auf das Herz zum Speichern.',
    'all': 'Alle Rezepte', 'searchResults': 'Suchergebnisse',
  },
  'es': {
    'recipes': 'Recetas', 'mealType': 'Tipo de plato', 'ingredients': 'Ingredientes', 'steps': 'Preparación',
    'tips': 'Consejos', 'prep': 'Preparación', 'cook': 'Cocción',
    'minutes': 'min', 'servings': 'porciones', 'save': 'Añadir a favoritos',
    'remove': 'Quitar de favoritos', 'emptySearch': 'No se encontraron recetas.',
    'notTranslated': 'Aún no hay recetas traducidas a este idioma.',
    'noFavorites': 'Aún no hay favoritos. Pulsa el corazón para guardar.',
    'all': 'Todas las recetas', 'searchResults': 'Resultados',
  },
  'ku': {
    'recipes': 'چێشتەکان', 'mealType': 'جۆری خواردن', 'ingredients': 'پێکهاتەکان', 'steps': 'ئامادەکردن',
    'tips': 'ئامۆژگاری', 'prep': 'ئامادەکردن', 'cook': 'لێنان',
    'minutes': 'خولەک', 'servings': 'کەس', 'save': 'زیادکردن بۆ دڵخوازەکان',
    'remove': 'لابردن لە دڵخوازەکان', 'emptySearch': 'هیچ چێشتێک نەدۆزرایەوە.',
    'notTranslated': 'هێشتا چێشتی وەرگێڕدراو بەردەست نییە.',
    'noFavorites': 'هێشتا چێشتی دڵخوازت نییە.',
    'all': 'هەموو چێشتەکان', 'searchResults': 'ئەنجامی گەڕان',
  },
  'fa': {
    'recipes': 'دستورها', 'mealType': 'نوع غذا', 'ingredients': 'مواد لازم', 'steps': 'طرز تهیه',
    'tips': 'نکته‌ها', 'prep': 'آماده‌سازی', 'cook': 'پخت',
    'minutes': 'دقیقه', 'servings': 'نفر', 'save': 'افزودن به علاقه‌مندی‌ها',
    'remove': 'حذف از علاقه‌مندی‌ها', 'emptySearch': 'دستور مشابهی پیدا نشد.',
    'notTranslated': 'هنوز دستوری به این زبان ترجمه نشده است.',
    'noFavorites': 'هنوز دستور موردعلاقه‌ای ذخیره نکرده‌اید.',
    'all': 'همه دستورها', 'searchResults': 'نتایج جستجو',
  },
};

String _text(Locale locale, String key) =>
    _ui[locale.languageCode]?[key] ?? _ui['en']![key]!;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final code = prefs.getString('app_language') ?? 'ar';
  final locale = _contentReadyLocales.firstWhere(
    (item) => item.languageCode == code,
    orElse: () => const Locale('ar'),
  );
  runApp(LakiSidatiApp(initialLocale: locale));
}

class LakiSidatiApp extends StatefulWidget {
  const LakiSidatiApp({super.key, required this.initialLocale});
  final Locale initialLocale;

  @override
  State<LakiSidatiApp> createState() => _LakiSidatiAppState();
}

class _LakiSidatiAppState extends State<LakiSidatiApp> {
  late Locale _locale = widget.initialLocale;

  Future<void> _changeLanguage(String code) async {
    final selected = _contentReadyLocales.firstWhere((item) => item.languageCode == code);
    setState(() => _locale = selected);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', code);
  }

  @override
  Widget build(BuildContext context) {
    final rtl = const ['ar', 'ku', 'fa'].contains(_locale.languageCode);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: _locale,
      supportedLocales: _supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _forest, primary: _forest, secondary: _rose, surface: _cream,
        ),
      ),
      home: HomeScreen(locale: _locale, onLanguageChanged: _changeLanguage),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.locale, required this.onLanguageChanged});
  final Locale locale;
  final ValueChanged<String> onLanguageChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  String _query = '';
  String? _category;
  Set<String> _favorites = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _favorites = (prefs.getStringList('favorite_recipe_ids') ?? []).toSet());
  }

  Future<void> _toggleFavorite(Recipe recipe) async {
    final next = Set<String>.from(_favorites);
    if (!next.add(recipe.id)) next.remove(recipe.id);
    setState(() => _favorites = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_recipe_ids', next.toList());
  }

  List<Recipe> get _availableRecipes => starterRecipes
      .where((recipe) => recipe.hasTranslation(widget.locale.languageCode))
      .toList();

  List<Recipe> _filteredRecipes({bool favoritesOnly = false}) {
    final normalized = _query.trim().toLowerCase();
    return _availableRecipes.where((recipe) {
      final translation = recipe.translationFor(widget.locale.languageCode)!;
      final inCategory = _category == null || recipe.categoryId == _category;
      final inFavorites = !favoritesOnly || _favorites.contains(recipe.id);
      final matches = normalized.isEmpty ||
          translation.name.toLowerCase().contains(normalized) ||
          translation.description.toLowerCase().contains(normalized) ||
          translation.ingredients.any((item) => item.toLowerCase().contains(normalized));
      return inCategory && inFavorites && matches;
    }).toList();
  }

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => RecipeDetailsPage(
        recipe: recipe,
        locale: widget.locale,
        isFavorite: _favorites.contains(recipe.id),
        onFavoriteTap: () => _toggleFavorite(recipe),
      ),
    )).then((_) { if (mounted) setState(() {}); });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _cream,
        title: Text(strings.appTitle, style: const TextStyle(color: _forest, fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: strings.favorites,
            onPressed: () => setState(() => _tab = 1),
            icon: const Icon(Icons.favorite_border, color: _rose),
          ),
        ],
      ),
      body: _tab == 0 ? _home(strings) : _tab == 1 ? _favoritesPage(strings) : _settings(strings),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: strings.home),
          NavigationDestination(icon: const Icon(Icons.favorite_border), selectedIcon: const Icon(Icons.favorite), label: strings.favorites),
          NavigationDestination(icon: const Icon(Icons.tune), label: strings.settings),
        ],
      ),
    );
  }

  Widget _home(AppLocalizations strings) {
    final categories = <_Category>[
      _Category('iraqi', strings.iraqi, Icons.rice_bowl_outlined),
      _Category('eastern', strings.eastern, Icons.restaurant_menu),
      _Category('western', strings.western, Icons.dinner_dining),
      _Category('desserts', strings.desserts, Icons.cake_outlined),
      _Category('appetizers', strings.appetizers, Icons.tapas_outlined),
      _Category('pastries', strings.pastries, Icons.bakery_dining_outlined),
    ];
    final recipes = _filteredRecipes();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 26),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [_forest, Color(0xFF45685A)]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _gold, width: 1.2),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(strings.welcomeTitle, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 9),
            Text(strings.welcomeSubtitle, style: const TextStyle(color: Color(0xFFF4E9DF))),
            const SizedBox(height: 14),
            const Align(alignment: AlignmentDirectional.centerEnd, child: Icon(Icons.spa_outlined, color: _gold, size: 34)),
          ]),
        ),
        const SizedBox(height: 20),
        TextField(
          onChanged: (value) => setState(() { _query = value; _category = null; }),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: strings.searchHint,
            prefixIcon: const Icon(Icons.search, color: _rose),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 24),
        Text(strings.categoriesTitle, style: const TextStyle(color: _forest, fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.55),
          itemBuilder: (context, index) {
            final item = categories[index];
            final count = _availableRecipes.where((recipe) => recipe.categoryId == item.id).length;
            return Material(
              color: Colors.white, borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  final categoryRecipes = _availableRecipes
                      .where((recipe) => recipe.categoryId == item.id)
                      .toList();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => CategoryRecipesPage(
                      title: item.name,
                      recipes: categoryRecipes,
                      locale: widget.locale,
                      favorites: _favorites,
                      onRecipeTap: _openRecipe,
                      onFavoriteTap: _toggleFavorite,
                    ),
                  ));
                },
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: _gold.withValues(alpha: .45))),
                  padding: const EdgeInsets.all(12),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(item.icon, color: _rose, size: 28),
                    const SizedBox(height: 7),
                    Text(item.name, textAlign: TextAlign.center, style: const TextStyle(color: _forest, fontWeight: FontWeight.w700)),
                    Text('$count', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ]),
                ),
              ),
            );
          },
        ),
        if (_query.trim().isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(_text(widget.locale, 'searchResults'),
            style: const TextStyle(color: _forest, fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (recipes.isEmpty)
            _EmptyMessage(message: _availableRecipes.isEmpty
                ? _text(widget.locale, 'notTranslated')
                : _text(widget.locale, 'emptySearch'))
          else
            ...recipes.map((recipe) => _RecipeTile(
              recipe: recipe,
              locale: widget.locale,
              isFavorite: _favorites.contains(recipe.id),
              onTap: () => _openRecipe(recipe),
              onFavoriteTap: () => _toggleFavorite(recipe),
            )),
        ],
        const SizedBox(height: 24),
        Center(child: Text(strings.founder, textAlign: TextAlign.center, style: const TextStyle(color: _forest, fontWeight: FontWeight.w700))),
      ],
    );
  }

  Widget _favoritesPage(AppLocalizations strings) {
    final recipes = _filteredRecipes(favoritesOnly: true);
    return ListView(padding: const EdgeInsets.all(18), children: [
      Text(strings.favoritesTitle, style: const TextStyle(color: _forest, fontSize: 21, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      TextField(
        onChanged: (value) => setState(() => _query = value),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: strings.searchHint,
          prefixIcon: const Icon(Icons.search, color: _rose),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (recipes.isEmpty) _EmptyMessage(
        message: _favorites.isEmpty
            ? _text(widget.locale, 'noFavorites')
            : _text(widget.locale, 'emptySearch'),
      )
      else ...recipes.map((recipe) => _RecipeTile(
        recipe: recipe, locale: widget.locale, isFavorite: true,
        onTap: () => _openRecipe(recipe), onFavoriteTap: () => _toggleFavorite(recipe),
      )),
      const SizedBox(height: 24),
      Center(child: Text(strings.founder, style: const TextStyle(color: _forest, fontWeight: FontWeight.w700))),
    ]);
  }

  Widget _settings(AppLocalizations strings) => ListView(padding: const EdgeInsets.all(20), children: [
    Text(strings.settingsTitle, style: const TextStyle(color: _forest, fontSize: 21, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    Text(strings.languageHelp),
    const SizedBox(height: 18),
    DropdownButtonFormField<String>(
      initialValue: widget.locale.languageCode,
      decoration: InputDecoration(labelText: strings.language, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      items: _contentReadyLocales.map((locale) => DropdownMenuItem(value: locale.languageCode, child: Text(_languageNames[locale.languageCode]!))).toList(),
      onChanged: (code) { if (code != null) widget.onLanguageChanged(code); },
    ),
    const SizedBox(height: 28),
    Center(child: Text(strings.founder, textAlign: TextAlign.center, style: const TextStyle(color: _forest, fontWeight: FontWeight.w700))),
  ]);
}

class CategoryRecipesPage extends StatelessWidget {
  const CategoryRecipesPage({
    super.key,
    required this.title,
    required this.recipes,
    required this.locale,
    required this.favorites,
    required this.onRecipeTap,
    required this.onFavoriteTap,
  });

  final String title;
  final List<Recipe> recipes;
  final Locale locale;
  final Set<String> favorites;
  final ValueChanged<Recipe> onRecipeTap;
  final ValueChanged<Recipe> onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: _forest, fontWeight: FontWeight.w800)),
        backgroundColor: _cream,
      ),
      body: recipes.isEmpty
          ? _EmptyMessage(message: _text(locale, 'notTranslated'))
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  '${recipes.length} ${_text(locale, 'recipes')}',
                  style: const TextStyle(color: _forest, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                ...recipes.map((recipe) => _RecipeTile(
                  recipe: recipe,
                  locale: locale,
                  isFavorite: favorites.contains(recipe.id),
                  onTap: () => onRecipeTap(recipe),
                  onFavoriteTap: () => onFavoriteTap(recipe),
                )),
              ],
            ),
    );
  }
}

class _Category {
  const _Category(this.id, this.name, this.icon);
  final String id;
  final String name;
  final IconData icon;
}

class _RecipeTile extends StatelessWidget {
  const _RecipeTile({required this.recipe, required this.locale, required this.isFavorite, required this.onTap, required this.onFavoriteTap});
  final Recipe recipe;
  final Locale locale;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final data = recipe.translationFor(locale.languageCode)!;
    return Card(
      color: Colors.white, margin: const EdgeInsets.only(bottom: 11),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: _RecipeArtwork(
            imageUrl: recipe.imageUrl,
            width: 52,
            height: 52,
            iconSize: 27,
          ),
        ),
        title: Text(data.name, style: const TextStyle(color: _forest, fontWeight: FontWeight.bold)),
        subtitle: Text(data.description, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          tooltip: _text(locale, isFavorite ? 'remove' : 'save'),
          onPressed: onFavoriteTap,
          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: _rose),
        ),
      ),
    );
  }
}

class RecipeDetailsPage extends StatefulWidget {
  const RecipeDetailsPage({super.key, required this.recipe, required this.locale, required this.isFavorite, required this.onFavoriteTap});
  final Recipe recipe;
  final Locale locale;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  @override
  State<RecipeDetailsPage> createState() => _RecipeDetailsPageState();
}

class _RecipeDetailsPageState extends State<RecipeDetailsPage> {
  late bool _isFavorite = widget.isFavorite;

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final locale = widget.locale;
    final data = recipe.translationFor(locale.languageCode)!;
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(data.name),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              widget.onFavoriteTap();
            },
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border, color: _rose),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: _RecipeArtwork(
            imageUrl: recipe.imageUrl,
            width: double.infinity,
            height: 190,
            iconSize: 62,
          ),
        ),
        const SizedBox(height: 16),
        Text(data.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _forest)),
        const SizedBox(height: 8),
        Text(data.description, style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 16),
        Wrap(spacing: 9, runSpacing: 9, children: [
          if (recipe.mealType != null && locale.languageCode == 'ar')
            _InfoChip(label: '${_text(locale, 'mealType')}: ${recipe.mealType}'),
          _InfoChip(label: '${_text(locale, 'prep')}: ${recipe.preparationMinutes} ${_text(locale, 'minutes')}'),
          _InfoChip(label: '${_text(locale, 'cook')}: ${recipe.cookingMinutes} ${_text(locale, 'minutes')}'),
          _InfoChip(label: '${recipe.servings} ${_text(locale, 'servings')}'),
        ]),
        const SizedBox(height: 22),
        _Section(title: _text(locale, 'ingredients'), icon: Icons.shopping_basket_outlined, children: data.ingredients.map((item) => _Bullet(text: item)).toList()),
        _Section(title: _text(locale, 'steps'), icon: Icons.menu_book_outlined, children: data.steps.asMap().entries.map((entry) => _Step(number: entry.key + 1, text: entry.value)).toList()),
        _Section(title: _text(locale, 'tips'), icon: Icons.lightbulb_outline, children: data.tips.map((item) => _Bullet(text: item, color: _rose)).toList()),
        const SizedBox(height: 20),
        Center(child: Text(strings.founder, textAlign: TextAlign.center, style: const TextStyle(color: _forest, fontWeight: FontWeight.w700))),
      ]),
    );
  }
}

class _RecipeArtwork extends StatelessWidget {
  const _RecipeArtwork({
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.iconSize,
  });

  final String? imageUrl;
  final double width;
  final double height;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final source = imageUrl?.trim();
    final fallback = Container(
      width: width,
      height: height,
      color: _cream,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant_menu, color: _rose, size: iconSize),
    );

    if (source == null || source.isEmpty) return fallback;

    final image = source.startsWith('https://') || source.startsWith('http://')
        ? Image.network(
            source,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          )
        : Image.asset(
            source,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback,
          );

    return SizedBox(width: width, height: height, child: image);
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Chip(
    label: Text(label), backgroundColor: Colors.white,
    side: BorderSide(color: _gold.withValues(alpha: .55)),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.icon, required this.children});
  final String title;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: _rose), const SizedBox(width: 8), Text(title, style: const TextStyle(color: _forest, fontSize: 18, fontWeight: FontWeight.bold))]),
      const SizedBox(height: 9),
      ...children,
    ]),
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text, this.color = _forest});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 7), child: Icon(Icons.circle, size: 7, color: color)),
      const SizedBox(width: 9),
      Expanded(child: Text(text, style: const TextStyle(height: 1.5))),
    ]),
  );
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});
  final int number;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CircleAvatar(radius: 13, backgroundColor: _forest, child: Text('$number', style: const TextStyle(color: Colors.white, fontSize: 12))),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(height: 1.5))),
    ]),
  );
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 18),
    child: Column(children: [
      const Icon(Icons.menu_book_outlined, color: _rose, size: 42),
      const SizedBox(height: 12),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
    ]),
  );
}
