import 'package:flutter/material.dart';
import 'maps_flutter.dart'; // Ensure this file exists for your MapPickerScreen

class ShippingAddressScreen extends StatefulWidget {
  const ShippingAddressScreen({super.key});

  @override
  State<ShippingAddressScreen> createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  List<Map<String, dynamic>> addresses = [
    {
      "label": "Home",
      "address": "123 Green Valley, Road 5, Phnom Penh, Cambodia",
      "isDefault": true,
    },
    {
      "label": "Office",
      "address": "Vattanac Tower, Level 12, Monivong Blvd, Cambodia",
      "isDefault": false,
    },
  ];

  void _toggleDefault(int index) {
    setState(() {
      for (int i = 0; i < addresses.length; i++) {
        addresses[i]['isDefault'] = (i == index);
      }
    });
  }

  // Helper to get the currently selected address string
  String _getSelectedAddress() {
    final selected = addresses.firstWhere(
      (element) => element['isDefault'] == true,
      orElse: () => addresses[0],
    );
    return "${selected['label']}: ${selected['address']}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Shipping Address",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final item = addresses[index];
                return GestureDetector(
                  onTap: () => _toggleDefault(index),
                  child: _buildAddressCard(
                    index: index,
                    label: item['label'],
                    address: item['address'],
                    isDefault: item['isDefault'],
                    onDelete: () {
                      setState(() {
                        addresses.removeAt(index);
                      });
                    },
                  ),
                );
              },
            ),
          ),
          // Action Buttons Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: const BoxDecoration(color: Colors.white),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildAddAddressButton(),
                const SizedBox(height: 10),
                // --- THE APPLY BUTTON: Sends data back to Checkout ---
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E676),
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    if (addresses.isNotEmpty) {
                      Navigator.pop(context, _getSelectedAddress());
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    "Apply Selected Address",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard({
    required int index,
    required String label,
    required String address,
    required bool isDefault,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDefault ? const Color(0xFF00E676) : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Radio(
            value: true,
            groupValue: isDefault,
            activeColor: const Color(0xFF00E676),
            onChanged: (val) => _toggleDefault(index),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  address,
                  style: const TextStyle(color: Colors.grey, height: 1.4),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.grey),
            onSelected: (value) {
              if (value == 'delete')
                onDelete();
              else if (value == 'edit')
                _editAddress(index);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text("Edit")),
              const PopupMenuItem(
                value: 'delete',
                child: Text("Delete", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Add/Edit logic (Condensed for brevity, same as yours) ---
  void _addNewAddressSheet() {
    TextEditingController labelController = TextEditingController();
    TextEditingController addressController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Add New Address",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MapPickerScreen(),
                  ),
                );
                if (result != null)
                  setState(() => addressController.text = result);
              },
              icon: const Icon(Icons.map, color: Color(0xFF00E676)),
              label: const Text("Select from Map"),
            ),
            TextField(
              controller: labelController,
              decoration: const InputDecoration(labelText: "Label"),
            ),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: "Address Detail"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E676),
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                if (labelController.text.isNotEmpty) {
                  setState(
                    () => addresses.add({
                      "label": labelController.text,
                      "address": addressController.text,
                      "isDefault": false,
                    }),
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text(
                "Save Address",
                style: TextStyle(color: Colors.black),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _editAddress(int index) {
    TextEditingController labelController = TextEditingController(
      text: addresses[index]['label'],
    );
    TextEditingController addressController = TextEditingController(
      text: addresses[index]['address'],
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Address"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelController,
              decoration: const InputDecoration(labelText: "Label"),
            ),
            TextField(
              controller: addressController,
              decoration: const InputDecoration(labelText: "Address"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                addresses[index]['label'] = labelController.text;
                addresses[index]['address'] = addressController.text;
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _buildAddAddressButton() {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 50),
        side: const BorderSide(color: Color(0xFF00E676)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      onPressed: _addNewAddressSheet,
      icon: const Icon(Icons.add, color: Color(0xFF00E676)),
      label: const Text(
        "Add New Address",
        style: TextStyle(color: Color(0xFF00E676)),
      ),
    );
  }
}
