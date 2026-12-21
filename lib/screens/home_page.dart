
import 'package:material_ui/material_ui.dart';
import 'dart:ui';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../services/cart_service.dart';
import 'login_page.dart';

// home page
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String userName = 'User';

  // stores products received from the backend
  late Future<List<dynamic>> productsFuture;

  @override
  void initState() {
    super.initState();
    loadUserName();

    // fetch products when the page opens
    productsFuture = ProductService().getProducts();
  }

  // get logged-in user's name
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

  // reload products
  void reloadProducts() {
    setState(() {
      productsFuture = ProductService().getProducts();
    });
  }

  // Add product to cart
  Future<void> addProductToCart(int productId) async {
    try {
      await CartService().addToCart(productId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product added to cart!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not add product: $error'),
        ),
      );
    }
  }

  // logout function
  Future<void> logoutUser() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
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

      // go back to login page after logout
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
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // profile section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.grey,
                          backgroundImage: AssetImage('assets/person.jpg'),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Hello!',
                              style: TextStyle(fontSize: 16),
                            ),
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

                    // notification and logout icons
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE0E0E0),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.notifications,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 10),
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
                            tooltip: 'Logout',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // app title
                const Text(
                  'Tailored Trends',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Handpicked for you',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 25),

                // search bar
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.tune,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // recommended products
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

                // display products from the backend
                FutureBuilder<List<dynamic>>(
                  future: productsFuture,
                  builder: (context, snapshot) {

                    // show loader while products are loading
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

                    // show error if products cannot be loaded
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          children: [
                            const Text('Could not load products.'),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: reloadProducts,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    // get the product list
                    final products = snapshot.data ?? [];

                    // check if the list is empty
                    if (products.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(25),
                          child: Text('No products available.'),
                        ),
                      );
                    }

                    // show products in a grid
                    return GridView.builder(
                      itemCount: products.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 20,
                        childAspectRatio: 0.65,
                      ),
                      itemBuilder: (context, index) {

                        // get product details from the database
                        final product = products[index];

                        final name =
                            product['name']?.toString() ?? 'Product';

                        final price =
                            num.tryParse(product['price'].toString()) ?? 0;

                        final imageUrl =
                            product['image_url']?.toString() ?? '';

                        final productId =
                            int.tryParse(product['id'].toString()) ?? 0;

                        // pass product details to the card
                        return ProductCard(
                          name: name,
                          price: '₹${price.toStringAsFixed(0)}',
                          imageUrl: imageUrl,
                          fallbackImage: getFallbackImage(name),
                          onAddToCart: () {
                            if (productId > 0) {
                              addProductToCart(productId);
                            }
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

      // glassmorphism bottom navigation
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
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),
              border: Border(
                top: BorderSide(
                  color: Colors.grey.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Icon(Icons.home_outlined, size: 27),
                Icon(Icons.shopping_cart_outlined, size: 27),
                Icon(Icons.male_outlined, size: 27),
                Icon(Icons.female_outlined, size: 27),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // select a local image based on product name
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


// product card
class ProductCard extends StatelessWidget {
  final String name;
  final String price;
  final String imageUrl;
  final String? fallbackImage;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.onAddToCart,
    this.fallbackImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // product image
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(15),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),

              // load image from URL if available
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return buildFallbackImage();
                      },
                    )
                  : buildFallbackImage(),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // product name
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 5),

        // product price
        Text(
          price,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        // Add to cart button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onAddToCart,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Add to Cart'),
          ),
        ),
      ],
    );
  }

  // show local image if URL is not available
  Widget buildFallbackImage() {
    if (fallbackImage != null) {
      return Image.asset(
        fallbackImage!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildPlaceholder();
        },
      );
    }

    return buildPlaceholder();
  }

  // show an icon if the image is unavailable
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






