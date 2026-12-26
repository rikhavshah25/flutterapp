import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/product_service.dart';
import '../services/cart_service.dart';
import '../services/customer_service.dart';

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

  String selectedCategory = 'All Categories';
  String selectedPriceRange = 'All Prices';
  String selectedSort = 'Recommended';

  late Future<List<dynamic>> productsFuture;

  // Wishlist product IDs
  final Set<int> wishlistIds = {};

  // Recently viewed products
  final List<Map<String, dynamic>> recentlyViewed = [];

  final List<String> priceRanges = [
    'All Prices',
    'Under ₹500',
    '₹500 - ₹1,000',
    '₹1,000 - ₹2,000',
    'Above ₹2,000',
  ];

  final List<String> sortOptions = [
    'Recommended',
    'Price: Low to High',
    'Price: High to Low',
    'Name: A to Z',
  ];

  @override
  void initState() {
    super.initState();
    loadUserName();
    productsFuture = ProductService().getProducts();
    loadWishlist();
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

    if (!mounted) return;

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

  // Add product to recently viewed and open details
  void openProductDetails(Map<String, dynamic> product) {
    setState(() {
      recentlyViewed.removeWhere(
        (item) => item['id'].toString() == product['id'].toString(),
      );

      recentlyViewed.insert(0, product);

      if (recentlyViewed.length > 10) {
        recentlyViewed.removeLast();
      }
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsPage(
          product: product,
        ),
      ),
    );
  }

  // Load saved wishlist items from the backend
  Future<void> loadWishlist() async {
    try {
      final items = await CustomerService().getWishlist();

      final ids = items
          .map((item) => int.tryParse(item['product_id'].toString()))
          .whereType<int>()
          .toSet();

      if (!mounted) return;

      setState(() {
        wishlistIds
          ..clear()
          ..addAll(ids);
      });
    } catch (error) {
      debugPrint('Could not load wishlist: $error');
    }
  }

  // Add or remove product from the saved wishlist
  Future<void> toggleWishlist(int productId) async {
    final wasSaved = wishlistIds.contains(productId);

    setState(() {
      if (wasSaved) {
        wishlistIds.remove(productId);
      } else {
        wishlistIds.add(productId);
      }
    });

    try {
      if (wasSaved) {
        await CustomerService().removeFromWishlist(productId);
      } else {
        await CustomerService().addToWishlist(productId);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasSaved
                ? 'Removed from Wishlist'
                : 'Added to Wishlist',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        if (wasSaved) {
          wishlistIds.add(productId);
        } else {
          wishlistIds.remove(productId);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update wishlist: $error'),
        ),
      );
    }
  }

  // Remove all saved products from the wishlist
  Future<void> clearWishlist() async {
    final ids = wishlistIds.toList();

    setState(() {
      wishlistIds.clear();
    });

    try {
      for (final id in ids) {
        await CustomerService().removeFromWishlist(id);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wishlist cleared'),
        ),
      );
    } catch (error) {
      await loadWishlist();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not clear wishlist: $error'),
        ),
      );
    }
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
    await updateProductQuantity(productId, quantity);

    if (!mounted) return;

    openCart();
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

  // Check price filter
  bool matchesPriceRange(num price) {
    switch (selectedPriceRange) {
      case 'Under ₹500':
        return price < 500;

      case '₹500 - ₹1,000':
        return price >= 500 && price <= 1000;

      case '₹1,000 - ₹2,000':
        return price > 1000 && price <= 2000;

      case 'Above ₹2,000':
        return price > 2000;

      default:
        return true;
    }
  }

  // Apply search and filters
  bool matchesFilters(Map<String, dynamic> product) {
    final name =
        product['name']?.toString().toLowerCase() ?? '';

    final category =
        product['category']?.toString() ?? '';

    final price = num.tryParse(
          product['price']?.toString() ?? '',
        ) ??
        0;

    final matchesSearch = name.contains(searchQuery);

    final matchesCategory =
        selectedCategory == 'All Categories' ||
        category.toLowerCase() ==
            selectedCategory.toLowerCase();

    return matchesSearch &&
        matchesCategory &&
        matchesPriceRange(price);
  }

  // Sort products
  void sortProducts(List<dynamic> products) {
    switch (selectedSort) {
      case 'Price: Low to High':
        products.sort((a, b) {
          final priceA = num.tryParse(
                a['price']?.toString() ?? '',
              ) ??
              0;

          final priceB = num.tryParse(
                b['price']?.toString() ?? '',
              ) ??
              0;

          return priceA.compareTo(priceB);
        });
        break;

      case 'Price: High to Low':
        products.sort((a, b) {
          final priceA = num.tryParse(
                a['price']?.toString() ?? '',
              ) ??
              0;

          final priceB = num.tryParse(
                b['price']?.toString() ?? '',
              ) ??
              0;

          return priceB.compareTo(priceA);
        });
        break;

      case 'Name: A to Z':
        products.sort((a, b) {
          return (a['name'] ?? '')
              .toString()
              .toLowerCase()
              .compareTo(
                (b['name'] ?? '')
                    .toString()
                    .toLowerCase(),
              );
        });
        break;
    }
  }

  // Open filter dialog
  void openFilterDialog(List<String> categories) {
    String tempCategory = selectedCategory;
    String tempPriceRange = selectedPriceRange;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Filter Products',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: tempCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          tempCategory = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Price Range',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: tempPriceRange,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: priceRanges.map((range) {
                      return DropdownMenuItem<String>(
                        value: range,
                        child: Text(range),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          tempPriceRange = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempCategory = 'All Categories';
                      tempPriceRange = 'All Prices';
                    });
                  },
                  child: const Text('Clear'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedCategory = tempCategory;
                      selectedPriceRange = tempPriceRange;
                    });

                    Navigator.pop(dialogContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Apply Filters'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Clear all filters
  void clearAllFilters() {
    setState(() {
      searchQuery = '';
      selectedCategory = 'All Categories';
      selectedPriceRange = 'All Prices';
      selectedSort = 'Recommended';
    });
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
                const Text('Handpicked for you'),
                const SizedBox(height: 25),

                // Search and filter
                Row(
                  children: [
                    Expanded(
                      child: TextField(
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
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        onPressed: () async {
                          final products = await productsFuture;

                          if (!mounted) return;

                          final categories = products
                              .map((product) =>
                                  product['category']
                                      ?.toString()
                                      .trim() ??
                                  '')
                              .where((category) =>
                                  category.isNotEmpty)
                              .toSet()
                              .toList();

                          categories.sort();

                          openFilterDialog([
                            'All Categories',
                            ...categories,
                          ]);
                        },
                        icon: const Icon(
                          Icons.tune,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // Recently viewed section
                if (recentlyViewed.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recently Viewed',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            recentlyViewed.clear();
                          });
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 145,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: recentlyViewed.length,
                      itemBuilder: (context, index) {
                        final product = recentlyViewed[index];

                        final name =
                            product['name']?.toString() ?? 'Product';

                        final imageUrl =
                            product['image_url']?.toString() ?? '';

                        final price = num.tryParse(
                              product['price']?.toString() ?? '',
                            ) ??
                            0;

                        return GestureDetector(
                          onTap: () {
                            openProductDetails(product);
                          },
                          child: Container(
                            width: 105,
                            margin: const EdgeInsets.only(right: 12),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    child: imageUrl.isNotEmpty
                                        ? Image.network(
                                            imageUrl,
                                            width: 105,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stack) {
                                              return Container(
                                                color: Colors.grey.shade200,
                                                child: const Icon(
                                                  Icons.image,
                                                ),
                                              );
                                            },
                                          )
                                        : Container(
                                            color: Colors.grey.shade200,
                                            child: const Icon(
                                              Icons.image,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '₹${price.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Wishlist section
                if (wishlistIds.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Wishlist',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: clearWishlist,
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<List<dynamic>>(
                    future: productsFuture,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const SizedBox.shrink();
                      }

                      final wishlistProducts =
                          snapshot.data!.where((product) {
                        final id = int.tryParse(
                              product['id'].toString(),
                            ) ??
                            0;

                        return wishlistIds.contains(id);
                      }).toList();

                      return SizedBox(
                        height: 145,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: wishlistProducts.length,
                          itemBuilder: (context, index) {
                            final product =
                                Map<String, dynamic>.from(
                              wishlistProducts[index],
                            );

                            final imageUrl =
                                product['image_url']?.toString() ?? '';

                            final name =
                                product['name']?.toString() ?? 'Product';

                            final price = num.tryParse(
                                  product['price']?.toString() ?? '',
                                ) ??
                                0;

                            return Container(
                              width: 105,
                              margin: const EdgeInsets.only(right: 12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: GestureDetector(
                                            onTap: () {
                                              openProductDetails(product);
                                            },
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: imageUrl.isNotEmpty
                                                  ? Image.network(
                                                      imageUrl,
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (context, error, stack) {
                                                        return Container(
                                                          color: Colors.grey.shade200,
                                                          child: const Icon(
                                                            Icons.image,
                                                          ),
                                                        );
                                                      },
                                                    )
                                                  : Container(
                                                      color: Colors.grey.shade200,
                                                      child: const Icon(
                                                        Icons.image,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          right: 2,
                                          top: 2,
                                          child: GestureDetector(
                                            onTap: () {
                                              toggleWishlist(
                                                int.parse(
                                                  product['id'].toString(),
                                                ),
                                              );
                                            },
                                            child: const CircleAvatar(
                                              radius: 15,
                                              backgroundColor: Colors.white,
                                              child: Icon(
                                                Icons.favorite,
                                                color: Colors.red,
                                                size: 17,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '₹${price.toStringAsFixed(0)}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],

                // Product heading and sorting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Recommend for you',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Sort Products',
                      icon: const Icon(Icons.sort),
                      onSelected: (value) {
                        setState(() {
                          selectedSort = value;
                        });
                      },
                      itemBuilder: (context) {
                        return sortOptions.map((option) {
                          return PopupMenuItem<String>(
                            value: option,
                            child: Row(
                              children: [
                                if (selectedSort == option)
                                  const Icon(
                                    Icons.check,
                                    size: 18,
                                    color: Colors.black,
                                  ),
                                const SizedBox(width: 8),
                                Text(option),
                              ],
                            ),
                          );
                        }).toList();
                      },
                    ),
                    IconButton(
                      onPressed: () async {
                        final products = await productsFuture;

                        if (!mounted) return;

                        final categories = products
                            .map((product) =>
                                product['category']
                                    ?.toString()
                                    .trim() ??
                                '')
                            .where((category) =>
                                category.isNotEmpty)
                            .toSet()
                            .toList();

                        categories.sort();

                        openFilterDialog([
                          'All Categories',
                          ...categories,
                        ]);
                      },
                      icon: const Icon(Icons.filter_list),
                    ),
                  ],
                ),

                if (selectedSort != 'Recommended')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Sorted by: $selectedSort',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                // Main product grid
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

                    final products = (snapshot.data ?? [])
                        .where((product) {
                      return matchesFilters(
                        Map<String, dynamic>.from(product),
                      );
                    }).toList();

                    sortProducts(products);

                    if (products.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(25),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.search_off,
                                size: 45,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'No matching products found',
                              ),
                              TextButton(
                                onPressed: clearAllFilters,
                                child: const Text('Clear Filters'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      itemCount: products.length,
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
                            Map<String, dynamic>.from(products[index]);

                        final name =
                            product['name']?.toString() ?? 'Product';

                        final price = num.tryParse(
                              product['price']?.toString() ?? '',
                            ) ??
                            0;

                        final imageUrl =
                            product['image_url']?.toString() ?? '';

                        final productId = int.tryParse(
                              product['id'].toString(),
                            ) ??
                            0;

                        return ProductCard(
                          key: ValueKey(productId),
                          product: product,
                          productId: productId,
                          name: name,
                          price: '₹${price.toStringAsFixed(0)}',
                          imageUrl: imageUrl,
                          fallbackImage: getFallbackImage(name),
                          isWishlisted: wishlistIds.contains(productId),
                          onWishlistTap: () {
                            toggleWishlist(productId);
                          },
                          onTap: () {
                            openProductDetails(product);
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
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                const Icon(
                  Icons.home_outlined,
                  size: 27,
                ),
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


// Product card
class ProductCard extends StatefulWidget {
  final Map<String, dynamic> product;
  final int productId;
  final String name;
  final String price;
  final String imageUrl;
  final String? fallbackImage;

  final bool isWishlisted;
  final VoidCallback onWishlistTap;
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
    required this.isWishlisted,
    required this.onWishlistTap,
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

  // Buy Now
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
        // Product image and wishlist heart
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: widget.onTap,
                  child: Container(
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
                                  (context, child, progress) {
                                if (progress == null) {
                                  return child;
                                }

                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.black,
                                  ),
                                );
                              },
                              errorBuilder:
                                  (context, error, stack) {
                                return buildFallbackImage();
                              },
                            )
                          : buildFallbackImage(),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: widget.onWishlistTap,
                  child: Container(
                    height: 36,
                    width: 36,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.isWishlisted
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: widget.isWishlisted
                          ? Colors.red
                          : Colors.black,
                      size: 21,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Product name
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

        Text(
          widget.price,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        // Add to Cart or quantity selector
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
                      : const Text('Add to Cart'),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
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



