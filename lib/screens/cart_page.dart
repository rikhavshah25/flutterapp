import 'package:material_ui/material_ui.dart';

import '../services/cart_service.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<List<dynamic>> cartFuture;

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  // Load cart items
  void loadCart() {
    cartFuture = CartService().getCart();
  }

  // Remove product from cart
  Future<void> removeItem(int productId) async {
    try {
      await CartService().removeFromCart(productId);

      if (!mounted) return;

      setState(() {
        loadCart();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product removed from cart')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove product: $error')),
      );
    }
  }

  // Select local image based on product name
  String? getFallbackImage(String name) {
    final productName = name.toLowerCase();

    if (productName.contains('cargo') || productName.contains('black pants')) {
      return 'assets/black_pant.jpg';
    }

    if (productName.contains('shorts')) {
      return 'assets/blue_shorts.jpg';
    }

    if (productName.contains('dress')) {
      return 'assets/black_dress.jpg';
    }

    if (productName.contains('peach')) {
      return 'assets/peach_core.jpg';
    }

    return null;
  }

  // Display local product image
  Widget buildFallbackImage(String name) {
    final image = getFallbackImage(name);

    if (image != null) {
      return Image.asset(
        image,
        width: 95,
        height: 110,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildPlaceholder();
        },
      );
    }

    return buildPlaceholder();
  }

  // Placeholder for unavailable images
  Widget buildPlaceholder() {
    return Container(
      width: 95,
      height: 110,
      color: Colors.grey.shade200,
      child: const Icon(Icons.image_not_supported, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: FutureBuilder<List<dynamic>>(
        future: cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.black),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load your cart.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        loadCart();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text('Add some products to get started!'),
                ],
              ),
            );
          }

          // Calculate total amount
          num totalAmount = 0;

          for (final item in items) {
            final product = item['products'];

            if (product == null) continue;

            final price = num.tryParse(product['price'].toString()) ?? 0;

            final quantity = int.tryParse(item['quantity'].toString()) ?? 1;

            totalAmount += price * quantity;
          }

          return Column(
            children: [
              // Cart product list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final product = item['products'];

                    if (product == null) {
                      return const SizedBox.shrink();
                    }

                    final productId =
                        int.tryParse(item['product_id'].toString()) ?? 0;

                    final name = product['name']?.toString() ?? 'Product';

                    final imageUrl = product['image_url']?.toString() ?? '';

                    final price =
                        num.tryParse(product['price'].toString()) ?? 0;

                    final quantity =
                        int.tryParse(item['quantity'].toString()) ?? 1;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          // Product image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: imageUrl.isNotEmpty
                                ? Image.network(
                                    imageUrl,
                                    width: 95,
                                    height: 110,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return buildFallbackImage(name);
                                    },
                                  )
                                : buildFallbackImage(name),
                          ),

                          const SizedBox(width: 14),

                          // Product details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  '₹${price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text('Quantity: $quantity'),
                              ],
                            ),
                          ),

                          // Remove button
                          IconButton(
                            onPressed: () {
                              removeItem(productId);
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Total amount
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Amount',
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          '₹${totalAmount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Items added',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}













