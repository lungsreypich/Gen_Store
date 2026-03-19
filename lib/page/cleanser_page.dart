import 'package:flutter/material.dart';
import 'product_details.dart';

class CleansersPage extends StatefulWidget {
  const CleansersPage({super.key});

  @override
  State<CleansersPage> createState() => _CleansersPageState();
}

class _CleansersPageState extends State<CleansersPage> {
  // 1. Controller for the search field
  final TextEditingController _searchController = TextEditingController();

  // Your data list
  final List<Map<String, String>> allCleansers = const [
    {
      "title": "Hydrating Gel Cleanser",
      "subtitle": "Moisture boost wash",
      "price": "\$22.00",
      "image":
          "https://i.pinimg.com/1200x/de/02/55/de025520655e8aa7bd9c65d4c79cd64c.jpg",
      "type": "Dry Skin",
    },
    {
      "title": "Foaming Oat Wash",
      "subtitle": "Oil balancing base",
      "price": "\$18.50",
      "image":
          "https://i.pinimg.com/1200x/4d/4a/88/4d4a88ecbd5c844b55a21bec694769de.jpg",
      "type": "Sensitive",
    },
    {
      "title": "Salicylic Acid Cleanser",
      "subtitle": "Deep pore purifier",
      "price": "\$25.00",
      "image":
          "https://i.pinimg.com/1200x/63/08/0d/63080dbd097e44141ba541dc83be540c.jpg",
      "type": "Oily Skin",
    },
    {
      "title": "Milky Oil Cleanser",
      "subtitle": "Super erases makeup",
      "price": "\$30.09",
      "image":
          "https://i.pinimg.com/1200x/64/37/7c/64377cb948dd81c4297adf35b166c985.jpg",
      "type": "Makeup Remover",
    },
  ];

  // 2. This list will hold the products currently being shown
  List<Map<String, String>> filteredCleansers = [];

  @override
  void initState() {
    super.initState();
    // Initially, show all products
    filteredCleansers = allCleansers;
  }

  // 3. Search logic function
  void _runFilter(String enteredKeyword) {
    List<Map<String, String>> results = [];
    if (enteredKeyword.isEmpty) {
      // if search field is empty, show all
      results = allCleansers;
    } else {
      // filter by title (case-insensitive)
      results = allCleansers
          .where(
            (item) => item["title"]!.toLowerCase().contains(
              enteredKeyword.toLowerCase(),
            ),
          )
          .toList();
    }

    // Refresh the UI
    setState(() {
      filteredCleansers = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'CLEANSERS',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            fontSize: 24,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Search Bar ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => _runFilter(value), // Filter as you type
              decoration: InputDecoration(
                hintText: "Search your favorite cleanser...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                // Clear button appears only when typing
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _runFilter('');
                        },
                      )
                    : const Icon(Icons.tune, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(25, 10, 20, 5),
            child: Text(
              "SHOWING ${filteredCleansers.length} PRODUCTS",
              style: TextStyle(
                color: Colors.grey[500],
                fontWeight: FontWeight.bold,
                fontSize: 10,
                letterSpacing: 1.1,
              ),
            ),
          ),

          // --- Product Grid ---
          Expanded(
            child: filteredCleansers.isNotEmpty
                ? GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredCleansers.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.72,
                        ),
                    itemBuilder: (context, index) {
                      final product = filteredCleansers[index];
                      return _buildProductCard(context, product);
                    },
                  )
                : const Center(
                    child: Text(
                      "No products found",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ... _buildProductCard remains the same as your previous code ...
  Widget _buildProductCard(BuildContext context, Map<String, String> product) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductDetails(
            title: product['title']!,
            image: product['image']!,
            price: product['price']!,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: 15,
              right: 15,
              child: Icon(
                Icons.favorite_border,
                size: 20,
                color: Colors.black54,
              ),
            ),
            Positioned(
              top: 15,
              left: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  product['type']!.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Expanded(
                    child: Center(
                      child: Image.network(
                        product['image']!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product['title']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product['subtitle'] ?? "",
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product['price']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1A1A1A),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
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
