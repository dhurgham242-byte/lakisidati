import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';

const Color _forest = Color(0xFF29483D);
const Color _rose = Color(0xFFB97883);
const Color _cream = Color(0xFFFFF9F5);
const Color _gold = Color(0xFFC5A36A);

const List<Locale> _supportedLocales = [
  Locale('ar'),
  Locale('en'),
  Locale('fr'),
  Locale('tr'),
  Locale('de'),
  Locale('es'),
  Locale('ku'),
  Locale('fa'),
];

const Map<String, String> _languageNames = {
  'ar': 'العربية',
  'en': 'English',
  'fr': 'Français',
  'tr': 'Türkçe',
  'de': 'Deutsch',
  'es': 'Español',
  'ku': 'کوردی (سۆرانی)',
  'fa': 'فارسی',
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final savedLanguage = preferences.getString('app_language') ?? 'ar';
  final initialLocale = _supportedLocales.firstWhere(
    (locale) => locale.languageCode == savedLanguage,
    orElse: () => const Locale('ar'),
  );
  runApp(LakiSidatiApp(initialLocale: initialLocale));
}

class LakiSidatiApp extends StatefulWidget {
  const LakiSidatiApp({super.key, required this.initialLocale});

  final Locale initialLocale;

  @override
  State<LakiSidatiApp> createState() => _LakiSidatiAppState();
}

class _LakiSidatiAppState extends State<LakiSidatiApp> {
  late Locale _locale = widget.initialLocale;

  Future<void> _changeLanguage(String languageCode) async {
    final selected = _supportedLocales.firstWhere(
      (locale) => locale.languageCode == languageCode,
    );
    setState(() => _locale = selected);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('app_language', languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: _supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final code = _locale.languageCode;
        final isRtl = code == 'ar' || code == 'fa' || code == 'ku';
        return Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _forest,
          primary: _forest,
          secondary: _rose,
          surface: _cream,
        ),
      ),
      home: HomeScreen(
        locale: _locale,
        onLanguageChanged: _changeLanguage,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.locale,
    required this.onLanguageChanged,
  });

  final Locale locale;
  final ValueChanged<String> onLanguageChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _cream,
        surfaceTintColor: Colors.transparent,
        title: Text(
          strings.appTitle,
          style: const TextStyle(
            color: _forest,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: strings.favorites,
            onPressed: () => setState(() => _selectedIndex = 1),
            icon: const Icon(Icons.favorite_border, color: _rose),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _selectedIndex == 0
          ? _buildHomeContent(strings)
          : _selectedIndex == 1
              ? _PlaceholderPage(
                  icon: Icons.favorite_border,
                  title: strings.favoritesTitle,
                  subtitle: strings.favoritesSubtitle,
                )
              : _buildSettings(strings),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: _rose.withValues(alpha: 0.14),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: strings.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: strings.favorites,
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune),
            label: strings.settings,
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(AppLocalizations strings) {
    final categories = <_RecipeCategory>[
      _RecipeCategory(strings.iraqi, Icons.rice_bowl_outlined),
      _RecipeCategory(strings.eastern, Icons.restaurant_menu),
      _RecipeCategory(strings.western, Icons.dinner_dining),
      _RecipeCategory(strings.desserts, Icons.cake_outlined),
      _RecipeCategory(strings.appetizers, Icons.tapas_outlined),
      _RecipeCategory(strings.pastries, Icons.bakery_dining_outlined),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [_forest, Color(0xFF45685A)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _gold, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.welcomeTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                strings.welcomeSubtitle,
                style: const TextStyle(color: Color(0xFFF4E9DF), fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Icon(Icons.spa_outlined, color: _gold, size: 34),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        TextField(
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: strings.searchHint,
            prefixIcon: const Icon(Icons.search, color: _rose),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 26),
        Text(
          strings.categoriesTitle,
          style: const TextStyle(
            color: _forest,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (context, index) {
            final category = categories[index];
            return Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {},
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _gold.withValues(alpha: 0.45)),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(category.icon, color: _rose, size: 29),
                      const SizedBox(height: 9),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _forest,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 28),
        Center(
          child: Text(
            strings.founder,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _forest,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettings(AppLocalizations strings) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          strings.settingsTitle,
          style: const TextStyle(
            color: _forest,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(strings.languageHelp),
        const SizedBox(height: 18),
        DropdownButtonFormField<String>(
          value: widget.locale.languageCode,
          decoration: InputDecoration(
            labelText: strings.language,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          items: _supportedLocales.map((locale) {
            final code = locale.languageCode;
            return DropdownMenuItem<String>(
              value: code,
              child: Text(_languageNames[code]!),
            );
          }).toList(),
          onChanged: (code) {
            if (code != null) widget.onLanguageChanged(code);
          },
        ),
        const SizedBox(height: 28),
        Center(
          child: Text(
            strings.founder,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _forest,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _RecipeCategory {
  const _RecipeCategory(this.name, this.icon);

  final String name;
  final IconData icon;
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _rose, size: 48),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _forest,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
