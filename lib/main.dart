import 'package:flutter/material.dart';

const Color _forest = Color(0xFF29483D);
const Color _rose = Color(0xFFB97883);
const Color _cream = Color(0xFFFFF9F5);
const Color _gold = Color(0xFFC5A36A);

void main() {
  runApp(const LakiSidatiApp());
}

class LakiSidatiApp extends StatelessWidget {
  const LakiSidatiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لكِ سيدتي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _forest,
          primary: _forest,
          secondary: _rose,
          surface: _cream,
        ),
        fontFamily: null,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<_RecipeCategory> _categories = [
    _RecipeCategory('المطبخ العراقي', Icons.rice_bowl_outlined),
    _RecipeCategory('المطبخ الشرقي', Icons.restaurant_menu),
    _RecipeCategory('المطبخ الغربي', Icons.dinner_dining),
    _RecipeCategory('الحلويات', Icons.cake_outlined),
    _RecipeCategory('المقبلات', Icons.tapas_outlined),
    _RecipeCategory('المعجنات', Icons.bakery_dining_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _cream,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'لكِ سيدتي',
            style: TextStyle(
              color: _forest,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'المفضلة',
              onPressed: () => setState(() => _selectedIndex = 1),
              icon: const Icon(Icons.favorite_border, color: _rose),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: _selectedIndex == 0
            ? _buildHomeContent()
            : _selectedIndex == 1
                ? const _PlaceholderPage(
                    icon: Icons.favorite_border,
                    title: 'وصفاتي المفضلة',
                    subtitle: 'ستظهر هنا الوصفات التي تحفظينها.',
                  )
                : const _PlaceholderPage(
                    icon: Icons.settings_outlined,
                    title: 'الإعدادات',
                    subtitle: 'إعدادات التطبيق واللغة.',
                  ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          backgroundColor: Colors.white,
          indicatorColor: _rose.withValues(alpha: 0.14),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'المفضلة',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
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
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أهلاً بكِ في عالم النكهات',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 9),
              Text(
                'وصفات مختارة، ومذاقات تجمع العائلة.',
                style: TextStyle(color: Color(0xFFF4E9DF), fontSize: 14),
              ),
              SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Icon(Icons.spa_outlined, color: _gold, size: 34),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        TextField(
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'ابحثي عن وصفة أو مكوّن...',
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
        const Text(
          'اكتشفي أقسام المطبخ',
          style: TextStyle(
            color: _forest,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
          ),
          itemBuilder: (context, index) {
            final category = _categories[index];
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
        const Center(
          child: Text(
            'المؤسس والمطور: ضرغام وتوت',
            style: TextStyle(
              color: _forest,
              fontWeight: FontWeight.w700,
              fontSize: 13,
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
