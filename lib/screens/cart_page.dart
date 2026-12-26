import 'package:material_ui/material_ui.dart';







import '../services/cart_service.dart';
import 'address_list_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<List<dynamic>> cartFuture;

  bool isCheckingOut = false;

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  void loadCart() {
    cartFuture = CartService().getCart();
  }

  Future<void> refreshCart() async {
    setState(() {
      loadCart();
    });

    await cartFuture;
  }

  Future<void> removeItem(
    int productId,
    String selectedSize,
  ) async {
    try {
      await CartService().removeFromCart(
        productId,
        selectedSize: selectedSize,
      );

      if (!mounted) return;

      setState(() {
        loadCart();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product removed from cart'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not remove product: $error'),
        ),
      );
    }
  }

  // Select delivery address and place order.
  Future<void> placeOrder() async {
    final selectedAddress =
        await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddressListPage(
          selectMode: true,
        ),
      ),
    );

    if (!mounted || selectedAddress == null) return;

    final addressId = int.tryParse(
      selectedAddress['id'].toString(),
    );

    if (addressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a valid address.'),
        ),
      );
      return;
    }

    final shouldPlaceOrder = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Order'),
          content: const Text(
            'Are you sure you want to place this order '
            'with the selected delivery address?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              child: const Text('Place Order'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldPlaceOrder != true) return;

    setState(() {
      isCheckingOut = true;
    });

    try {
      final response = await CartService().checkout(
        addressId: addressId,
      );

      if (!mounted) return;

      setState(() {
        loadCart();
      });

      
final dynamic orderData = response['order'];

final dynamic orderId = response['order_id'] ??
    (orderData is Map ? orderData['id'] : null);


      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            orderId != null
                ? 'Order #$orderId placed successfully!'
                : 'Your order was placed successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not place order: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isCheckingOut = false;
        });
      }
    }
  }

  String? getFallbackImage(String name) {
    final productName = name.toLowerCase();

    if (productName.contains('cargo') ||
        productName.contains('black pants')) {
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

  Widget buildPlaceholder() {
    return Container(
      width: 95,
      height: 110,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image_not_supported,
        color: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'My Cart',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.black,
              ),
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
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text('Add some products to get started!'),
                ],
              ),
            );
          }

          num totalAmount = 0;

          for (final item in items) {
            final product = item['products'];

            if (product == null) continue;

            final price =
                num.tryParse(product['price'].toString()) ?? 0;

            final quantity =
                int.tryParse(item['quantity'].toString()) ?? 1;

            totalAmount += price * quantity;
          }

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: Colors.black,
                  onRefresh: refreshCart,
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
                          int.tryParse(
                            item['product_id'].toString(),
                          ) ??
                          0;

                      final name =
                          product['name']?.toString() ?? 'Product';

                      final imageUrl =
                          product['image_url']?.toString() ?? '';

                      final price =
                          num.tryParse(product['price'].toString()) ??
                              0;

                      final quantity =
                          int.tryParse(item['quantity'].toString()) ??
                              1;

                      final selectedSize =
                          item['selected_size']?.toString() ?? 'M';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: imageUrl.isNotEmpty
                                  ? Image.network(
                                      imageUrl,
                                      width: 95,
                                      height: 110,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return buildFallbackImage(name);
                                      },
                                    )
                                  : buildFallbackImage(name),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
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
                                  Text('Size: $selectedSize'),
                                  Text('Quantity: $quantity'),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Subtotal: ₹${(price * quantity).toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                removeItem(productId, selectedSize);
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
              ),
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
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
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed:
                            isCheckingOut ? null : placeOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: isCheckingOut
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'PLACE ORDER',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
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









