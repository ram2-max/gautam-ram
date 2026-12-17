import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/favorites_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const XitingApp());
}

class XitingApp extends StatelessWidget {
  const XitingApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Colors.deepOrange;
    return MaterialApp(
      title: 'Xiting Recipes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: seed,
          foregroundColor: Colors.white,
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  static const _titles = ['Xiting Recipes', 'Search', 'Favorites'];
  final _screens = const [HomeScreen(), SearchScreen(), FavoritesScreen()];

  void _showAbout() {
    showDialog<void>(context: context, builder: (context) => AlertDialog(
      title: const Text('About Xiting Recipes'),
      content: const Column(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(radius: 46, backgroundImage: NetworkImage('https://avatars.githubusercontent.com/u/230293750?v=4')),
        SizedBox(height: 12),
        Text('Gautam Ram', style: TextStyle(fontWeight: FontWeight.bold)),
        Text('Student ID: Not provided'),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index]), actions: [IconButton(onPressed: _showAbout, icon: const Icon(Icons.info_outline), tooltip: 'About')]),
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }
}
