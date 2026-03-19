import 'dart:async';
import 'package:flutter/material.dart';
import 'product_details.dart';
import 'user_profile&setting.dart';
import 'my_shipping_card.dart';
import 'save_page.dart';
import 'search_and_filter.dart';
import 'cleanser_page.dart';
import 'serums_page.dart';

class SkinStoreHome extends StatefulWidget {
  const SkinStoreHome({super.key});

  @override
  State<SkinStoreHome> createState() => _SkinStoreHomeState();
}

class _SkinStoreHomeState extends State<SkinStoreHome> {
  String selectedCategory = "All Products";
  int _selectedIndex = 0;

  // --- NEW: Cart Counter State ---
  int _cartItemCount = 0;

  final PageController _bannerController = PageController(initialPage: 0);
  int _currentBannerPage = 0;
  Timer? _timer;

  final List<Map<String, String>> banners = [
    {
      "title": "SUMMER SALE",
      "subtitle": "Get 20% Off SPF",
      "image":
          "https://i.pinimg.com/1200x/09/7f/6f/097f6f5902cf7190b858a1bd14bd5a75.jpg",
    },
    {
      "title": "NEW ARRIVALS",
      "subtitle": "Organic Serums",
      "image":
          "https://i.pinimg.com/736x/4b/ff/55/4bff5517e2d19250230f2d01d69d9896.jpg",
    },
    {
      "title": "NIGHT CARE",
      "subtitle": "Buy 1 Get 1 Free",
      "image":
          "https://i.pinimg.com/1200x/1a/90/fd/1a90fde6104e0dd84d87e6ae30c422f3.jpg",
    },
  ];

  final List<Map<String, String>> allProducts = [
    {
      "title": "Glow Vitamin C Serum",
      "price": "\$12.89",
      "rating": "4.8",
      "image":
          "https://i.pinimg.com/736x/b4/00/bd/b400bd397abcfd369d13d6d20a6cc84a.jpg",
      "category": "Serums",
    },
    {
      "title": "Hydrating Gel Cleanser",
      "price": "\$22.00",
      "rating": "4.9",
      "image":
          "https://i.pinimg.com/1200x/8b/7e/60/8b7e60fc50344ce035b266868f87410e.jpg",
      "category": "Cleansers",
    },
    {
      "title": "Sun Protection SPF 50",
      "price": "\$28.00",
      "rating": "4.7",
      "image":
          "https://i.pinimg.com/736x/65/f4/2e/65f42e2dfef538958fb1f9394c2b5a2c.jpg",
      "category": "All Products",
    },
    {
      "title": " ToneBalancing Toner",
      "price": "\$18.00",
      "rating": "4.6",
      "image":
          "https://i.pinimg.com/1200x/ab/2e/ad/ab2eadf101458c5f09376c033d8c5163.jpg",
      "category": "All Products",
    },
  ];

  // --- NEW: Add to Cart Logic ---
  void _addToCart(Map<String, String> product) {
    setState(() {
      // Parse "$34.00" string to double 34.0
      double priceValue = double.parse(product['price']!.replaceAll('\$', ''));

      globalCartItems.add({
        'name': product['title'],
        'price': priceValue,
        'image': product['image'],
      });
    });
    // Visual feedback
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Item added to bag!'),
        duration: Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentBannerPage < banners.length - 1) {
        _currentBannerPage++;
      } else {
        _currentBannerPage = 0;
      }

      if (_bannerController.hasClients) {
        _bannerController.animateToPage(
          _currentBannerPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'GEN STORE',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [_buildCartBadge(), const SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome back,',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const Text(
              'Discover your glow',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Category Chips
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildCategoryChip("All Products", Icons.auto_awesome),
                  _buildCategoryChip("Cleansers", Icons.opacity),
                  _buildCategoryChip("Serums", Icons.science_outlined),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Banner Slider
            Column(
              children: [
                SizedBox(
                  height: 160,
                  child: PageView.builder(
                    controller: _bannerController,
                    onPageChanged: (index) =>
                        setState(() => _currentBannerPage = index),
                    itemCount: banners.length,
                    itemBuilder: (context, index) =>
                        _buildBannerItem(banners[index]),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    banners.length,
                    (index) => _buildIndicator(index),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),
            _buildSectionHeader('Featured Products'),
            const SizedBox(height: 15),

            // Product Grid
            allProducts.isEmpty
                ? const Center(child: Text("No products found"))
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: allProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 0.75,
                        ),
                    itemBuilder: (context, index) =>
                        _buildProductCard(allProducts[index]),
                  ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- UI HELPER METHODS ---

  Widget _buildBannerItem(Map<String, String> banner) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        image: DecorationImage(
          image: NetworkImage(banner['image']!),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: LinearGradient(
            colors: [Colors.black.withOpacity(0.7), Colors.transparent],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              banner['title']!,
              style: const TextStyle(
                color: Colors.greenAccent,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Text(
              banner['subtitle']!,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const Text(
              'Shop our new collection',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: _currentBannerPage == index ? 20 : 8,
      decoration: BoxDecoration(
        color: _currentBannerPage == index
            ? Colors.green
            : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildCategoryChip(String label, IconData icon) {
    bool isSelected = selectedCategory == label;
    return GestureDetector(
      onTap: () async {
        // Added async here
        setState(() => selectedCategory = label);

        if (label == "Cleansers") {
          // Wait for the user to come back from CleansersPage
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CleansersPage()),
          );
          // Once they are back, reset the selection to All Products
          setState(() => selectedCategory = "All Products");
        } else if (label == "Serums") {
          // Wait for the user to come back from SerumsPage
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SerumsPage()),
          );
          // Once they are back, reset the selection to All Products
          setState(() => selectedCategory = "All Products");
        } else if (label == "All Products") {
          // If they click All Products while already on Home, just refresh
          setState(() => selectedCategory = "All Products");
        }
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.greenAccent[400] : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade100,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.black : Colors.black87,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, String> product) {
    return GestureDetector(
      // --- NEW: Navigation Logic ---
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetails(
              title: product['title']!,
              image: product['image']!,
              price: product['price']!,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: DecorationImage(
                      image: NetworkImage(product['image']!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: GestureDetector(
                    // Stop propagation so clicking the '+' doesn't open details
                    onTap: () => _addToCart(product),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            product['title']!,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 1,
          ),
          Text(
            product['price']!,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        // const Text(
        //   'See All',
        //   style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        // ),
      ],
    );
  }

  // --- UPDATED: Click opens ShoppingBagPage ---
  Widget _buildCartBadge() {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_bag_outlined, color: Colors.black),
          onPressed: () async {
            // Wait for user to return from Bag Page to refresh the home screen counter
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ShoppingBagPage()),
            );
            setState(() {});
          },
        ),
        if (globalCartItems.isNotEmpty)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${globalCartItems.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.green,
          unselectedItemColor: Colors.grey,
          currentIndex: _selectedIndex,
          onTap: (index) {
            if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchResultsScreen(),
                ),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SavedPage()),
              );
            } else if (index == 3) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const UserProfile()),
              );
            } else {
              setState(() => _selectedIndex = index);
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_outlined),
              activeIcon: Icon(Icons.search),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border_outlined),
              activeIcon: Icon(Icons.favorite),
              label: 'Saved',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
