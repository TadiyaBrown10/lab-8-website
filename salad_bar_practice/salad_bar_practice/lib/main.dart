//import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';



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
        '/': (context) => const MenuScreen(),
        '/kitchen': (context) => const KitchenOrdersScreen(),
      },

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

  factory FoodItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FoodItem(
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      category: data['category'] ?? '',
      isAvailable: data['isAvailable'] ?? true,
      isPopular: data['isPopular'] ?? false,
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
    'Proteins',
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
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
                      constraints: const BoxConstraints(maxHeight: 280),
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
                                  icon: const Icon(Icons.remove_circle_outline),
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
                            final orderItems = cart
                                .map((i) => {'name': i.name, 'price': i.price})
                                .toList();
                            final total = _cartTotal;

                           final docRef = await FirebaseFirestore.instance
                                .collection('orders')
                                .add({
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
            );
          },
        );
      },
    );
  }
    void _openSaladBuilder(FoodItem baseItem) {
    final greens = ['Romaine', 'Spring Mix', 'Spinach', 'Kale'];
    final toppings = [
      'Cherry Tomatoes',
      'Cucumber',
      'Red Onion',
      'Avocado',
      'Feta Cheese',
      'Croutons',
      'Sunflower Seeds',
      'Olives',
      'Bell Peppers',
      'Carrots',
      'Corn',
      'Chickpeas',
      'Eggs',
      'Bacon Bits',
      'Ham',
      'Turkey',
      'Cranberries',
      'Strawberries',
      'Grapes',
      'Pineapple',
      'Pears',
      'Cheddar Cheese',
      'Blue Cheese',
      'Parmesan Cheese',
    ];
    final Map<String, double> premiumUpcharges = {
      'Avocado': 1.50,
      'Grilled Chicken': 2.00,
      'Salmon': 3.00,
      'Shrimp': 3.50,
    };
    final dressings = ['Ranch', 'Balsamic', 'Caesar', 'Lemon Herb'];

    String selectedGreen = greens.first;
    final Set<String> selectedToppings = {};
    String selectedDressing = dressings.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                    const Text('Base Greens',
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
                    const SizedBox(height: 16),
                    const Text('Toppings',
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
                    const Text('Dressing',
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
                        final toppingText = selectedToppings.isEmpty
                            ? 'no toppings'
                            : selectedToppings.join(', ');
                        final customItem = FoodItem(
                          name:
                              '${baseItem.name} ($selectedGreen, $toppingText, $selectedDressing)',
                          description: baseItem.description,
                          price: baseItem.price,
                          category: baseItem.category,
                          isAvailable: baseItem.isAvailable,
                          isPopular: baseItem.isPopular,
                        );
                        Navigator.pop(sheetContext);
                        _addToCart(customItem);
                      },
                      child: Text(
                        'Add Custom Salad • \$${baseItem.price.toStringAsFixed(2)}',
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

                final allItems = snapshot.data!.docs
            .map((doc) => FoodItem.fromFirestore(doc))
            .toList();

        // Keep only the items that match the chosen chip.
                // Keep only the items that match the chosen chip (ignoring case/spaces).
        final List<FoodItem> items = selected == 'All'
            ? allItems
            : allItems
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
                          _openSaladBuilder(item);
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
               trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              soldOut ? 'Sold out' : '\$${item.price.toStringAsFixed(2)}',
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.add_circle),
              onPressed: soldOut ? null : onAdd,
              tooltip: 'Add to cart',
            ),
          ],
        ),

        // Tapping opens the detail screen.
        onTap: soldOut ? null : () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FoodItemScreen(item: item, onAdd: onAdd),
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
  final VoidCallback onAdd;

  const FoodItemScreen({super.key, required this.item, required this.onAdd});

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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Restaurant Kitchen'),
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

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Order #${doc.id.substring(0, 6).toUpperCase()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Chip(
                                        label: Text(
                                          status.toUpperCase(),
                                          style: const TextStyle(
                                              color: Colors.white),
                                        ),
                                        backgroundColor: _statusColor(status),
                                      ),
                                    ],
                                  ),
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
            StreamBuilder<QuerySnapshot>(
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
                    final isAvailable = data['isAvailable'] ?? true;

                    return SwitchListTile(
                      title: Text(name),
                      subtitle: Text(
                        isAvailable ? '$category • In stock' : '$category • Sold out',
                      ),
                      value: isAvailable,
                      onChanged: (value) {
                        FirebaseFirestore.instance
                            .collection('menu_items')
                            .doc(doc.id)
                            .update({'isAvailable': value});
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
