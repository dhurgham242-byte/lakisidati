import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/recipe_catalog.dart';
import 'l10n/app_localizations.dart';
import 'models/recipe.dart';

const Color _forest = Color(0xFF0E563F);
const Color _rose = Color(0xFFD6AD55);
const Color _cream = Color(0xFFE9E4D9);
const Color _surface = Color(0xFFF5F0E6);
const Color _muted = Color(0xFF46534C);
const Color _gold = Color(0xFFD6AD55);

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
    'measureNote': 'القياس المعتمد: الكوب المعياري 250 مل، الملعقة الكبيرة 15 مل، والملعقة الصغيرة 5 مل. تُستخدم الأوزان بالغرام أو الكيلوغرام، والسوائل بالملليلتر أو اللتر، والعدد عند الحاجة.',
    'aboutDish': 'عن الأكلة',
    'searchInSection': 'ابحثي داخل هذا القسم عن أكلة...',
    'recipeCountLabel': 'أكلة',
    'clearSearch': 'مسح البحث',
    'noFavorites': 'لم تحفظي وصفات بعد. اختاري قلب الوصفة لإضافتها هنا.',
    'all': 'كل الوصفات', 'searchResults': 'نتائج البحث',
    'notifications': 'الإشعارات',
    'notificationsTitle': 'الإشعارات',
    'notificationsEmpty': 'لا توجد إشعارات حالياً. ستظهر هنا تنبيهات التطبيق عند توفرها.',
  },
  'en': {
    'recipes': 'Recipes', 'mealType': 'Dish type', 'ingredients': 'Ingredients', 'steps': 'Preparation',
    'tips': 'Tips & secrets', 'prep': 'Prep', 'cook': 'Cook',
    'minutes': 'min', 'servings': 'servings', 'save': 'Add to favorites',
    'remove': 'Remove from favorites', 'emptySearch': 'No matching recipes found.',
    'notTranslated': 'Recipes are not translated into this language yet.',
    'aboutDish': 'About this dish',
    'searchInSection': 'Search recipes in this section...',
    'recipeCountLabel': 'recipes',
    'clearSearch': 'Clear search',
    'noFavorites': 'No saved recipes yet. Tap a heart to save one here.',
    'all': 'All recipes', 'searchResults': 'Search results',
    'notifications': 'Notifications',
    'notificationsTitle': 'Notifications',
    'notificationsEmpty': 'There are no notifications right now. App alerts will appear here when available.',
  },
  'fr': {
    'recipes': 'Recettes', 'mealType': 'Type de plat', 'ingredients': 'Ingrédients', 'steps': 'Préparation',
    'tips': 'Conseils', 'prep': 'Préparation', 'cook': 'Cuisson',
    'minutes': 'min', 'servings': 'personnes', 'save': 'Ajouter aux favoris',
    'remove': 'Retirer des favoris', 'emptySearch': 'Aucune recette trouvée.',
    'notTranslated': 'Les recettes ne sont pas encore traduites dans cette langue.',
    'noFavorites': 'Aucune recette enregistrée. Touchez le cœur pour en ajouter.',
    'all': 'Toutes les recettes', 'searchResults': 'Résultats',
    'notifications': 'Notifications',
    'notificationsTitle': 'Notifications',
    'notificationsEmpty': 'Aucune notification pour le moment. Les alertes de l’application apparaîtront ici lorsqu’elles seront disponibles.',
  },
  'tr': {
    'recipes': 'Tarifler', 'mealType': 'Yemek türü', 'ingredients': 'Malzemeler', 'steps': 'Hazırlanışı',
    'tips': 'İpuçları', 'prep': 'Hazırlık', 'cook': 'Pişirme',
    'minutes': 'dk', 'servings': 'kişilik', 'save': 'Favorilere ekle',
    'remove': 'Favorilerden çıkar', 'emptySearch': 'Eşleşen tarif bulunamadı.',
    'notTranslated': 'Bu dilde henüz çevrilmiş tarif yok.',
    'noFavorites': 'Henüz favori tarif yok. Kalbe dokunarak kaydedin.',
    'all': 'Tüm tarifler', 'searchResults': 'Arama sonuçları',
    'notifications': 'Bildirimler',
    'notificationsTitle': 'Bildirimler',
    'notificationsEmpty': 'Şu anda bildirim yok. Uygulama uyarıları kullanılabilir olduğunda burada görünecek.',
  },
  'de': {
    'recipes': 'Rezepte', 'mealType': 'Gerichttyp', 'ingredients': 'Zutaten', 'steps': 'Zubereitung',
    'tips': 'Tipps', 'prep': 'Vorbereitung', 'cook': 'Kochzeit',
    'minutes': 'Min.', 'servings': 'Portionen', 'save': 'Zu Favoriten',
    'remove': 'Aus Favoriten entfernen', 'emptySearch': 'Keine passenden Rezepte.',
    'notTranslated': 'Für diese Sprache gibt es noch keine übersetzten Rezepte.',
    'noFavorites': 'Noch keine Favoriten. Tippe auf das Herz zum Speichern.',
    'all': 'Alle Rezepte', 'searchResults': 'Suchergebnisse',
    'notifications': 'Benachrichtigungen',
    'notificationsTitle': 'Benachrichtigungen',
    'notificationsEmpty': 'Zurzeit gibt es keine Benachrichtigungen. App-Hinweise erscheinen hier, sobald sie verfügbar sind.',
  },
  'es': {
    'recipes': 'Recetas', 'mealType': 'Tipo de plato', 'ingredients': 'Ingredientes', 'steps': 'Preparación',
    'tips': 'Consejos', 'prep': 'Preparación', 'cook': 'Cocción',
    'minutes': 'min', 'servings': 'porciones', 'save': 'Añadir a favoritos',
    'remove': 'Quitar de favoritos', 'emptySearch': 'No se encontraron recetas.',
    'notTranslated': 'Aún no hay recetas traducidas a este idioma.',
    'noFavorites': 'Aún no hay favoritos. Pulsa el corazón para guardar.',
    'all': 'Todas las recetas', 'searchResults': 'Resultados',
    'notifications': 'Notificaciones',
    'notificationsTitle': 'Notificaciones',
    'notificationsEmpty': 'No hay notificaciones por ahora. Las alertas de la aplicación aparecerán aquí cuando estén disponibles.',
  },
  'ku': {
    'recipes': 'چێشتەکان', 'mealType': 'جۆری خواردن', 'ingredients': 'پێکهاتەکان', 'steps': 'ئامادەکردن',
    'tips': 'ئامۆژگاری', 'prep': 'ئامادەکردن', 'cook': 'لێنان',
    'minutes': 'خولەک', 'servings': 'کەس', 'save': 'زیادکردن بۆ دڵخوازەکان',
    'remove': 'لابردن لە دڵخوازەکان', 'emptySearch': 'هیچ چێشتێک نەدۆزرایەوە.',
    'notTranslated': 'هێشتا چێشتی وەرگێڕدراو بەردەست نییە.',
    'noFavorites': 'هێشتا چێشتی دڵخوازت نییە.',
    'all': 'هەموو چێشتەکان', 'searchResults': 'ئەنجامی گەڕان',
    'notifications': 'ئاگادارکردنەوەکان',
    'notificationsTitle': 'ئاگادارکردنەوەکان',
    'notificationsEmpty': 'لە ئێستادا هیچ ئاگادارکردنەوەیەک نییە. ئاگادارییەکانی ئەپ لێرە دەردەکەون کاتێک بەردەست بن.',
  },
  'fa': {
    'recipes': 'دستورها', 'mealType': 'نوع غذا', 'ingredients': 'مواد لازم', 'steps': 'طرز تهیه',
    'tips': 'نکته‌ها', 'prep': 'آماده‌سازی', 'cook': 'پخت',
    'minutes': 'دقیقه', 'servings': 'نفر', 'save': 'افزودن به علاقه‌مندی‌ها',
    'remove': 'حذف از علاقه‌مندی‌ها', 'emptySearch': 'دستور مشابهی پیدا نشد.',
    'notTranslated': 'هنوز دستوری به این زبان ترجمه نشده است.',
    'noFavorites': 'هنوز دستور موردعلاقه‌ای ذخیره نکرده‌اید.',
    'all': 'همه دستورها', 'searchResults': 'نتایج جستجو',
    'notifications': 'اعلان‌ها',
    'notificationsTitle': 'اعلان‌ها',
    'notificationsEmpty': 'در حال حاضر اعلانی وجود ندارد. هشدارهای برنامه در صورت فعال‌شدن اینجا نمایش داده می‌شوند.',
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
        appBarTheme: const AppBarTheme(backgroundColor: _cream, foregroundColor: _forest, elevation: 0),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: _muted, height: 1.5),
          bodyMedium: TextStyle(color: _muted, height: 1.45),
          bodySmall: TextStyle(color: _muted),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true, fillColor: _surface,
          hintStyle: TextStyle(color: _muted),
          labelStyle: TextStyle(color: _forest),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: _surface,
          indicatorColor: Color(0xFFDCE6DD),
          labelTextStyle: WidgetStatePropertyAll(TextStyle(color: _forest, fontWeight: FontWeight.w600)),
        ),
        cardTheme: const CardThemeData(color: _surface, elevation: 1),
        colorScheme: ColorScheme.fromSeed(
          seedColor: _forest, primary: _forest, secondary: _gold, surface: _cream,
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
            onPressed: () => setState(() => _tab = 2),
            icon: const Icon(Icons.favorite_border, color: _rose),
          ),
        ],
      ),
      body: _tab == 0 ? _home(strings) : _tab == 1 ? _notificationsPage() : _tab == 2 ? _favoritesPage(strings) : _settings(strings),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: strings.home),
          NavigationDestination(icon: const Icon(Icons.notifications_none), selectedIcon: const Icon(Icons.notifications), label: _text(widget.locale, 'notifications')),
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
      _Category('desserts', strings.desserts, Icons.cake_outlined),
      _Category('pastries', strings.pastries, Icons.bakery_dining_outlined),
      _Category('appetizers', strings.appetizers, Icons.tapas_outlined),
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
            filled: true, fillColor: _surface,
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
              color: _surface, borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  final categoryRecipes = _availableRecipes
                      .where((recipe) => recipe.categoryId == item.id)
                      .toList();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => item.id == 'eastern'
                        ? EasternCuisinePage(
                            title: item.name,
                            recipes: categoryRecipes,
                            locale: widget.locale,
                            favorites: _favorites,
                            onRecipeTap: _openRecipe,
                            onFavoriteTap: _toggleFavorite,
                          )
                        : CategoryRecipesPage(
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
          fillColor: _surface,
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

  Widget _notificationsPage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        _text(widget.locale, 'notificationsTitle'),
        style: const TextStyle(color: _forest, fontSize: 21, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 12),
      _EmptyMessage(message: _text(widget.locale, 'notificationsEmpty')),
    ],
  );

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

class EasternCuisinePage extends StatefulWidget {
  const EasternCuisinePage({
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
  State<EasternCuisinePage> createState() => _EasternCuisinePageState();
}

class _EasternCuisinePageState extends State<EasternCuisinePage> {
  String _query = '';
  late Set<String> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = Set<String>.from(widget.favorites);
  }

  void _toggleFavorite(Recipe recipe) {
    setState(() {
      if (!_favorites.add(recipe.id)) _favorites.remove(recipe.id);
    });
    widget.onFavoriteTap(recipe);
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final filtered = widget.recipes.where((recipe) {
      final data = recipe.translationFor(widget.locale.languageCode)!;
      return query.isEmpty ||
          data.name.toLowerCase().contains(query) ||
          data.description.toLowerCase().contains(query) ||
          data.ingredients.any((item) => item.toLowerCase().contains(query));
    }).toList()
      ..sort((a, b) => a.translationFor(widget.locale.languageCode)!.name
          .compareTo(b.translationFor(widget.locale.languageCode)!.name));

    const countryOrder = [
      'syria', 'lebanon', 'palestine', 'jordan', 'egypt', 'saudi',
      'yemen', 'morocco', 'tunisia', 'turkey', 'iran', 'unassigned',
    ];
    const countryNames = {
      'syria': 'سورية',
      'lebanon': 'لبنان',
      'palestine': 'فلسطين',
      'jordan': 'الأردن',
      'egypt': 'مصر',
      'saudi': 'السعودية',
      'yemen': 'اليمن',
      'morocco': 'المغرب',
      'tunisia': 'تونس',
      'turkey': 'تركيا',
      'iran': 'إيران',
      'unassigned': 'بانتظار توثيق البلد',
    };
    final countries = countryOrder
        .where((country) => widget.recipes.any(
            (recipe) => (recipe.countryId ?? 'unassigned') == country))
        .toList();
    if (countries.isEmpty) countries.add('unassigned');

    return DefaultTabController(
      length: countries.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title,
              style: const TextStyle(color: _forest, fontWeight: FontWeight.w800)),
          backgroundColor: _cream,
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: _forest,
            unselectedLabelColor: _muted,
            indicatorColor: _gold,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            tabs: countries
                .map((country) => Tab(text: countryNames[country] ?? country))
                .toList(),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: _text(widget.locale, 'searchInSection'),
                  prefixIcon: const Icon(Icons.search, color: _gold),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: _text(widget.locale, 'clearSearch'),
                          onPressed: () => setState(() => _query = ''),
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                  fillColor: _surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: _gold.withValues(alpha: .5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: _gold.withValues(alpha: .5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: _forest, width: 1.5),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: countries.map((country) {
                  final recipes = filtered
                      .where((recipe) =>
                          (recipe.countryId ?? 'unassigned') == country)
                      .toList();
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(20, 7, 20, 5),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '${recipes.length} ${_text(widget.locale, 'recipeCountLabel')}',
                            style: const TextStyle(
                                color: _forest, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      Expanded(
                        child: recipes.isEmpty
                            ? _EmptyMessage(
                                message: _text(widget.locale, 'emptySearch'))
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(18, 5, 18, 24),
                                itemCount: recipes.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final recipe = recipes[index];
                                  return _RecipeTile(
                                    recipe: recipe,
                                    locale: widget.locale,
                                    isFavorite: _favorites.contains(recipe.id),
                                    onTap: () => widget.onRecipeTap(recipe),
                                    onFavoriteTap: () => _toggleFavorite(recipe),
                                    sequenceNumber: index + 1,
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryRecipesPage extends StatefulWidget {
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
  State<CategoryRecipesPage> createState() => _CategoryRecipesPageState();
}

class _CategoryRecipesPageState extends State<CategoryRecipesPage> {
  String _query = '';
  late Set<String> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = Set<String>.from(widget.favorites);
  }

  void _toggleFavorite(Recipe recipe) {
    setState(() {
      if (!_favorites.add(recipe.id)) _favorites.remove(recipe.id);
    });
    widget.onFavoriteTap(recipe);
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final recipes = widget.recipes.where((recipe) {
      final data = recipe.translationFor(widget.locale.languageCode)!;
      return query.isEmpty ||
          data.name.toLowerCase().contains(query) ||
          data.description.toLowerCase().contains(query) ||
          data.ingredients.any((item) => item.toLowerCase().contains(query));
    }).toList()
      ..sort((a, b) => a
          .translationFor(widget.locale.languageCode)!
          .name
          .compareTo(b.translationFor(widget.locale.languageCode)!.name));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: _forest, fontWeight: FontWeight.w800)),
        backgroundColor: _cream,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: _text(widget.locale, 'searchInSection'),
                prefixIcon: const Icon(Icons.search, color: _rose),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: _text(widget.locale, 'clearSearch'),
                        onPressed: () => setState(() => _query = ''),
                        icon: const Icon(Icons.close),
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: BorderSide(color: _gold.withValues(alpha: .45)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: BorderSide(color: _gold.withValues(alpha: .45)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(17),
                  borderSide: const BorderSide(color: _forest, width: 1.5),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${recipes.length} ${_text(widget.locale, 'recipeCountLabel')}',
                style: const TextStyle(color: _forest, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Expanded(
            child: recipes.isEmpty
                ? _EmptyMessage(
                    message: widget.recipes.isEmpty
                        ? _text(widget.locale, 'notTranslated')
                        : _text(widget.locale, 'emptySearch'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    itemCount: recipes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return _RecipeTile(
                        recipe: recipe,
                        locale: widget.locale,
                        isFavorite: _favorites.contains(recipe.id),
                        onTap: () => widget.onRecipeTap(recipe),
                        onFavoriteTap: () => _toggleFavorite(recipe),
                        sequenceNumber: index + 1,
                      );
                    },
                  ),
          ),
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
  const _RecipeTile({
    required this.recipe,
    required this.locale,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    this.sequenceNumber,
  });

  final Recipe recipe;
  final Locale locale;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final int? sequenceNumber;

  @override
  Widget build(BuildContext context) {
    final data = recipe.translationFor(locale.languageCode)!;
    return Card(
      color: _surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: _gold.withValues(alpha: .28)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsetsDirectional.only(start: 14, end: 8, top: 2, bottom: 2),
        leading: sequenceNumber == null
            ? const Icon(Icons.menu_book_outlined, color: _forest)
            : CircleAvatar(
                radius: 17,
                backgroundColor: const Color(0xFFE7F3ED),
                child: Text(
                  '$sequenceNumber',
                  style: const TextStyle(color: _forest, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
        title: Text(
          data.name,
          style: const TextStyle(color: _forest, fontWeight: FontWeight.w700, fontSize: 15.5),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: _text(locale, isFavorite ? 'remove' : 'save'),
              onPressed: onFavoriteTap,
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _rose,
              ),
            ),
            const Icon(Icons.chevron_right, color: _forest, size: 21),
          ],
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
        _Section(
          title: _text(locale, 'aboutDish'),
          icon: Icons.info_outline,
          children: [
            Text(data.description, style: const TextStyle(height: 1.65, fontSize: 15.5)),
          ],
        ),
        _Section(
          title: _text(locale, 'ingredients'),
          icon: Icons.shopping_basket_outlined,
          children: [
            Text(
              _text(locale, 'measureNote'),
              style: const TextStyle(color: _muted, height: 1.5),
            ),
            const SizedBox(height: 12),
            ...data.ingredients.map((item) => _Bullet(text: item)),
          ],
        ),
        _Section(
          title: _text(locale, 'steps'),
          icon: Icons.menu_book_outlined,
          children: data.steps
              .asMap()
              .entries
              .map((entry) => _Step(number: entry.key + 1, text: entry.value))
              .toList(),
        ),
      ]),
    );
  }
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
  const _Bullet({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: 7), child: Icon(Icons.circle, size: 7, color: _forest)),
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
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: _muted)),
    ]),
  );
}
