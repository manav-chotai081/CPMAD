import 'package:flutter/material.dart';

class RecipeAppScreen extends StatelessWidget {
  const RecipeAppScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {'name': 'Breakfast', 'icon': Icons.free_breakfast, 'color': Colors.amber},
    {'name': 'Lunch', 'icon': Icons.lunch_dining, 'color': Colors.orange},
    {'name': 'Desserts', 'icon': Icons.cake, 'color': Colors.pink},
    {'name': 'Beverages', 'icon': Icons.local_cafe, 'color': Colors.brown},
  ];

  final List<Map<String, String>> recipes = const [
    {
      'title': 'Paneer Butter Masala',
      'prepTime': '30 mins',
      'difficulty': 'Easy',
      'calories': '350 kcal',
    },
    {
      'title': 'Classic Italian Pasta',
      'prepTime': '20 mins',
      'difficulty': 'Medium',
      'calories': '420 kcal',
    },
    {
      'title': 'Avocado Toast & Poached Egg',
      'prepTime': '15 mins',
      'difficulty': 'Easy',
      'calories': '280 kcal',
    },
    {
      'title': 'Chocolate Lava Cake',
      'prepTime': '40 mins',
      'difficulty': 'Hard',
      'calories': '510 kcal',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 1. Collapsing Cooking Header
          SliverAppBar(
            expandedHeight: 200.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Chef Recipe Book', style: TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepOrange, Colors.orangeAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.restaurant_menu, size: 80, color: Colors.white24),
                ),
              ),
            ),
          ),

          // 2. Featured Recipe Stack Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Recipe of the Day', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Card(
                    key: const Key('featuredRecipeCard'),
                    elevation: 4,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Stack(
                      children: [
                        Container(
                          height: 150,
                          color: Colors.deepOrange.shade900,
                          child: const Center(
                            child: Icon(Icons.soup_kitchen, size: 80, color: Colors.white24),
                          ),
                        ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, Colors.black.withAlpha(210)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.deepOrange,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('CHEF CHOICE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const Positioned(
                          bottom: 12,
                          left: 12,
                          right: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Creamy Garlic Butter Mushroom Risotto',
                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                              ),
                              Text('Rich arborio rice cooked with parmesan and herbs', style: TextStyle(color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Category Header
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: Text('Recipe Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),

          // 4. Categories Grid
          SliverPadding(
            padding: const EdgeInsets.all(12.0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.2,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final cat = categories[index];
                  return Card(
                    color: (cat['color'] as Color).withAlpha(25),
                    elevation: 1,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(cat['icon'] as IconData, color: cat['color'] as Color),
                          const SizedBox(width: 8),
                          Text(
                            cat['name'] as String,
                            style: TextStyle(fontWeight: FontWeight.bold, color: cat['color'] as Color),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: categories.length,
              ),
            ),
          ),

          // 5. Popular Recipes Header
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              child: Text('Trending Recipes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),

          // 6. Recipe List using SliverList
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final recipe = recipes[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepOrange.shade100,
                      child: const Icon(Icons.dinner_dining, color: Colors.deepOrange),
                    ),
                    title: Text(recipe['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${recipe['prepTime']} • ${recipe['calories']}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Text(
                        recipe['difficulty']!,
                        style: const TextStyle(fontSize: 12, color: Colors.deepOrange, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
              childCount: recipes.length,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}

