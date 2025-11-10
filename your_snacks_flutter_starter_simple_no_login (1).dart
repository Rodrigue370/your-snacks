# Your-Snacks — Flutter Starter (Simple, No Login)

This repository provides a lightweight starter Flutter app for **"Your Snacks"** — a simple snack-ordering mobile app that allows anyone to browse snacks, add to cart, and place an order without signing in. The project is built for clarity and easy extension (Firebase hooks can be added later).

---

## Project structure

```
your_snacks/
 ┣ lib/
 ┃ ┣ main.dart
 ┃ ┣ models/snack.dart
 ┃ ┣ screens/
 ┃ ┃ ┣ home_screen.dart
 ┃ ┃ ┣ detail_screen.dart
 ┃ ┃ ┗ cart_screen.dart
 ┃ ┗ widgets/snack_card.dart
 ┣ assets/
 ┃ ┗ images/
 ┃   ┣ irish_potatoes.png
 ┃   ┗ chapati.png
 ┣ pubspec.yaml
 ┗ README.md
```

---

## How to use

1. Ensure you have Flutter installed: https://flutter.dev/docs/get-started/install
2. Copy the project folder to your machine.
3. From the project root run:
```bash
flutter pub get
flutter run
```
4. To upload to GitHub: initialize git, commit and push to your repository.

---

## Files

---
### pubspec.yaml

```yaml
name: your_snacks
description: A simple snack ordering Flutter app (no login)
publish_to: 'none'
version: 1.0.0+1
environment:
  sdk: '>=2.18.0 <3.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter

flutter:
  uses-material-design: true
  assets:
    - assets/images/irish_potatoes.png
    - assets/images/chapati.png
```

---
### lib/models/snack.dart

```dart
class SnackItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;

  SnackItem({required this.id, required this.name, required this.description, required this.price, required this.image});
}
```

---
### lib/main.dart

```dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(YourSnacksApp());
}

class YourSnacksApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Your Snacks',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
      ),
      home: HomeScreen(),
    );
  }
}
```

---
### lib/screens/home_screen.dart

```dart
import 'package:flutter/material.dart';
import '../models/snack.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';
import '../widgets/snack_card.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<SnackItem> snacks = [
    SnackItem(
      id: '1',
      name: 'Irish Potatoes with Fanta',
      description: 'Crispy Irish potatoes served with a cold Fanta.',
      price: 2.50,
      image: 'assets/images/irish_potatoes.png',
    ),
    SnackItem(
      id: '2',
      name: 'Chapati with Fanta',
      description: 'Fresh chapati served with a refreshing Fanta.',
      price: 1.75,
      image: 'assets/images/chapati.png',
    ),
  ];

  Map<String, int> cart = {}; // snackId -> quantity

  void addToCart(SnackItem item) {
    setState(() {
      cart[item.id] = (cart[item.id] ?? 0) + 1;
    });
    final snackBar = SnackBar(content: Text('${item.name} added to cart'));
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  int getCartCount() {
    int total = 0;
    cart.forEach((_, qty) => total += qty);
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Snacks'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.shopping_cart),
                if (getCartCount() > 0)
                  Positioned(
                    right: 0,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.white,
                      child: Text(
                        getCartCount().toString(),
                        style: TextStyle(fontSize: 10, color: Colors.black),
                      ),
                    ),
                  )
              ],
            ),
            onPressed: () async {
              // Navigate to cart and wait for result
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartScreen(
                    cart: cart,
                    snacks: snacks,
                  ),
                ),
              );
              if (result == 'placed') {
                setState(() {
                  cart.clear();
                });
              }
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: snacks.length,
          itemBuilder: (context, index) {
            final item = snacks[index];
            return GestureDetector(
              onTap: () async {
                final added = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(
                      item: item,
                    ),
                  ),
                );
                if (added == true) {
                  addToCart(item);
                }
              },
              child: SnackCard(
                item: item,
                onAdd: () => addToCart(item),
              ),
            );
          },
        ),
      ),
    );
  }
}
```

---
### lib/widgets/snack_card.dart

```dart
import 'package:flutter/material.dart';
import '../models/snack.dart';

class SnackCard extends StatelessWidget {
  final SnackItem item;
  final VoidCallback onAdd;

  const SnackCard({required this.item, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.asset(
                item.image,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('\$${item.price.toStringAsFixed(2)}'),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: onAdd,
                  child: Text('Add'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
```

---
### lib/screens/detail_screen.dart

```dart
import 'package:flutter/material.dart';
import '../models/snack.dart';

class DetailScreen extends StatelessWidget {
  final SnackItem item;

  DetailScreen({required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
      ),
      body: Column(
        children: [
          Expanded(
            child: Image.asset(item.image, fit: BoxFit.cover, width: double.infinity),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(item.description),
                SizedBox(height: 12),
                Text('Price: \$${item.price.toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, true); // return true to indicate add-to-cart
                    },
                    child: Text('Add to Cart'),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
```

---
### lib/screens/cart_screen.dart

```dart
import 'package:flutter/material.dart';
import '../models/snack.dart';

class CartScreen extends StatefulWidget {
  final Map<String, int> cart;
  final List<SnackItem> snacks;

  CartScreen({required this.cart, required this.snacks});

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Map<String, int> localCart = {};

  @override
  void initState() {
    super.initState();
    localCart = Map.from(widget.cart);
  }

  SnackItem? findSnack(String id) {
    return widget.snacks.firstWhere((s) => s.id == id, orElse: () => null as SnackItem);
  }

  double getTotal() {
    double total = 0.0;
    localCart.forEach((id, qty) {
      final sn = findSnack(id);
      if (sn != null) total += sn.price * qty;
    });
    return total;
  }

  void placeOrder() {
    // For the simple version we just show a confirmation dialog
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Confirm Order'),
        content: Text('Do you want to place this order? Total: \$${getTotal().toStringAsFixed(2)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order placed successfully!')));
              Navigator.pop(context, 'placed'); // return to home and clear cart
            },
            child: Text('Place Order'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Cart'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: localCart.isEmpty
                  ? Center(child: Text('Your cart is empty'))
                  : ListView.builder(
                      itemCount: localCart.length,
                      itemBuilder: (context, index) {
                        final id = localCart.keys.elementAt(index);
                        final qty = localCart[id]!;
                        final sn = findSnack(id);
                        if (sn == null) return SizedBox();
                        return ListTile(
                          leading: Image.asset(sn.image, width: 56, height: 56, fit: BoxFit.cover),
                          title: Text(sn.name),
                          subtitle: Text('Qty: $qty'),
                          trailing: Text('\$${(sn.price * qty).toStringAsFixed(2)}'),
                        );
                      },
                    ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: \$${getTotal().toStringAsFixed(2)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ElevatedButton(onPressed: localCart.isEmpty ? null : placeOrder, child: Text('Checkout'))
              ],
            )
          ],
        ),
      ),
    );
  }
}
```

---

## Notes & Next steps

- This is a **simple local-only** implementation: data (snack list + cart) lives in memory. To make orders persistent or allow multiple vendors/customers, integrate **Firebase Firestore** or another backend.
- To publish the Android APK, run `flutter build apk --release` and share the generated APK (`build/app/outputs/flutter-apk/app-release.apk`) or upload to GitHub Releases.
- If you want, I can also:
  - Add Firebase Firestore to store orders.
  - Add payment integration (e.g., Stripe or mobile money).
  - Generate sample images for the snacks.

---

Happy building — modify any text, price, or images as you like. 🚀
