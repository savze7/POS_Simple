import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Beef';
  final List<String> _categories = ['Beef', 'Chicken', 'Pork'];
  late Future<List<Meal>> _mealsFuture;

  @override
  void initState() {
    super.initState();
    _fetchMeals();
  }

  void _fetchMeals() {
    setState(() {
      _mealsFuture = ApiService.getMealsByCategory(_selectedCategory);
    });
  }

  int _getCartQuantity(String id) {
    final qtyBox = Hive.box<int>('cartQuantities');
    return qtyBox.get(id, defaultValue: 0) ?? 0;
  }

  void _addToCart(Meal meal) {
    final mealsBox = Hive.box<Meal>('cartMeals');
    final qtyBox = Hive.box<int>('cartQuantities');

    final currentQty = qtyBox.get(meal.idMeal, defaultValue: 0) ?? 0;

    if (currentQty == 0) {
      mealsBox.put(meal.idMeal, meal);
    }
    qtyBox.put(meal.idMeal, currentQty + 1);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${meal.strMeal} ditambahkan ke keranjang!'),
        duration: const Duration(seconds: 1),
        backgroundColor: Colors.green,
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.person, color: Colors.orange),
              const SizedBox(width: 8),
              Text(
                'Welcome, ${widget.username}!',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = category == _selectedCategory;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      _selectedCategory = category;
                      _fetchMeals();
                    }
                  },
                  selectedColor: Colors.orange[200],
                ),
              );
            },
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Meal>>(
            future: _mealsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final meals = snapshot.data ?? [];
              if (meals.isEmpty) {
                return const Center(child: Text('No meals found.'));
              }
              return ListView.builder(
                itemCount: meals.length,
                itemBuilder: (context, index) {
                  final meal = meals[index];
                  // strCountry is not available in the filter API list,
                  // we only have strMeal and strMealThumb.
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: Image.network(
                        meal.strMealThumb,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                      title: Text(meal.strMeal, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            meal.formattedPrice,
                            style: TextStyle(
                              color: Colors.orange[800],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_getCartQuantity(meal.idMeal) > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Di keranjang: ${_getCartQuantity(meal.idMeal)}x',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_shopping_cart, color: Colors.orange),
                        onPressed: () => _addToCart(meal),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(mealId: meal.idMeal),
                          ),
                        ).then((_) => setState(() {}));
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
