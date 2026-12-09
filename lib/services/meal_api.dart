import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/categories.php'));
    if (response.statusCode != 200) throw Exception('Failed to load categories');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['categories'] as List<dynamic>?;
    if (list == null) return [];
    return list.map((item) => Category.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final uri = Uri.parse('$baseUrl/filter.php').replace(queryParameters: {'c': category});
    final response = await http.get(uri);
    if (response.statusCode != 200) throw Exception('Failed to load meals');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];
    return list.map((item) => Meal.fromFilterJson(item as Map<String, dynamic>)).toList();
  }

  Future<Meal> fetchMealById(String id) async {
    final uri = Uri.parse('$baseUrl/lookup.php').replace(queryParameters: {'i': id});
    final response = await http.get(uri);
    if (response.statusCode != 200) throw Exception('Failed to load recipe');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>?;
    if (list == null || list.isEmpty) throw Exception('Recipe not found');
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }

  Future<List<Meal>> searchMeals(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse('$baseUrl/search.php').replace(queryParameters: {'s': query.trim()});
    final response = await http.get(uri);
    if (response.statusCode != 200) throw Exception('Search failed');
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];
    return list.map((item) => Meal.fromJson(item as Map<String, dynamic>)).toList();
  }
}
