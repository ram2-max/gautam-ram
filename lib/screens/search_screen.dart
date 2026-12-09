import 'dart:async';
import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = MealApi();
  final _controller = TextEditingController();
  List<Meal> _results = [];
  bool _loading = false;
  bool _searched = false;
  String? _error;
  Timer? _timer;

  @override
  void dispose() { _timer?.cancel(); _controller.dispose(); super.dispose(); }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () => _search(value));
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) { setState(() { _results = []; _searched = false; _error = null; _loading = false; }); return; }
    setState(() { _loading = true; _searched = true; _error = null; });
    try {
      final results = await _api.searchMeals(query);
      if (!mounted) return;
      setState(() { _results = results; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'Search failed. Check your internet connection.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(padding: const EdgeInsets.all(12), child: TextField(controller: _controller, onChanged: _onChanged, decoration: InputDecoration(hintText: 'Search meals', prefixIcon: const Icon(Icons.search), border: const OutlineInputBorder(), suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () { _controller.clear(); _search(''); })))),
      Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!, textAlign: TextAlign.center), const SizedBox(height: 12), ElevatedButton(onPressed: () => _search(_controller.text), child: const Text('Retry'))]))
              : !_searched
                  ? const Center(child: Text('Type a meal name to begin'))
                  : _results.isEmpty
                      ? const Center(child: Text('No meals found'))
                      : ListView.builder(itemCount: _results.length, itemBuilder: (context, index) {
                          final meal = _results[index];
                          return MealCard(meal: meal, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id))));
                        })),
    ]);
  }
}
