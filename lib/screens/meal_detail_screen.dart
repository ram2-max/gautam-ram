import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final _api = MealApi();
  final _favorites = FavoritesStorage();
  Meal? _meal;
  bool _loading = true;
  bool _favorite = false;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final meal = await _api.fetchMealById(widget.mealId);
      final saved = await _favorites.loadFavorites();
      if (!mounted) return;
      setState(() { _meal = meal; _favorite = saved.any((item) => item.id == meal.id); _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'Could not load this recipe. Check your internet connection.'; });
    }
  }

  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null) return;
    final saved = await _favorites.loadFavorites();
    if (_favorite) {
      saved.removeWhere((item) => item.id == meal.id);
    } else {
      if (!saved.any((item) => item.id == meal.id)) saved.add(meal);
    }
    await _favorites.saveFavorites(saved);
    if (!mounted) return;
    setState(() => _favorite = !_favorite);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_meal?.name ?? 'Recipe'), actions: [_ifLoadedHeart()]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!, textAlign: TextAlign.center), const SizedBox(height: 12), ElevatedButton(onPressed: _load, child: const Text('Retry'))])))
              : _meal == null
                  ? const Center(child: Text('Recipe not found'))
                  : _buildDetails(_meal!),
    );
  }

  Widget _ifLoadedHeart() {
    if (_meal == null) return const SizedBox.shrink();
    return IconButton(icon: Icon(_favorite ? Icons.favorite : Icons.favorite_border, color: _favorite ? Colors.red : null), onPressed: _toggleFavorite, tooltip: _favorite ? 'Remove from favorites' : 'Add to favorites');
  }

  Widget _buildDetails(Meal meal) {
    return SingleChildScrollView(padding: const EdgeInsets.only(bottom: 24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (meal.thumb.isNotEmpty) Image.network(meal.thumb, width: double.infinity, height: 240, fit: BoxFit.cover),
      Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(meal.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [if (meal.category.isNotEmpty) Chip(label: Text(meal.category)), if (meal.area.isNotEmpty) Chip(label: Text(meal.area))]),
        const SizedBox(height: 16),
        Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...meal.ingredients.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('• '), Expanded(child: Text(item))]))),
        const SizedBox(height: 16),
        Text('Instructions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(meal.instructions),
      ])),
    ]));
  }
}
