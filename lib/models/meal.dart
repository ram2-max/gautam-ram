class Meal {
  final String id;
  final String name;
  final String thumb;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String youtube;

  const Meal({
    required this.id,
    required this.name,
    required this.thumb,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    required this.youtube,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    for (int i = 1; i <= 20; i++) {
      final name = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (name != null && name.toString().trim().isNotEmpty) {
        ingredients.add('${measure?.toString().trim() ?? ''} ${name.toString().trim()}'.trim());
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? 'Unknown meal',
      thumb: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? 'No instructions available.',
      ingredients: ingredients,
      youtube: json['strYoutube']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strMealThumb': thumb,
        'strCategory': category,
        'strArea': area,
        'strInstructions': instructions,
        'strYoutube': youtube,
      };

  static Meal fromFilterJson(Map<String, dynamic> json) => Meal(
        id: json['idMeal']?.toString() ?? '',
        name: json['strMeal']?.toString() ?? 'Unknown meal',
        thumb: json['strMealThumb']?.toString() ?? '',
        category: '',
        area: '',
        instructions: '',
        ingredients: const [],
        youtube: '',
      );
}
