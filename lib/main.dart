
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BunkBitesApp());
}

const purple = Color(0xFF5B3A82);
const cream = Color(0xFFFFF8ED);
const orange = Color(0xFFFF914D);

class Food {
  final String name, emoji, description, shop;
  final int price;
  final bool isVeg;

  Food(
    this.name,
    this.emoji,
    this.description,
    this.price,
    this.shop,
    this.isVeg,
  );
}

class Order {
  final String id, name, phone, method, payment, location, shop, status;
  final int total;
  final DateTime date;
  final List<String> items;

  Order({
    required this.id,
    required this.name,
    required this.phone,
    required this.method,
    required this.payment,
    required this.location,
    required this.shop,
    required this.status,
    required this.total,
    required this.date,
    required this.items,
  });
}

class BunkBitesApp extends StatelessWidget {
  const BunkBitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int page = 0;
  final Map<int, int> cart = {};
  final List<Order> orders = [];

  String? selectedShop;
  String searchQuery = '';
  String foodFilter = 'All';

  String studentName = '';
  String studentPhone = '';

  final foods = [
    Food('Classic Burger', '🍔', 'Fresh and delicious', 99,
        'Sharma Canteen', false),
    Food('Cheese Pizza', '🍕', 'Loaded with cheese', 149,
        'Campus Pizza Hub', false),
    Food('Grilled Sandwich', '🥪', 'Crispy and tasty', 69,
        'Green Bites', true),
    Food('French Fries', '🍟', 'Golden crispy fries', 59,
        'Sharma Canteen', true),
    Food('Cold Coffee', '🥤', 'Chilled and refreshing', 79,
        'Brew Corner', true),
    Food('Veg Momos', '🥟', 'Steamed dumplings', 89,
        'Green Bites', true),
  ];

  int get cartCount =>
      cart.values.fold(0, (a, b) => a + b);

  int get total => cart.entries.fold(
    0,
    (sum, item) =>
        sum + foods[item.key].price * item.value,
  );

  String get currentShop => selectedShop ?? '';

  String formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  void add(int i) {
    final food = foods[i];

    if (selectedShop != null &&
        selectedShop != food.shop &&
        cart.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your cart has items from $selectedShop. '
            'Please clear your cart before ordering from ${food.shop}.',
          ),
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    setState(() {
      selectedShop = food.shop;
      cart[i] = (cart[i] ?? 0) + 1;
    });
  }

  void changeQuantity(int i, int amount) {
    setState(() {
      final quantity = (cart[i] ?? 0) + amount;

      if (quantity <= 0) {
        cart.remove(i);
      } else {
        cart[i] = quantity;
      }

      if (cart.isEmpty) {
        selectedShop = null;
      }
    });
  }

Future<void> placeOrder(Order order) async {
  try {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(order.id)
        .set({
      'id': order.id,
      'name': order.name,
      'phone': order.phone,
      'method': order.method,
      'payment': order.payment,
      'location': order.location,
      'shop': order.shop,
      'status': order.status,
      'total': order.total,
      'date': Timestamp.fromDate(order.date),
      'items': order.items,
    });

    if (!mounted) return;

    setState(() {
      orders.insert(0, order);
      studentName = order.name;
      studentPhone = order.phone;
      cart.clear();
      selectedShop = null;
      page = 3;
    });
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save order: $e')),
    );
  }
}
  

  Widget heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
        color: purple,
      ),
    ),
  );

  Widget homePage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const Text(
        'BunkBites 🍊',
        style: TextStyle(
          fontSize: 29,
          fontWeight: FontWeight.bold,
          color: purple,
        ),
      ),
      const Text('Bunk the Hunger.'),
      const SizedBox(height: 25),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: purple,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hungry between lectures?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Your campus food adventure starts here!',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 12),
            Text('🍔 🍕 🍟 🥤',
                style: TextStyle(fontSize: 30)),
          ],
        ),
      ),
      const SizedBox(height: 25),
      heading('Popular on campus 🔥'),
      ...List.generate(3, (i) => foodCard(i)),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: purple),
        onPressed: () => setState(() => page = 1),
        child: const Text('Explore All Food'),
      ),
    ],
  );

  Widget explorePage() => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('Explore Food 🍽️'),
        const Text('Find your favourite campus bites!'),
        const SizedBox(height: 18),

        TextField(
          onChanged: (value) {
            setState(() => searchQuery = value.toLowerCase());
          },
          decoration: InputDecoration(
            hintText: 'Search food or shop...',
            prefixIcon: const Icon(Icons.search, color: purple),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 15),

        Wrap(
          spacing: 8,
          children: ['All', 'Veg', 'Non-Veg'].map((filter) {
            return ChoiceChip(
              label: Text(filter),
              selected: foodFilter == filter,
              selectedColor: orange.withValues(alpha: 0.3),
              onSelected: (_) {
                setState(() => foodFilter = filter);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        ...List.generate(foods.length, (i) => i)
            .where((i) {
          final food = foods[i];

          final matchesSearch =
              food.name.toLowerCase().contains(searchQuery) ||
              food.shop.toLowerCase().contains(searchQuery);

          final matchesFilter =
              foodFilter == 'All' ||
              (foodFilter == 'Veg' && food.isVeg) ||
              (foodFilter == 'Non-Veg' && !food.isVeg);

          return matchesSearch && matchesFilter;
        }).map((i) => foodCard(i)),

        if (!foods.any((food) {
          final matchesSearch =
              food.name.toLowerCase().contains(searchQuery) ||
              food.shop.toLowerCase().contains(searchQuery);

          final matchesFilter =
              foodFilter == 'All' ||
              (foodFilter == 'Veg' && food.isVeg) ||
              (foodFilter == 'Non-Veg' && !food.isVeg);

          return matchesSearch && matchesFilter;
        }))
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('No food found.')),
          ),
      ],
    ),
  );

  Widget foodCard(int i) {
    final food = foods[i];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Text(food.emoji,
              style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: purple,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  food.shop,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  food.description,
                  style: const TextStyle(color: Colors.grey),
                ),
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: food.isVeg
                              ? Colors.green
                              : Colors.red,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: food.isVeg
                                ? Colors.green
                                : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      food.isVeg ? 'Veg' : 'Non-Veg',
                      style: TextStyle(
                        fontSize: 11,
                        color: food.isVeg
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
                Text(
                  '₹${food.price}',
                  style: const TextStyle(
                    color: orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          if ((cart[i] ?? 0) == 0)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: purple,
              ),
              onPressed: () => add(i),
              child: const Text('ADD'),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => changeQuantity(i, -1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('${cart[i]}'),
                IconButton(
                  onPressed: () => changeQuantity(i, 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget cartPage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      heading('Your Cart 🛍️'),

      if (cart.isEmpty)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(35),
            child: Column(
              children: [
                Text('🛒', style: TextStyle(fontSize: 60)),
                Text('Your cart is empty!'),
                Text('Explore food and add your favourites.'),
              ],
            ),
          ),
        )
      else ...[
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 15),
          decoration: BoxDecoration(
            color: purple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            '🏪 Your shop: $currentShop',
            style: const TextStyle(
              color: purple,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        ...cart.keys.map((i) => foodCard(i)),
        const Divider(),
        totalRow(),
        const SizedBox(height: 20),

        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: orange,
            padding: const EdgeInsets.all(16),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  foods: foods,
                  cart: Map<int, int>.from(cart),
                  total: total,
                  shop: currentShop,
                  onPlace: placeOrder,
                ),
              ),
            );
          },
          child: const Text('Proceed to Checkout'),
        ),

        TextButton(
          onPressed: () {
            setState(() {
              cart.clear();
              selectedShop = null;
            });
          },
          child: const Text('Clear Cart'),
        ),
      ],
    ],
  );

  Widget totalRow() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text(
        'Total',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        '₹$total',
        style: const TextStyle(
          fontSize: 22,
          color: purple,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );

  Widget ordersPage() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      heading('My Orders 📦'),

      if (orders.isEmpty)
        const Center(
          child: Padding(
            padding: EdgeInsets.all(35),
            child: Text(
              'No orders yet. Your orders will appear here!',
            ),
          ),
        )
      else
        ...orders.map((order) => Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: purple,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 6),

                Text('🏪 ${order.shop}'),

                const SizedBox(height: 8),

                ...order.items.map(
                  (item) => Text('• $item'),
                ),

                const Divider(),

                Text('🕒 ${formatTime(order.date)}'),
                Text('${order.method} • ${order.payment}'),
                Text('Location: ${order.location}'),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: orange.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        order.status,
                        style: const TextStyle(
                          color: purple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '₹${order.total}',
                      style: const TextStyle(
                        color: purple,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        )),
    ],
  );


Widget profilePage() => StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    final user = snapshot.data;

    return ListView(
      padding: const EdgeInsets.all(25),
      children: [
        heading('My Profile 👤'),
        const SizedBox(height: 25),

        const Center(
          child: CircleAvatar(
            radius: 42,
            backgroundColor: purple,
            child: Icon(Icons.person, color: Colors.white, size: 45),
          ),
        ),

        const SizedBox(height: 20),

        Center(
          child: Text(
            user?.email ?? user?.phoneNumber ?? 'Welcome to BunkBites!',
            style: const TextStyle(
              fontSize: 19,
              color: purple,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        const SizedBox(height: 25),

        if (user == null)
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: purple),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const StudentAuthScreen(),
                ),
              );
            },
            child: const Text('Login / Create Account'),
          )
        else
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: purple),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            child: const Text('Logout'),
          ),

        const SizedBox(height: 25),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About BunkBites',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: purple,
                  fontSize: 18,
                ),
              ),
              SizedBox(height: 8),
              Text('Your campus food companion.'),
              Text('Bunk the Hunger! 🍊'),
            ],
          ),
        ),
      ],
    );
  },
);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: page,
          children: [
            homePage(),
            explorePage(),
            cartPage(),
            ordersPage(),
            profilePage(),
          ],
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) {
          setState(() => page = i);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  final List<Food> foods;
  final Map<int, int> cart;
  final int total;
  final String shop;
  final void Function(Order) onPlace;

  const CheckoutScreen({
    super.key,
    required this.foods,
    required this.cart,
    required this.total,
    required this.shop,
    required this.onPlace,
  });

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final locationController = TextEditingController();

  String method = 'Shop Pickup';
  String payment = 'Pay at Shop';

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    locationController.dispose();
    super.dispose();
  }

  void submitOrder() {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().length != 10 ||
        (method != 'Shop Pickup' &&
            locationController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter your name, valid phone number '
            'and delivery location.',
          ),
        ),
      );
      return;
    }

    final id = DateTime.now()
        .millisecondsSinceEpoch
        .toString()
        .substring(7);

    final orderItems = widget.cart.entries.map((entry) {
      final food = widget.foods[entry.key];
      return '${food.name} x ${entry.value}';
    }).toList();

    final order = Order(
      id: id,
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
      shop: widget.shop,
      items: orderItems,
      method: method,
      payment: payment,
      location: method == 'Shop Pickup'
          ? 'Pickup at ${widget.shop}'
          : locationController.text.trim(),
      status: 'Preparing',
      total: widget.total,
      date: DateTime.now(),
    );

    widget.onPlace(order);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Order Confirmed! 🎉'),
        content: Text(
          'Your order ID is #$id\n\n'
          'Shop: ${widget.shop}\n'
          'Total: ₹${widget.total}\n'
          'Payment: $payment\n\n'
          'Thank you for choosing BunkBites!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final payments = method == 'Shop Pickup'
        ? ['Pay at Shop', 'Online Payment (Demo)']
        : ['Cash on Delivery', 'Online Payment (Demo)'];

    if (!payments.contains(payment)) {
      payment = payments.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(color: purple),
        ),
        backgroundColor: cream,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Your Shop',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: purple,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '🏪 ${widget.shop}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Your Details',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: purple,
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Student Name',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Delivery Option',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: purple,
            ),
          ),

          RadioListTile<String>(
            value: 'Shop Pickup',
            groupValue: method,
            title: const Text('Shop Pickup 🏪'),
            onChanged: (v) => setState(() {
              method = v!;
              payment = 'Pay at Shop';
            }),
          ),

          RadioListTile<String>(
            value: 'Hostel/Table Delivery',
            groupValue: method,
            title: const Text('Hostel/Table Delivery 🛵'),
            onChanged: (v) => setState(() {
              method = v!;
              payment = 'Cash on Delivery';
            }),
          ),

          const SizedBox(height: 10),

          if (method != 'Shop Pickup')
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Hostel / Table Location',
                border: OutlineInputBorder(),
              ),
            ),

          const SizedBox(height: 22),

          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: purple,
            ),
          ),

          ...payments.map((p) => RadioListTile<String>(
            value: p,
            groupValue: payment,
            title: Text(p),
            onChanged: (v) {
              setState(() => payment = v!);
            },
          )),

          if (payment == 'Online Payment (Demo)')
            const Text(
              'Demo only: no money will be charged. '
              'A secure payment gateway will be integrated later.',
              style: TextStyle(color: Colors.deepOrange),
            ),

          const Divider(height: 30),

          Text(
            'Order Total: ₹${widget.total}',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: purple,
            ),
          ),

          const SizedBox(height: 20),

          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: orange,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: submitOrder,
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
  }
}

class StudentAuthScreen extends StatefulWidget {
  const StudentAuthScreen({super.key});

  @override
  State<StudentAuthScreen> createState() => _StudentAuthScreenState();
}

class _StudentAuthScreenState extends State<StudentAuthScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool loading = false;

  Future<void> authenticate() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an email and password of at least 6 characters.'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Authentication failed.')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
      super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Account'),
        backgroundColor: cream,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(25),
          children: [
            const Text(
              'Welcome to BunkBites 🍊',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: purple,
              ),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email address',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password (minimum 6 characters)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: loading ? null : authenticate,
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                padding: const EdgeInsets.all(15),
              ),
              child: Text(
                loading
                    ? 'Please wait...'
                    : isLogin ? 'Login' : 'Create Account',
              ),
            ),
  
            TextButton(
              onPressed: () {
                setState(() => isLogin = !isLogin);
              },
              child: Text(
                isLogin
                    ? 'New student? Create an account'
                    : 'Already registered? Login',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
