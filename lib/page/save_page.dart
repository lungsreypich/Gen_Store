import 'package:flutter/material.dart';
import 'my_shipping_card.dart'; // Contains globalFavoriteItems and globalCartItems
import 'product_details.dart';

class SavedPage extends StatefulWidget {
  const SavedPage({super.key});

  @override
  State<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends State<SavedPage> {
  // Helper to clear the entire wishlist with a confirmation dialog
  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Clear Wishlist?"),
          content: const Text(
            "Are you sure you want to remove all saved items?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                setState(() => globalFavoriteItems.clear());
                Navigator.pop(context);
              },
              child: const Text(
                "Clear All",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Saved Items",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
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
        // --- CLEAR ALL BUTTON ---
        actions: [
          if (globalFavoriteItems.isNotEmpty)
            TextButton(
              onPressed: _showClearAllDialog,
              child: const Text(
                "Clear All",
                style: TextStyle(
                  color: Color(0xFFE96E94),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: globalFavoriteItems.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                    itemCount: globalFavoriteItems.length,
                    itemBuilder: (context, index) {
                      final item = globalFavoriteItems[index];
                      return _buildGridItem(item, index);
                    },
                  ),
                ),
                _buildAddAllButton(),
              ],
            ),
    );
  }

  Widget _buildGridItem(Map<String, dynamic> item, int index) {
    String displayPrice = item['price'].toString().contains('\$')
        ? item['price'].toString()
        : "\$${item['price']}";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetails(
              title: item['name'],
              image: item['image'],
              price: displayPrice,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  image: DecorationImage(
                    image: NetworkImage(item['image']),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () =>
                      setState(() => globalFavoriteItems.removeAt(index)),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Color(0xFFE96E94),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "BRAND NAME",
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item['name'],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            displayPrice,
            style: const TextStyle(
              color: Color(0xFFE96E94),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddAllButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: ElevatedButton.icon(
        onPressed: () {
          setState(() {
            for (var item in globalFavoriteItems) {
              double priceValue =
                  double.tryParse(
                    item['price'].toString().replaceAll('\$', ''),
                  ) ??
                  0.0;
              int existingIndex = globalCartItems.indexWhere(
                (c) => c['name'] == item['name'],
              );

              if (existingIndex != -1) {
                globalCartItems[existingIndex]['quantity'] += 1;
              } else {
                globalCartItems.add({
                  'name': item['name'],
                  'image': item['image'],
                  'price': priceValue,
                  'quantity': 1,
                });
              }
            }
            // Move standard: clear favorites after successful move to bag
            globalFavoriteItems.clear();
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("All items moved to your bag!"),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        icon: const Icon(Icons.shopping_bag, color: Colors.white),
        label: Text(
          "Add all to Cart (${globalFavoriteItems.length})",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE96E94),
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            "Your wishlist is empty",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
