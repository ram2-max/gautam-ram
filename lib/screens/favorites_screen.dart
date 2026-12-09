import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => FavoritesScreenState();
}

class FavoritesScreenState extends State<FavoritesScreen> with WidgetsBindingObserver {
  final _storage = FavoritesStorage();
  List<Meal> _favorites = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); _load(); }

  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) { if (state == AppLifecycleState.resumed) _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final favorites = await _storage.loadFavorites();
    if (!mounted) return;
    setState(() { _favorites = favorites; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_favorites.isEmpty) return const Center(child: Text('No favorite meals yet'));
    return RefreshIndicator(onRefresh: _load, child: ListView.builder(itemCount: _favorites.length, itemBuilder: (context, index) {
      final meal = _favorites[index];
      return MealCard(meal: meal, onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id))); _load(); });
    }));
  }
}
