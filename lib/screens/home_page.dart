
import 'dart:io';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';

import 'login_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';
import 'notification_page.dart';
import 'product_details_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String userName = 'User';
  String searchQuery = '';

  late Future<List<dynamic>> productsFuture;

  @override
  void initState() {
    super.initState();
    loadUserName();
    productsFuture = ProductService().getProducts();
  }

  // Get logged-in user's name
  void loadUserName() {
    final user = Supabase.instance.client.auth.currentUser;
    final metadata = user?.userMetadata;

    final name =
        metadata?['full_name']?.toString() ??
        metadata?['name']?.toString() ??
        user?.email?.split('@').first ??
        'User';

    setState(() {
      userName = name;
    });
  }

  // Open profile page
  void openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfilePage(),
      ),
    );
  }

  // Open notifications page
  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotificationPage(),
      ),
    );
  }

  // Open product details page
  void openProductDetails(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsPage(
          product: product,
        ),
      ),
    );
  }

  // Reload products
  void reloadProducts() {
    setState(() {
      productsFuture = ProductService().getProducts();
    });
  }

  // Update product quantity in backend cart
  Future<void> updateProductQuantity(
    int productId,
    int quantity,
  ) async {
    if (quantity == 0) {
      await CartService().removeFromCart(productId);
    } else {
      await CartService().addToCart(
        productId,
        quantity: quantity,
      );
    }
  }

  // Buy selected product and open cart
  Future<void> buyNowProduct(
    int productId,
    int quantity,
  ) async {
    try {
      await updateProductQuantity(productId, quantity);

      if (!mounted) return;

      openCart();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not proceed: $error'),
        ),
      );
    }
  }

  // Open cart page
  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CartPage(),
      ),
    );
  }

  // Logout function
  Future<void> logoutUser() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await AuthService().signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: openProfile,
                          child: const CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.grey,
                            backgroundImage:
                                AssetImage('assets/person.jpg'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text('Hello!'),
                            Text(
                              userName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Notification button
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE0E0E0),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: openNotifications,
                            icon: const Icon(
                              Icons.notifications,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Logout button
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE0E0E0),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: logoutUser,
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                const Text(
                  'Tailored Trends',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Handpicked for you',
                  style: TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 25),

                // Search bar
                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase().trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              setState(() {
                                searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),

                const SizedBox(height: 25),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recommend for you',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See all'),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // Products from backend
                FutureBuilder<List<dynamic>>(
                  future: productsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30),
                          child: CircularProgressIndicator(
                            color: Colors.black,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          children: [
                            const Text(
                              'Could not load products.',
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: reloadProducts,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    final products = snapshot.data ?? [];

                    // Filter products using search
                    final filteredProducts =
                        products.where((product) {
                      final name = product['name']
                              ?.toString()
                              .toLowerCase() ??
                          '';

                      return name.contains(searchQuery);
                    }).toList();

                    if (filteredProducts.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(25),
                          child: Text(
                            'No matching products found',
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      itemCount: filteredProducts.length,
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 20,
                        childAspectRatio: 0.48,
                      ),
                      itemBuilder: (context, index) {
                        final product =
                            filteredProducts[index];

                        // Convert product data only once
                        final productData =
                            Map<String, dynamic>.from(product);

                        final name =
                            productData['name']?.toString() ??
                                'Product';

                        final price = num.tryParse(
                              productData['price'].toString(),
                            ) ??
                            0;

                        final imageUrl =
                            productData['image_url']?.toString() ??
                                '';

                        final productId = int.tryParse(
                              productData['id'].toString(),
                            ) ??
                            0;

                        return ProductCard(
                          key: ValueKey(productId),
                          product: productData,
                          productId: productId,
                          name: name,
                          price:
                              '₹${price.toStringAsFixed(0)}',
                          imageUrl: imageUrl,
                          fallbackImage:
                              getFallbackImage(name),

                          // Open separate product page
                          onTap: () {
                            openProductDetails(productData);
                          },

                          onQuantityChanged: (quantity) {
                            return updateProductQuantity(
                              productId,
                              quantity,
                            );
                          },

                          onBuyNow: (quantity) {
                            return buyNowProduct(
                              productId,
                              quantity,
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),

      // Glassmorphism bottom navigation
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 15,
            sigmaY: 15,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),
              border: Border(
                top: BorderSide(
                  color: Colors.grey.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceAround,
              children: [
                const Icon(
                  Icons.home_outlined,
                  size: 27,
                ),

                // Clickable cart icon
                IconButton(
                  onPressed: openCart,
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    size: 27,
                  ),
                ),

                const Icon(
                  Icons.male_outlined,
                  size: 27,
                ),
                const Icon(
                  Icons.female_outlined,
                  size: 27,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Select local image based on product name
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
}

// Product card with Add to Cart, quantity selector and Buy Now
class ProductCard extends StatefulWidget {
  final Map<String, dynamic> product;
  final int productId;
  final String name;
  final String price;
  final String imageUrl;
  final String? fallbackImage;

  final VoidCallback onTap;

  final Future<void> Function(int quantity) onQuantityChanged;
  final Future<void> Function(int quantity) onBuyNow;

  const ProductCard({
    super.key,
    required this.product,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.onTap,
    required this.onQuantityChanged,
    required this.onBuyNow,
    this.fallbackImage,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int quantity = 0;
  bool isUpdating = false;

  // Change quantity and update backend
  Future<void> changeQuantity(int newQuantity) async {
    if (isUpdating) return;

    final oldQuantity = quantity;

    setState(() {
      isUpdating = true;
    });

    try {
      await widget.onQuantityChanged(newQuantity);

      if (!mounted) return;

      setState(() {
        quantity = newQuantity;
        isUpdating = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        quantity = oldQuantity;
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update cart: $error'),
        ),
      );
    }
  }

  // Buy Now function
  Future<void> buyNow() async {
    if (isUpdating) return;

    final selectedQuantity = quantity == 0 ? 1 : quantity;

    setState(() {
      isUpdating = true;
    });

    try {
      await widget.onBuyNow(selectedQuantity);

      if (!mounted) return;

      setState(() {
        quantity = selectedQuantity;
        isUpdating = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not proceed: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product image - tap to open details
        Expanded(
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(15),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: widget.imageUrl.isNotEmpty
                    ? Image.network(
                        widget.imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder:
                            (context, child, loadingProgress) {
                          if (loadingProgress == null) {
                            return child;
                          }

                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.black,
                            ),
                          );
                        },
                        errorBuilder:
                            (context, error, stackTrace) {
                          return buildFallbackImage();
                        },
                      )
                    : buildFallbackImage(),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Product name - tap to open details
        GestureDetector(
          onTap: widget.onTap,
          child: Text(
            widget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 5),

        // Product price
        Text(
          widget.price,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        // Add to Cart button or quantity selector
        SizedBox(
          width: double.infinity,
          height: 42,
          child: quantity == 0
              ? ElevatedButton(
                  onPressed: isUpdating
                      ? null
                      : () => changeQuantity(1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isUpdating
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Add to Cart',
                          style: TextStyle(fontSize: 14),
                        ),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(
                        onPressed: isUpdating
                            ? null
                            : () => changeQuantity(quantity - 1),
                        icon: const Icon(
                          Icons.remove,
                          color: Colors.white,
                          size: 19,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 35,
                          minHeight: 35,
                        ),
                      ),

                      isUpdating
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              '$quantity',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                      IconButton(
                        onPressed: isUpdating
                            ? null
                            : () => changeQuantity(quantity + 1),
                        icon: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 19,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 35,
                          minHeight: 35,
                        ),
                      ),
                    ],
                  ),
                ),
        ),

        const SizedBox(height: 7),

        // Buy Now button
        SizedBox(
          width: double.infinity,
          height: 38,
          child: OutlinedButton(
            onPressed: isUpdating ? null : buyNow,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black,
              side: const BorderSide(color: Colors.black),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: isUpdating
                ? const SizedBox(
                    height: 17,
                    width: 17,
                    child: CircularProgressIndicator(
                      color: Colors.black,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Buy Now',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // Show local image if URL is unavailable
  Widget buildFallbackImage() {
    if (widget.fallbackImage != null) {
      return Image.asset(
        widget.fallbackImage!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildPlaceholder();
        },
      );
    }

    return buildPlaceholder();
  }

  // Show placeholder if image is unavailable
  Widget buildPlaceholder() {
    return const Center(
      child: Icon(
        Icons.image_not_supported,
        size: 35,
        color: Colors.grey,
      ),
    );
  }
}









