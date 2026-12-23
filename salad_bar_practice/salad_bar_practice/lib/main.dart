//import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';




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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
                  initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/menu': (context) => const MenuScreen(),
        '/kitchen': (context) => const StaffAuthGate(),
      },


    );
  }
}
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F4),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      Image.network(
                        'https://images.unsplash.com/photo-1723476684266-012f2c163667?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D',
                        height: 320,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        height: 320,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.72),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4C7C38),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'FRESH • LOCAL • MADE TO ORDER',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Welcome to Loose Leaf Salad Bar',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Crisp greens, warm proteins, and blended fruit smoothies crafted fresh when you order.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _HighlightTile(
                        icon: Icons.eco,
                        title: 'Farm-Fresh Greens',
                        subtitle: '20+ toppings & house dressings',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _HighlightTile(
                        icon: Icons.timer_outlined,
                        title: 'Fast Pickup',
                        subtitle: 'Live order tracking to your phone',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF3E6B2C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/menu');
                    },
                    icon: const Icon(Icons.restaurant_menu),
                    label: const Text(
                      'Explore Menu & Order',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                child: TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/kitchen'),
                icon: Icon(Icons.lock_outline, size: 16, color: Colors.grey.shade600),
                label: Text(
                'Staff Portal',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ),
          ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HighlightTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _HighlightTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE8F1E3),
            child: Icon(icon, color: const Color(0xFF3E6B2C)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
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
  final String imageUrl;

  const FoodItem({
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.isAvailable = true,
    this.isPopular = false,
    this.imageUrl = '',
  });

  String get displayImage {
    if (imageUrl.isNotEmpty) return imageUrl;
    final lower = name.toLowerCase();
    if (lower.contains('salad')) {
      return 'https://images.unsplash.com/photo-1630492854177-6a16cf89850a?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('chicken')) {
      return 'https://images.unsplash.com/photo-1668838195568-6a336797587f?q=80&w=1030&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('salmon')) {
      return 'https://images.unsplash.com/photo-1565299647508-7c3b8ec04837?q=80&w=780&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('tofu')) {
      return 'https://images.unsplash.com/photo-1722635940350-d1b2e5129379?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('berry')) {
      return 'https://images.unsplash.com/photo-1575159249868-df58bf5e09ec?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('mango')) {
      return 'https://images.unsplash.com/photo-1575159240102-4331f59433ac?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('green')) {
      return 'https://images.unsplash.com/photo-1741880102845-f3dfdab2feed?q=80&w=764&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('lemonade') || lower.contains('tea')) {
      return 'https://images.unsplash.com/photo-1616912795911-f77c4ae9ef8e?q=80&w=735&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('fruit')) {
      return 'https://images.unsplash.com/photo-1753361722265-1c2a0ec80250?q=80&w=870&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    } else if (lower.contains('chips')) {
      return 'https://plus.unsplash.com/premium_photo-1725878603486-ae76d0b68abe?q=80&w=1074&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
    }
    return 'https://images.unsplash.com/vector-1776218409411-67d3b7101555?q=80&w=880&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D';
  }

  factory FoodItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FoodItem(
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      category: data['category'] ?? '',
      isAvailable: data['isAvailable'] ?? true,
      isPopular: data['isPopular'] ?? false,
      imageUrl: (data['imageUrl'] ?? '').toString().trim(),
    );
  }

}

// Fake data for practice. Later this comes from Firebase.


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
    'Smoothies',
    'Drinks',
    'Sides',
  ];

  String selected = 'All';
    final List<FoodItem> cart = [];
      String? activeOrderId;


  double get _cartTotal =>
      cart.fold(0, (sum, item) => sum + item.price);

  void _addToCart(FoodItem item) {
    setState(() {
      cart.add(item);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${item.name} to cart'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

   void _openCartSheet() {
    final nameController = TextEditingController();
    final notesController = TextEditingController();
    String? validationError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Your Order (${cart.length} items)',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (cart.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: Text('Your cart is empty.')),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: cart.length,
                          itemBuilder: (context, index) {
                            final item = cart[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(item.name),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('\$${item.price.toStringAsFixed(2)}'),
                                  IconButton(
                                    icon:
                                        const Icon(Icons.remove_circle_outline),
                                    onPressed: () {
                                      setState(() => cart.removeAt(index));
                                      setModalState(() {});
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    const Divider(),
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Name for Pickup *',
                        hintText: 'e.g. Jordan',
                        errorText: validationError,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Pickup Notes (Optional)',
                        hintText: 'e.g. Dressing on the side, extra fork',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('\$${_cartTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: cart.isEmpty
                          ? null
                          : () async {
                              final customerName = nameController.text.trim();
                              if (customerName.isEmpty) {
                                setModalState(() {
                                  validationError = 'Please enter your name';
                                });
                                return;
                              }

                              final orderItems = cart
                                  .map((i) => {'name': i.name, 'price': i.price})
                                  .toList();
                              final total = _cartTotal;
                              final notes = notesController.text.trim();

                              final docRef = await FirebaseFirestore.instance
                                  .collection('orders')
                                  .add({
                                'customerName': customerName,
                                'notes': notes,
                                'items': orderItems,
                                'total': total,
                                'status': 'pending',
                                'createdAt': FieldValue.serverTimestamp(),
                              });

                              setState(() {
                                cart.clear();
                                activeOrderId = docRef.id;
                              });
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                              if (mounted) {
                                Navigator.push(
                                  this.context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CustomerOrderStatusScreen(
                                      orderId: docRef.id,
                                    ),
                                  ),
                                );
                              }
                            },
                      child: const Text('Place Order'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

      void _openSaladBuilder(FoodItem baseItem, List<FoodItem> proteinItems) {
    final greens = ['Romaine', 'Spring Mix', 'Spinach', 'Kale'];
    final toppings = [
      'Cherry Tomatoes',
      'Cucumber',
      'Red Onion',
      'Avocado',
      'Turkey',
      'Blue Cheese',
      'Feta Cheese',
      'Croutons',
      'Sunflower Seeds',
      'Eggs',
      'Bacon Bits',
    ];
    final Map<String, double> premiumUpcharges = {
      'Avocado': 1.75,
      'Turkey': 2.50,
      'Blue Cheese': 1.00,
    };
    final dressings = ['Ranch', 'Balsamic', 'Caesar', 'Lemon Herb'];

    String selectedGreen = greens.first;
    final Set<FoodItem> selectedProteins = {};
    final Set<String> selectedToppings = {};
    String selectedDressing = dressings.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final double proteinCost = selectedProteins.fold(
              0.0,
              (sum, protein) => sum + protein.price,
            );
            final double toppingCost = selectedToppings.fold(
              0.0,
              (sum, topping) => sum + (premiumUpcharges[topping] ?? 0.0),
            );
            final double finalPrice =
                baseItem.price + proteinCost + toppingCost;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Customize ${baseItem.name}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    const Text('1. Base Greens',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: greens.map((green) {
                        return ChoiceChip(
                          label: Text(green),
                          selected: selectedGreen == green,
                          onSelected: (_) {
                            setModalState(() => selectedGreen = green);
                          },
                        );
                      }).toList(),
                    ),
                    if (proteinItems.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text('2. Add Protein (Optional)',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: proteinItems.map((protein) {
                          final isPicked = selectedProteins.contains(protein);
                          return FilterChip(
                            label: Text(
                              '${protein.name} (+\$${protein.price.toStringAsFixed(2)})',
                            ),
                            selected: isPicked,
                            onSelected: (checked) {
                              setModalState(() {
                                if (checked) {
                                  selectedProteins.add(protein);
                                } else {
                                  selectedProteins.remove(protein);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text('3. Toppings',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: toppings.map((topping) {
                        final isPicked = selectedToppings.contains(topping);
                        final upcharge = premiumUpcharges[topping];
                        final chipLabel = upcharge == null
                            ? topping
                            : '$topping (+\$${upcharge.toStringAsFixed(2)})';

                        return FilterChip(
                          label: Text(chipLabel),
                          selected: isPicked,
                          onSelected: (checked) {
                            setModalState(() {
                              if (checked) {
                                selectedToppings.add(topping);
                              } else {
                                selectedToppings.remove(topping);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text('4. Dressing',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: dressings.map((dressing) {
                        return ChoiceChip(
                          label: Text(dressing),
                          selected: selectedDressing == dressing,
                          onSelected: (_) {
                            setModalState(() => selectedDressing = dressing);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        final parts = <String>[
                          selectedGreen,
                          if (selectedProteins.isNotEmpty)
                            selectedProteins.map((p) => p.name).join(', '),
                          if (selectedToppings.isNotEmpty)
                            selectedToppings.join(', '),
                          selectedDressing,
                        ];
                        final customItem = FoodItem(
                          name: '${baseItem.name} (${parts.join(' • ')})',
                          description: baseItem.description,
                          price: finalPrice,
                          category: baseItem.category,
                          isAvailable: baseItem.isAvailable,
                          isPopular: baseItem.isPopular,
                          imageUrl: baseItem.imageUrl,
                        );
                        Navigator.pop(sheetContext);
                        _addToCart(customItem);
                      },
                      child: Text(
                        'Add Custom Salad • \$${finalPrice.toStringAsFixed(2)}',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }




    @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('menu_items').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Something went wrong loading the menu.')),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

                       final allDocs = snapshot.data!.docs
            .map((doc) => FoodItem.fromFirestore(doc))
            .toList();

        // Pull proteins out so they become add-ons inside the salad customizer
        final proteinItems = allDocs
            .where((item) =>
                item.category.trim().toLowerCase() == 'proteins' &&
                item.isAvailable)
            .toList();

        // Keep only Salads, Smoothies, Drinks, and Sides on the main menu
        const categoryOrder = {
          'salads': 0,
          'smoothies': 1,
          'drinks': 2,
          'sides': 3,
        };

        final menuItems = allDocs
            .where((item) => categoryOrder
                .containsKey(item.category.trim().toLowerCase()))
            .toList()
          ..sort((a, b) {
            final rankA =
                categoryOrder[a.category.trim().toLowerCase()] ?? 99;
            final rankB =
                categoryOrder[b.category.trim().toLowerCase()] ?? 99;
            return rankA.compareTo(rankB);
          });

        final List<FoodItem> items = selected == 'All'
            ? menuItems
            : menuItems
                .where((item) =>
                    item.category.trim().toLowerCase() ==
                    selected.trim().toLowerCase())
                .toList();

        return Scaffold(
                        appBar: AppBar(
            title: const Text('Menu'),
            actions: [
              if (activeOrderId != null)
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CustomerOrderStatusScreen(
                          orderId: activeOrderId!,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.track_changes),
                  label: const Text('My Order'),
                ),
            ],
          ),


                bottomNavigationBar: cart.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: FilledButton.icon(
                      onPressed: _openCartSheet,
                      icon: const Icon(Icons.shopping_bag),
                      label: Text(
                        'View Cart (${cart.length}) • \$${_cartTotal.toStringAsFixed(2)}',
                      ),
                    ),
                  ),
                ),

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
                    final item = items[index];
                    return FoodItemCard(
                      item: item,
                      onAdd: () {
                        if (item.name.toLowerCase().contains('build-your-own')) {
                          _openSaladBuilder(item, proteinItems);
                        } else {
                          _addToCart(item);
                        }
                      },
                    );
                  },


            ),
          ),
        ],
      ),
      );
  });
  }
}


// ---------------------------------------------------------------------------
// One row in the list.
// ---------------------------------------------------------------------------
class FoodItemCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onAdd;

  const FoodItemCard({super.key, required this.item, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final bool soldOut = !item.isAvailable;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: soldOut
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FoodItemScreen(
                      item: item,
                      onAdd: onAdd,
                    ),
                  ),
                );
              },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: ColorFiltered(
                  colorFilter: soldOut
                      ? const ColorFilter.mode(
                          Colors.grey, BlendMode.saturation)
                      : const ColorFilter.mode(
                          Colors.transparent, BlendMode.multiply),
                  child: Image.network(
                    item.displayImage,
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: soldOut ? Colors.grey : Colors.black87,
                            ),
                          ),
                        ),
                        if (item.isPopular && !soldOut) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.star_rounded,
                              size: 18, color: Colors.amber),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          soldOut
                              ? 'Sold out'
                              : '\$${item.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: soldOut
                                ? Colors.grey
                                : const Color(0xFF3E6B2C),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: soldOut ? null : onAdd,
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(
                            item.name.toLowerCase().contains('build-your-own')
                                ? 'Customize'
                                : 'Add',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FoodItemScreen extends StatelessWidget {
  final FoodItem item;
  final VoidCallback onAdd;

  const FoodItemScreen({super.key, required this.item, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isCustomSalad =
        item.name.toLowerCase().contains('build-your-own');

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F4),
      appBar: AppBar(title: Text(item.name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.network(
            item.displayImage,
            height: 260,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text(item.category),
                    backgroundColor: const Color(0xFFE8F1E3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(item.name, style: textTheme.headlineSmall),
                      ),
                      Text(
                        item.isAvailable
                            ? '\$${item.price.toStringAsFixed(2)}'
                            : 'Sold out',
                        style: textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF3E6B2C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(item.description, style: textTheme.bodyLarge),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF3E6B2C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: item.isAvailable
                          ? () {
                              Navigator.pop(context);
                              onAdd();
                            }
                          : null,
                      icon: Icon(
                        isCustomSalad ? Icons.tune : Icons.add_shopping_cart,
                      ),
                      label: Text(
                        !item.isAvailable
                            ? 'Sold Out'
                            : isCustomSalad
                                ? 'Customize & Add to Cart • \$${item.price.toStringAsFixed(2)}'
                                : 'Add to Cart • \$${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomerOrderStatusScreen extends StatelessWidget {
  final String orderId;

  const CustomerOrderStatusScreen({super.key, required this.orderId});

  int _stepIndex(String status) {
    switch (status) {
      case 'pending':
        return 0;
      case 'preparing':
        return 1;
      case 'ready':
        return 2;
      case 'completed':
        return 3;
      default:
        return 0;
    }
  }

  String _headline(String status) {
    switch (status) {
      case 'pending':
        return 'Order received';
      case 'preparing':
        return 'Kitchen is making your food';
      case 'ready':
        return 'Ready for pickup!';
      case 'completed':
        return 'Order picked up';
      default:
        return 'Checking order status...';
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = ['Received', 'Preparing', 'Ready', 'Completed'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${orderId.substring(0, 6).toUpperCase()}'),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load your order.'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final customerName = (data['customerName'] ?? '').toString();
          final notes = (data['notes'] ?? '').toString();
          final status = (data['status'] ?? 'pending').toString();
          final currentStep = _stepIndex(status);
          final total = (data['total'] is num)
              ? (data['total'] as num).toDouble()
              : 0.0;
          final rawItems = (data['items'] as List<dynamic>?) ?? [];
          

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _headline(status),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (customerName.isNotEmpty) ...[
  const SizedBox(height: 4),
  Text(
    'Pickup for $customerName',
    style: TextStyle(
      fontSize: 16,
      color: Colors.grey.shade700,
      fontWeight: FontWeight.w500,
    ),
  ),
],
if (notes.isNotEmpty) ...[
  const SizedBox(height: 4),
  Text(
    'Note: $notes',
    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
  ),
],

                const SizedBox(height: 16),
                Row(
                  children: List.generate(steps.length, (index) {
                    final done = index <= currentStep;
                    return Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            color: done ? Colors.green : Colors.grey.shade300,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            steps[index],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  done ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                const Divider(height: 32),
                Text(
                  'Your Items',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: rawItems.map((entry) {
                      final item = entry as Map<String, dynamic>;
                      final name = (item['name'] ?? '').toString();
                      final price = (item['price'] is num)
                          ? (item['price'] as num).toDouble()
                          : 0.0;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(name),
                        trailing: Text('\$${price.toStringAsFixed(2)}'),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
class StaffAuthGate extends StatelessWidget {
  const StaffAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const KitchenOrdersScreen();
        }
        return const StaffLoginScreen();
      },
    );
  }
}

class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = e.message ?? 'Sign-in failed.';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staff Sign In')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Kitchen & Stock Access',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Staff Email',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  onSubmitted: (_) => _signIn(),
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loading ? null : _signIn,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign In'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class KitchenOrdersScreen extends StatefulWidget {
  const KitchenOrdersScreen({super.key});

  @override
  State<KitchenOrdersScreen> createState() => _KitchenOrdersScreenState();
}

class _KitchenOrdersScreenState extends State<KitchenOrdersScreen> {
  String selectedFilter = 'Active';

  String? _nextStatus(String status) {
    switch (status) {
      case 'pending':
        return 'preparing';
      case 'preparing':
        return 'ready';
      case 'ready':
        return 'completed';
      default:
        return null;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
    void _showItemEditor({DocumentSnapshot? existingDoc}) {
    final data = existingDoc?.data() as Map<String, dynamic>?;
    final nameController =
        TextEditingController(text: (data?['name'] ?? '').toString());
    final descController =
        TextEditingController(text: (data?['description'] ?? '').toString());
    final priceController = TextEditingController(
      text: data?['price'] != null ? data!['price'].toString() : '',
    );
    final imageController =
        TextEditingController(text: (data?['imageUrl'] ?? '').toString());

    const categories = ['Salads', 'Proteins', 'Smoothies', 'Drinks', 'Sides'];
    String selectedCategory = (data?['category'] ?? 'Salads').toString();
    if (!categories.contains(selectedCategory)) {
      selectedCategory = 'Salads';
    }
    bool isPopular = data?['isPopular'] ?? false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existingDoc == null ? 'Add Menu Item' : 'Edit Item'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Item Name *'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descController,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: priceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'Price (e.g. 9.50) *'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: imageController,
                      decoration: const InputDecoration(
                        labelText: 'Direct Photo URL (Optional)',
                        hintText: 'https://unsplash.com...',
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Popular Item (Star Badge)'),
                      value: isPopular,
                      onChanged: (val) =>
                          setDialogState(() => isPopular = val),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final price = double.tryParse(priceController.text.trim());
                    if (name.isEmpty || price == null || price <= 0) return;

                    final payload = {
                      'name': name,
                      'description': descController.text.trim(),
                      'price': price,
                      'category': selectedCategory,
                      'imageUrl': imageController.text.trim(),
                      'isPopular': isPopular,
                      'isAvailable': data?['isAvailable'] ?? true,
                    };

                    if (existingDoc == null) {
                      await FirebaseFirestore.instance
                          .collection('menu_items')
                          .add(payload);
                    } else {
                      await FirebaseFirestore.instance
                          .collection('menu_items')
                          .doc(existingDoc.id)
                          .update(payload);
                    }

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Restaurant Kitchen'), actions: [
         IconButton(
           icon: const Icon(Icons.logout),
           tooltip: 'Sign Out',
           onPressed: () => FirebaseAuth.instance.signOut(),
         ),
       ],

          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.receipt_long), text: 'Orders'),
              Tab(icon: Icon(Icons.inventory_2), text: 'Menu Stock'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: Row(
                    children: ['Active', 'Completed'].map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: selectedFilter == filter,
                          onSelected: (_) {
                            setState(() => selectedFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('orders')
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                            child: Text('Could not load orders.'));
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final docs = snapshot.data!.docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final status = (data['status'] ?? 'pending').toString();
                        return selectedFilter == 'Active'
                            ? status != 'completed'
                            : status == 'completed';
                      }).toList();

                      if (docs.isEmpty) {
                        return Center(
                          child: Text(
                              'No ${selectedFilter.toLowerCase()} orders.'),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final status =
                              (data['status'] ?? 'pending').toString();
                          final total = (data['total'] is num)
                              ? (data['total'] as num).toDouble()
                              : 0.0;
                          final rawItems =
                              (data['items'] as List<dynamic>?) ?? [];
                          final next = _nextStatus(status);
                          final customerName = (data['customerName'] ?? 'Guest').toString();
                          final notes = (data['notes'] ?? '').toString();


                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                                                  child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Order #${doc.id.substring(0, 6).toUpperCase()} • $customerName',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    status.toUpperCase(),
                                    style:
                                        const TextStyle(color: Colors.white),
                                  ),
                                  backgroundColor: _statusColor(status),
                                ),
                              ],
                            ),
                            if (notes.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border:
                                      Border.all(color: Colors.amber.shade200),
                                ),
                                child: Text(
                                  'Note: $notes',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            ...rawItems.map((entry) {
                                    final item = entry as Map<String, dynamic>;
                                    final name = (item['name'] ?? '').toString();
                                    final price = (item['price'] is num)
                                        ? (item['price'] as num).toDouble()
                                        : 0.0;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 2),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(child: Text('• $name')),
                                          Text('\$${price.toStringAsFixed(2)}'),
                                        ],
                                      ),
                                    );
                                  }),
                                  const Divider(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Total: \$${total.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      if (next != null)
                                        FilledButton(
                                          onPressed: () {
                                            FirebaseFirestore.instance
                                                .collection('orders')
                                                .doc(doc.id)
                                                .update({'status': next});
                                          },
                                          child:
                                              Text('Mark ${next.toUpperCase()}'),
                                        ),
                                    ],
                                  ),
                                  if (notes.isNotEmpty) ...[
                                   const SizedBox(height: 4),
                                  Text(
                                  'Note: $notes',
                                 style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                               ),
                              ],
                             ],
                              ), 
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _showItemEditor(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add New Menu Item'),
                    ),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('menu_items')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final docs = snapshot.data!.docs;
                      return ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final name = (data['name'] ?? '').toString();
                          final category = (data['category'] ?? '').toString();
                          final price = (data['price'] is num)
                              ? (data['price'] as num).toDouble()
                              : 0.0;
                          final isAvailable = data['isAvailable'] ?? true;

                          return ListTile(
                            title: Text('$name (\$${price.toStringAsFixed(2)})'),
                            subtitle: Text(
                              isAvailable
                                  ? '$category • In stock'
                                  : '$category • Sold out',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  tooltip: 'Edit Item',
                                  onPressed: () =>
                                      _showItemEditor(existingDoc: doc),
                                ),
                                Switch(
                                  value: isAvailable,
                                  onChanged: (value) {
                                    FirebaseFirestore.instance
                                        .collection('menu_items')
                                        .doc(doc.id)
                                        .update({'isAvailable': value});
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
      ),
    ),
    );
  }
}
