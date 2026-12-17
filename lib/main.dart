import 'package:material_ui/material_ui.dart';
import 'dart:ui';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// STEP 1: MAIN FUNCTION AND SUPABASE INITIALIZATION

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Initialize Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_PUBLIC_KEY']!,
  );

  runApp(const MyApp());
}

// STEP 2: SUPABASE CLIENT

final supabase = Supabase.instance.client;

// STEP 3: MAIN APPLICATION

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tailored Trends',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),

      home: const HomePage(),
    );
  }
}

// STEP 4: HOME PAGE

class HomePage extends StatelessWidget {
  const HomePage({super.key});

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
                // PROFILE HEADER

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    // PROFILE SECTION

                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.grey,
                          backgroundImage: AssetImage('assets/person.jpg'),
                        ),

                        const SizedBox(width: 12),

                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text('Hello!', style: TextStyle(fontSize: 16)),

                            Text(
                              'Rikhav',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // NOTIFICATION SECTION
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
                  ],
                ),

                const SizedBox(height: 30),

                // APP TITLE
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
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),

                const SizedBox(height: 25),

                // SEARCH BAR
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

                      child: const Icon(Icons.tune, color: Colors.white),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // RECOMMENDED PRODUCTS HEADING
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

                    TextButton(onPressed: () {}, child: const Text('See all')),
                  ],
                ),

                const SizedBox(height: 15),

                // PRODUCT GRID
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  crossAxisSpacing: 15,
                  mainAxisSpacing: 20,

                  childAspectRatio: 0.65,

                  children: const [
                    // PRODUCT 1

                    ProductCard(
                      image: 'assets/black_pant.jpg',
                      name: 'Classic Black Pants',
                      price: '₹1,499',
                      oldPrice: '₹1,999',
                    ),

                    // PRODUCT 2
                    ProductCard(
                      image: 'assets/peach_core.jpg',
                      name: 'Peach Casual Wear',
                      price: '₹1,299',
                      oldPrice: '₹1,799',
                    ),

                    // PRODUCT 3
                    ProductCard(
                      image: 'assets/blue_shorts.jpg',
                      name: 'Blue Denim Shorts',
                      price: '₹999',
                      oldPrice: '₹1,499',
                    ),

                    // PRODUCT 4
                    ProductCard(
                      image: 'assets/black_dress.jpg',
                      name: 'Black Fashion Dress',
                      price: '₹1,899',
                      oldPrice: '₹2,499',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),

      // STEP 5: GLASSMORPHISM BOTTOM NAVIGATION BAR
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),

        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),

          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),

              border: Border(
                top: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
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
}

// STEP 6: PRODUCT CARD WIDGET

class ProductCard extends StatelessWidget {
  final String image;
  final String name;
  final String price;
  final String oldPrice;

  const ProductCard({
    super.key,
    required this.image,
    required this.name,
    required this.price,
    required this.oldPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        // PRODUCT IMAGE

        Expanded(
          child: Container(
            width: double.infinity,

            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(15),
            ),

            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),

              child: Image.asset(
                image,
                fit: BoxFit.cover,

                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      size: 35,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // PRODUCT NAME
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,

          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),

        const SizedBox(height: 5),

        // PRODUCT PRICE
        Row(
          children: [
            Text(
              price,

              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),

            const SizedBox(width: 7),

            Text(
              oldPrice,

              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
