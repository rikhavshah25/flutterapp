import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/cart_service.dart';
import 'cart_page.dart';

class ProductDetailsPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailsPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final CartService cartService = CartService();
  final SupabaseClient supabase = Supabase.instance.client;

  final TextEditingController reviewController = TextEditingController();

  int quantity = 1;
  int selectedColorIndex = 0;
  String selectedSize = 'M';
  int selectedRating = 5;

  bool isLoading = false;
  bool isSubmittingReview = false;

  List<dynamic> reviews = [];

  final List<String> availableSizes = [
    'XS',
    'S',
    'M',
    'L',
    'XL',
  ];

  final List<Map<String, dynamic>> availableColors = [
    {'name': 'Black', 'color': Colors.black},
    {'name': 'Blue', 'color': Colors.blue},
    {'name': 'Beige', 'color': const Color(0xFFD8C3A5)},
    {'name': 'Pink', 'color': Colors.pink},
    {'name': 'White', 'color': Colors.white},
  ];

  double get productPrice {
    return double.tryParse('${widget.product['price']}') ?? 0;
  }

  int get productId {
    return int.tryParse('${widget.product['id']}') ?? 0;
  }

  String get productName {
    return widget.product['name']?.toString() ?? 'Product';
  }

  String get productImage {
    final image = widget.product['image_url'] ??
        widget.product['image'] ??
        widget.product['imageUrl'];

    return image?.toString().trim() ?? '';
  }

  String get productDescription {
    return widget.product['description']?.toString() ??
        'Designed for comfort and style. Add this piece to your wardrobe.';
  }

  String get selectedColor {
    return availableColors[selectedColorIndex]['name'] as String;
  }

  double get averageRating {
    if (reviews.isEmpty) return 0;

    double total = 0;

    for (final review in reviews) {
      total += double.tryParse('${review['rating']}') ?? 0;
    }

    return total / reviews.length;
  }

  @override
  void initState() {
    super.initState();

    debugPrint('PRODUCT DATA: ${widget.product}');
    debugPrint('PRODUCT IMAGE: $productImage');

    loadReviews();
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  Future<void> loadReviews() async {
    try {
      final response = await supabase
          .from('product_reviews')
          .select()
          .eq('product_id', productId)
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        reviews = response;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load reviews: $error'),
        ),
      );
    }
  }

  Future<void> submitReview() async {
    final user = supabase.auth.currentUser;
    final reviewText = reviewController.text.trim();

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to write a review'),
        ),
      );
      return;
    }

    if (reviewText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write your review'),
        ),
      );
      return;
    }

    setState(() {
      isSubmittingReview = true;
    });

    try {
      final metadata = user.userMetadata;

      final reviewerName =
          metadata?['full_name']?.toString() ??
          metadata?['name']?.toString() ??
          user.email?.split('@').first ??
          'Customer';

      await supabase.from('product_reviews').upsert(
        {
          'product_id': productId,
          'user_id': user.id,
          'reviewer_name': reviewerName,
          'rating': selectedRating,
          'review': reviewText,
        },
        onConflict: 'product_id,user_id',
      );

      reviewController.clear();

      await loadReviews();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your review has been saved'),
          backgroundColor: Colors.black87,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not submit review: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmittingReview = false;
        });
      }
    }
  }

  Future<void> addProductToCart({
    required bool buyNow,
  }) async {
    if (productId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid product ID'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await cartService.addToCart(
        productId,
        quantity: quantity,
        selectedSize: selectedSize,
      );

      if (!mounted) return;

      if (buyNow) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CartPage(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$productName added to cart'),
            backgroundColor: Colors.black87,
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update cart: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget buildProductImage() {
    if (productImage.isEmpty) {
      return Container(
        width: double.infinity,
        height: 370,
        color: const Color(0xFFF5F5F5),
        child: const Icon(
          Icons.image_not_supported_outlined,
          size: 65,
          color: Colors.grey,
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 370,
      color: const Color(0xFFF5F5F5),
      child: Image.network(
        productImage,
        width: double.infinity,
        height: 370,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }

          return const Center(
            child: CircularProgressIndicator(
              color: Colors.black,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('PRODUCT IMAGE ERROR: $error');

          return const Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 65,
              color: Colors.grey,
            ),
          );
        },
      ),
    );
  }

  Widget buildRatingStars({
    required int rating,
    required Function(int) onChanged,
    double size = 25,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          onPressed: () => onChanged(index + 1),
          icon: Icon(
            index < rating ? Icons.star : Icons.star_border,
            color: const Color(0xFFFFB800),
            size: size,
          ),
        );
      }),
    );
  }

  Widget buildReviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Reviews',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        if (reviews.isNotEmpty)
          Row(
            children: [
              const Icon(
                Icons.star,
                color: Color(0xFFFFB800),
                size: 25,
              ),
              const SizedBox(width: 5),
              Text(
                averageRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '(${reviews.length} reviews)',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          )
        else
          const Text(
            'No reviews yet. Be the first to review!',
            style: TextStyle(color: Colors.grey),
          ),

        const SizedBox(height: 18),

        const Text(
          'Write your review',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),

        const SizedBox(height: 8),

        buildRatingStars(
          rating: selectedRating,
          onChanged: (value) {
            setState(() {
              selectedRating = value;
            });
          },
        ),

        const SizedBox(height: 10),

        TextField(
          controller: reviewController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Share your experience with this product...',
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: isSubmittingReview ? null : submitReview,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            child: isSubmittingReview
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('SUBMIT REVIEW'),
          ),
        ),

        const SizedBox(height: 22),

        if (reviews.isNotEmpty)
          ...reviews.map((review) {
            final name =
                review['reviewer_name']?.toString() ?? 'Customer';

            final rating =
                int.tryParse('${review['rating']}') ?? 0;

            final comment =
                review['review']?.toString() ?? '';

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        index < rating
                            ? Icons.star
                            : Icons.star_border,
                        size: 17,
                        color: const Color(0xFFFFB800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(comment),
                ],
              ),
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Product Details',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CartPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildProductImage(),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    '₹${productPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFB800),
                        size: 21,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        reviews.isEmpty
                            ? 'No ratings'
                            : averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '(Customer rating)',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Select Size',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 10,
                    children: availableSizes.map((size) {
                      final isSelected = selectedSize == size;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedSize = size;
                          });
                        },
                        child: Container(
                          width: 48,
                          height: 45,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.black
                                : Colors.white,
                            border: Border.all(
                              color: Colors.black,
                            ),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            size,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Selected Size: $selectedSize',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Select Colour',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 15,
                    children: List.generate(
                      availableColors.length,
                      (index) {
                        final color =
                            availableColors[index]['color'] as Color;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedColorIndex = index;
                            });
                          },
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selectedColorIndex == index
                                        ? Colors.black
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 17,
                                  backgroundColor: color,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                availableColors[index]['name'] as String,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    'Selected: $selectedColor',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Product Description',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    productDescription,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Product Features',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const FeatureRow(
                    icon: Icons.checkroom_outlined,
                    title: 'Comfortable fabric',
                  ),
                  const FeatureRow(
                    icon: Icons.style_outlined,
                    title: 'Stylish design',
                  ),
                  const FeatureRow(
                    icon: Icons.local_shipping_outlined,
                    title: 'Delivery available',
                  ),
                  const FeatureRow(
                    icon: Icons.verified_outlined,
                    title: 'Quality checked',
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Quantity',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      IconButton(
                        onPressed: quantity > 1
                            ? () {
                                setState(() {
                                  quantity--;
                                });
                              }
                            : null,
                        icon: const Icon(
                          Icons.remove_circle_outline,
                        ),
                      ),
                      Text(
                        '$quantity',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            quantity++;
                          });
                        },
                        icon: const Icon(
                          Icons.add_circle_outline,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  buildReviewsSection(),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: isLoading
                          ? null
                          : () => addProductToCart(buyNow: false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'ADD TO CART',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () => addProductToCart(buyNow: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'BUY NOW',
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
        ),
      ),
    );
  }
}

class FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;

  const FeatureRow({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Colors.black87),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}