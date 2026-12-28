
import 'package:material_ui/material_ui.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../services/cart_service.dart';
import 'address_list_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<List<dynamic>> cartFuture;
  late Razorpay razorpay;

  bool isCheckingOut = false;

  @override
  void initState() {
    super.initState();

    loadCart();

    razorpay = Razorpay();
    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);
  }

  @override
  void dispose() {
    razorpay.clear();
    super.dispose();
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

  void showMessage(String message, {Color? color}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  void resetCheckout() {
    if (!mounted) return;

    setState(() {
      isCheckingOut = false;
    });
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

      showMessage('Product removed from cart');
    } catch (error) {
      showMessage('Could not remove product: $error');
    }
  }

  // SELECT ADDRESS AND START PAYMENT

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
      showMessage('Please select a valid address.');
      return;
    }

    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Order'),
          content: const Text(
            'Continue to Razorpay secure payment '
            'with your selected delivery address?',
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
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldContinue != true) return;

    setState(() {
      isCheckingOut = true;
    });

    try {
      // Create an order on the backend first.
      final paymentData = await CartService().createPaymentOrder(
        addressId: addressId,
      );

      if (!mounted) return;

      final keyId = paymentData['key_id']?.toString();
      final razorpayOrderId =
          paymentData['razorpay_order_id']?.toString();

      final amount = paymentData['amount'];
      final currency =
          paymentData['currency']?.toString() ?? 'INR';

      if (keyId == null ||
          keyId.isEmpty ||
          razorpayOrderId == null ||
          razorpayOrderId.isEmpty ||
          amount == null) {
        throw Exception('Invalid payment details received.');
      }

      // Customer details are optional prefill information.
      final customer = paymentData['customer'];

      final customerData = customer is Map
          ? customer
          : <String, dynamic>{};

      final options = {
        'key': keyId,
        'amount': amount,
        'currency': currency,
        'name': 'Tailored Trends',
        'order_id': razorpayOrderId,
        'description': 'Payment for your order',
        'prefill': {
          'name': customerData['name']?.toString() ?? '',
          'email': customerData['email']?.toString() ?? '',
          'contact': customerData['contact']?.toString() ?? '',
        },
        'theme': {
          'color': '#000000',
        },
      };

      // Open Razorpay checkout.
      razorpay.open(options);
    } catch (error) {
      resetCheckout();
      showMessage('Could not start payment: $error');
    }
  }

  // PAYMENT SUCCESS CALLBACK

  Future<void> handlePaymentSuccess(
    PaymentSuccessResponse response,
  ) async {
    final paymentId = response.paymentId;
    final orderId = response.orderId;
    final signature = response.signature;

    if (paymentId == null ||
        orderId == null ||
        signature == null) {
      resetCheckout();
      showMessage('Payment details are incomplete. Please contact support.');
      return;
    }

    try {
      // Verify payment on the backend.
      final result = await CartService().verifyPayment(
        razorpayPaymentId: paymentId,
        razorpayOrderId: orderId,
        razorpaySignature: signature,
      );

      if (!mounted) return;

      final createdOrderId = result['order_id'] ??
          result['created_order_id'] ??
          result['order']?['id'];

      await refreshCart();

      if (!mounted) return;

      resetCheckout();

      showMessage(
        createdOrderId != null
            ? 'Payment successful! Order #$createdOrderId placed.'
            : 'Payment successful! Your order is confirmed.',
        color: Colors.green,
      );
    } catch (error) {
      resetCheckout();

      showMessage(
        'Payment verification failed. Please contact support with your payment ID: $paymentId',
      );
    }
  }

  // PAYMENT FAILURE CALLBACK

  void handlePaymentError(PaymentFailureResponse response) {
    resetCheckout();

    final message = response.message ?? 'Payment was not completed.';

    showMessage(
      'Payment failed: $message',
    );
  }

  // EXTERNAL WALLET CALLBACK

  void handleExternalWallet(ExternalWalletResponse response) {
    showMessage(
      'External wallet selected: ${response.walletName ?? 'Wallet'}',
    );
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
          if (snapshot.connectionState == ConnectionState.waiting) {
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
                              onPressed: isCheckingOut
                                  ? null
                                  : () {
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                'PROCEED TO PAYMENT',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Secure payments powered by Razorpay',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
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









