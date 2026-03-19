import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'product_details.dart';

class SerumsPage extends StatefulWidget {
  const SerumsPage({super.key});

  @override
  State<SerumsPage> createState() => _SerumsPageState();
}

class _SerumsPageState extends State<SerumsPage> {
  // 1. Controller and List for filtering
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredSerums = [];

  final List<Map<String, dynamic>> allSerums = [
    {
      "title": "Vitamin C Glow",
      "subtitle": "Brightening Serum",
      "price": "\$32.00",
      "image":
          "https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&q=80&w=400",
      "bgColor": const Color(0xFFFFE5E5),
      "isTall": true,
    },
    {
      "title": "Aqua Hydration",
      "subtitle": "Hyaluronic Acid",
      "price": "\$28.50",
      "image":
          "https://i.pinimg.com/736x/5c/26/d5/5c26d59a74a3759aa8c62364e98b37eb.jpg",
      "bgColor": const Color(0xFFF3E9DD),
      "isTall": false,
    },
    {
      "title": "Night Renewal",
      "subtitle": "Retinol Complex",
      "price": "\$45.00",
      "image":
          "https://images.unsplash.com/photo-1601049541289-9b1b7bbbfe19?auto=format&fit=crop&q=80&w=400",
      "bgColor": const Color(0xFFD9E8F5),
      "isTall": false,
    },
    {
      "title": "BHA Exfoliator",
      "subtitle": "Pore Tightening",
      "price": "\$24.00",
      "image":
          "https://images.unsplash.com/photo-1556229010-6c3f2c9ca5f8?auto=format&fit=crop&q=80&w=400",
      "bgColor": const Color(0xFFE2F0D9),
      "isTall": true,
    },
    {
      "title": "Rosehip Oil",
      "subtitle": "Organic Extract",
      "price": "\$38.00",
      "image":
          "https://images.unsplash.com/photo-1598440947619-2c35fc9aa908?auto=format&fit=crop&q=80&w=400",
      "bgColor": const Color(0xFFFDE2FF),
      "isTall": false,
    },
    {
      "title": "Niacinamide 10%",
      "subtitle": "Texture Control",
      "price": "\$20.00",
      "image":
          "https://images.unsplash.com/photo-1612817288484-6f916006741a?auto=format&fit=crop&q=80&w=400",
      "bgColor": const Color(0xFFE0F7FA),
      "isTall": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Initialize the filtered list with all serums
    _filteredSerums = allSerums;
  }

  // 2. Search Logic
  void _filterSerums(String query) {
    setState(() {
      _filteredSerums = allSerums
          .where(
            (serum) =>
                serum['title'].toLowerCase().contains(query.toLowerCase()) ||
                serum['subtitle'].toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: _buildAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 10, 20, 15),
            child: Text(
              "Found ${_filteredSerums.length} Results",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
          ),
          Expanded(
            child: _filteredSerums.isEmpty
                ? const Center(child: Text("No serums match your search."))
                : MasonryGridView.count(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    itemCount: _filteredSerums.length,
                    itemBuilder: (context, index) {
                      return _buildStaggeredCard(_filteredSerums[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextField(
        controller: _searchController,
        onChanged: _filterSerums, // Call filter on every keystroke
        decoration: InputDecoration(
          hintText: 'Search for serums...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: const Icon(Icons.search, color: Colors.green),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    _filterSerums('');
                  },
                )
              : const Icon(Icons.tune, color: Colors.grey),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50.0),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ... (Keep your existing _buildStaggeredCard and _buildAppBar methods)
  // Just ensure _buildStaggeredCard uses 'product' passed from the new list
  Widget _buildStaggeredCard(Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetails(
              title: product['title'],
              image: product['image'],
              price: product['price'],
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: product['bgColor'],
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  product['image'],
                  height: product['isTall'] ? 180 : 130,
                  width: 110,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['title'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product['subtitle'],
                    style: TextStyle(
                      color: Colors.black.withOpacity(0.5),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product['price'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 16,
                          color: Colors.black,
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

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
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
        'SERUMS',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          fontSize: 24,
        ),
      ),
    );
  }
}
