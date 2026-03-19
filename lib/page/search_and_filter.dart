import 'package:flutter/material.dart';
import 'my_shipping_card.dart'; // Contains globalCartItems and globalFavoriteItems
import 'save_page.dart';

// --- CONSTANTS ---
class AppColors {
  static const Color primaryGreen = Color(0xFF00E676);
  static const Color bgColor = Color(0xFFFBFBFB);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textGrey = Colors.black54;
}

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final List<Map<String, dynamic>> allProducts = [
    {
      "name": "Hydrating Serum",
      "price": "28.00",
      "category": "Serums",
      "img":
          "https://i.pinimg.com/736x/c4/d1/2b/c4d12b490d6b59e7dd8acef3118dc946.jpg",
      "desc": "A lightweight serum that deeply hydrates and plumps the skin.",
    },
    {
      "name": "Vitamin C Cleanser",
      "price": "15.50",
      "category": "Cleansers",
      "img":
          "https://i.pinimg.com/1200x/6c/c5/6e/6cc56edd3ee6e0684e010fb388eb351e.jpg",
      "desc":
          "Brightening cleanser that removes impurities without stripping moisture.",
    },
    {
      "name": "Face Repair Cream",
      "price": "32.00",
      "category": "Moisturizers",
      "img":
          "https://i.pinimg.com/1200x/dd/2d/e3/dd2de30a9ed35afab051480b4e21c040.jpg",
      "desc":
          "Rich cream designed to repair the skin barrier and lock in nutrients.",
    },
    {
      "name": "Niacinamide Tonic",
      "price": "22.00",
      "category": "Serums",
      "img":
          "https://i.pinimg.com/1200x/02/89/d1/0289d1a00dee37cebd71c56c263f37ce.jpg",
      "desc": "Refines pore appearance and balances oil production.",
    },
  ];

  // List that holds the products shown on screen
  List<Map<String, dynamic>> _foundProducts = [];

  @override
  void initState() {
    _foundProducts = allProducts;
    super.initState();
  }

  // --- SEARCH LOGIC ---
  void _runFilter(String enteredKeyword) {
    List<Map<String, dynamic>> results = [];
    if (enteredKeyword.isEmpty) {
      // If the search bar is empty, display all products
      results = allProducts;
    } else {
      // Filter by name or category
      results = allProducts
          .where(
            (user) =>
                user["name"].toLowerCase().contains(
                  enteredKeyword.toLowerCase(),
                ) ||
                user["category"].toLowerCase().contains(
                  enteredKeyword.toLowerCase(),
                ),
          )
          .toList();
    }

    setState(() {
      _foundProducts = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.bgColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'GEN STORE',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _foundProducts.isNotEmpty
                ? _buildProductGrid()
                : _buildNoResultsView(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: (value) =>
            _runFilter(value), // Calls filter logic on every change
        decoration: InputDecoration(
          hintText: "Search skincare...",
          prefixIcon: const Icon(Icons.search, color: AppColors.primaryGreen),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildNoResultsView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            "No products found",
            style: TextStyle(fontSize: 18, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _foundProducts.length,
      itemBuilder: (context, index) =>
          ProductCard(product: _foundProducts[index]),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Hero(
              tag: product['name'],
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: NetworkImage(product['img']),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product['name'],
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            "\$${product['price']}",
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  bool get isSaved =>
      globalFavoriteItems.any((item) => item['name'] == widget.product['name']);

  void _toggleSave() {
    setState(() {
      if (isSaved) {
        globalFavoriteItems.removeWhere(
          (item) => item['name'] == widget.product['name'],
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Removed from Favorites")));
      } else {
        globalFavoriteItems.add({
          'name': widget.product['name'],
          'image': widget.product['img'],
          'price': widget.product['price'],
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Added to Favorites"),
            backgroundColor: Color(0xFFE96E94),
          ),
        );
      }
    });
  }

  void _addToCart() {
    setState(() {
      int index = globalCartItems.indexWhere(
        (item) => item['name'] == widget.product['name'],
      );

      if (index != -1) {
        globalCartItems[index]['quantity'] += _quantity;
      } else {
        globalCartItems.add({
          'name': widget.product['name'],
          'image': widget.product['img'],
          'price': double.parse(widget.product['price']),
          'quantity': _quantity,
          'category': widget.product['category'],
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Added $_quantity ${widget.product['name']} to bag"),
        backgroundColor: AppColors.primaryGreen,
        action: SnackBarAction(
          label: "GO TO BAG",
          textColor: Colors.white,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ShoppingBagPage()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroImage(context),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product['category'].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.product['name'],
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "\$${widget.product['price']}",
                        style: const TextStyle(
                          fontSize: 24,
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        "Quantity",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      _buildQuantitySelector(),
                      const SizedBox(height: 25),
                      Text(
                        widget.product['desc'],
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 16,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Align(alignment: Alignment.bottomCenter, child: _buildBottomBar()),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove),
            onPressed: () => setState(() {
              if (_quantity > 1) _quantity--;
            }),
          ),
          Text(
            "$_quantity",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => setState(() => _quantity++),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage(BuildContext context) {
    return Stack(
      children: [
        Hero(
          tag: widget.product['name'],
          child: Image.network(
            widget.product['img'],
            height: 450,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 50,
          left: 20,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggleSave,
            child: Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                isSaved ? Icons.favorite : Icons.favorite_border,
                color: isSaved ? Colors.red : Colors.grey,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: ElevatedButton(
              onPressed: _addToCart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                minimumSize: const Size(0, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                "ADD TO CART",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
