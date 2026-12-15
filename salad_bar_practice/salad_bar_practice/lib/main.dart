import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SaladApp());
}


// ---------------------------------------------------------------------------
// The app itself: sets the theme and says which screen shows first.
// ---------------------------------------------------------------------------
class SaladApp extends StatelessWidget {
  const SaladApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Salad Bar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const MenuScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// Model: describes ONE item on the menu.
// Later, this same shape will match a Firestore document.
// ---------------------------------------------------------------------------
class FoodItem {
  final String name;
  final String description;
  final double price;
  final String category;
  final bool isAvailable;
  final bool isPopular;

  const FoodItem({
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.isAvailable = true,
    this.isPopular = false,
  });
}

// Fake data for practice. Later this comes from Firebase.
const List<FoodItem> fakeMenu = [
  FoodItem(
    name: 'Build-Your-Own Salad',
    description: 'Pick your greens, then add as many toppings as you like.',
    price: 11.50,
    category: 'Salads',
    isPopular: true,
  ),
  FoodItem(
    name: 'Grilled Chicken',
    description: 'Add-on protein, sliced and seasoned.',
    price: 3.00,
    category: 'Proteins',
  ),
  FoodItem(
    name: 'Salmon',
    description: 'Add-on protein, baked with lemon.',
    price: 5.00,
    category: 'Proteins',
  ),
  FoodItem(
    name: 'Tofu',
    description: 'Add-on protein, crispy and plant-based.',
    price: 2.00,
    category: 'Proteins',
    isAvailable: false, // shows how a sold-out item looks
  ),
  FoodItem(
    name: 'Berry Blast',
    description: 'Strawberry, blueberry, banana, and oat milk.',
    price: 7.00,
    category: 'Smoothies',
  ),
  FoodItem(
    name: 'Green Machine',
    description: 'Spinach, pineapple, apple, and ginger.',
    price: 7.50,
    category: 'Smoothies',
  ),
  FoodItem(
    name: 'Mango Sunrise',
    description: 'Mango, orange juice, and yogurt.',
    price: 7.00,
    category: 'Smoothies',
    isAvailable: false,
    isPopular: true, // shows how a sold-out item looks
  ),
  FoodItem(
    name: 'Lemonade',
    description: 'Fresh squeezed.',
    price: 3.50,
    category: 'Drinks',
  ),
  FoodItem(
    name: 'Iced Tea',
    description: 'Unsweetened black tea.',
    price: 3.00,
    category: 'Drinks',
  ),
  FoodItem(
    name: 'Chips',
    description: 'House-made potato chips.',
    price: 2.50,
    category: 'Sides',
  ),
  FoodItem(
    name: 'Fruit Cup',
    description: 'Seasonal fruit, cut fresh daily.',
    price: 4.00,
    category: 'Sides',
  ),
];

// ---------------------------------------------------------------------------
// Screen 1: the menu list with category filter chips.
// It is a StatefulWidget because the selected category can change.
// ---------------------------------------------------------------------------
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const List<String> categories = [
    'All',
    'Salads',
    'Proteins',
    'Smoothies',
    'Drinks',
    'Sides',
  ];

  String selected = 'All';

  @override
  Widget build(BuildContext context) {
    // Keep only the items that match the chosen chip.
    final List<FoodItem> items = selected == 'All'
        ? fakeMenu
        : fakeMenu.where((item) => item.category == selected).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      body: Column(
        children: [
          // Row of filter chips that scrolls sideways on small screens.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                for (final category in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: selected == category,
                      // setState tells Flutter to redraw with the new value.
                      onSelected: (_) => setState(() => selected = category),
                    ),
                  ),
              ],
            ),
          ),
          // The list takes all remaining space.
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return FoodItemCard(item: items[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One row in the list.
// ---------------------------------------------------------------------------
class FoodItemCard extends StatelessWidget {
  final FoodItem item;

  const FoodItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final bool soldOut = !item.isAvailable;

    return Card(
      child: ListTile(
        title: Row(
          children:[
            Text(item.name,
            style: TextStyle(fontWeight: FontWeight.w600,
            color: soldOut ? Colors.grey : null,
            ),
            ),
            SizedBox(width: 6),
            if(item.isPopular && !soldOut) const Icon(Icons.star, size:16, color: Colors.amber),
          ],
        ),
          
        subtitle: Text(item.description),
        // The backslash before $ prints a real dollar sign.
        trailing: Text(
          soldOut ? 'Sold out' : '\$${item.price.toStringAsFixed(2)}',
        ),
        // Tapping opens the detail screen.
        onTap: soldOut ? null : () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FoodItemScreen(item: item),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Screen 2: details for a single item.
// ---------------------------------------------------------------------------
class FoodItemScreen extends StatelessWidget {
  final FoodItem item;

  const FoodItemScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(item.category)),
            const SizedBox(height: 16),
            Text(item.name, style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              item.isAvailable
                  ? '\$${item.price.toStringAsFixed(2)}'
                  : 'Currently sold out',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(item.description, style: textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
