import 'package:flutter/material.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart'; // Add this package

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  List<Map<String, dynamic>> paymentMethods = [];

  // --- PAYPAL CONFIGURATION ---
  // Replace these with your actual Sandbox Client ID and Secret from PayPal Developer Portal
  final String _paypalClientId = "YOUR_SANDBOX_CLIENT_ID";
  final String _paypalSecret = "YOUR_SANDBOX_SECRET";

  void _toggleDefault(int index) {
    setState(() {
      for (int i = 0; i < paymentMethods.length; i++) {
        paymentMethods[i]['isDefault'] = (i == index);
      }
    });
  }

  String _getSelectedPayment() {
    if (paymentMethods.isEmpty) return "No Payment Method";
    final selected = paymentMethods.firstWhere(
      (element) => element['isDefault'] == true,
      orElse: () => paymentMethods[0],
    );
    return selected['type'] == "PayPal"
        ? "PayPal (${selected['email']})"
        : "${selected['type']} (${selected['number'].toString().split(' ').last})";
  }

  // This function handles the PayPal Sandbox flow
  void _payWithPayPal() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) => PaypalCheckoutView(
          sandboxMode: true, // Set to true for Sandbox
          clientId: _paypalClientId,
          secretKey: _paypalSecret,
          note: "Contact us for any questions on your order.",
          onSuccess: (Map params) async {
            // This is called when the sandbox payment is successful
            setState(() {
              bool isFirst = paymentMethods.isEmpty;
              paymentMethods.add({
                "type": "PayPal",
                "email":
                    "sandbox-user@example.com", // Usually fetched from params
                "isDefault": isFirst,
                "icon": Icons.account_balance_wallet,
              });
            });
            Navigator.pop(context);
          },
          onError: (error) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("PayPal Error: $error")));
          },
          onCancel: () => print('Cancelled'),
          transactions: const [
            {
              "amount": {
                "total": '10.00',
                "currency": "USD",
                "details": {
                  "subtotal": '10.00',
                  "shipping": '0',
                  "shipping_discount": 0,
                },
              },
              "description": "Payment for your order.",
              "item_list": {
                "items": [
                  {
                    "name": "Order Item",
                    "quantity": 1,
                    "price": '10.00',
                    "currency": "USD",
                  },
                ],
              },
            },
          ],
        ),
      ),
    );
  }

  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.credit_card, color: Colors.blue),
            title: const Text("Add Credit Card"),
            onTap: () {
              Navigator.pop(context);
              _addNewCardSheet();
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.account_balance_wallet,
              color: Colors.indigo,
            ),
            title: const Text("Connect PayPal Sandbox"),
            onTap: () {
              Navigator.pop(context);
              _payWithPayPal();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ... (Keep your existing _addNewCardSheet and _buildPaymentCard logic here) ...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Payment Methods",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: paymentMethods.isEmpty
                ? const Center(child: Text("No payment methods added yet."))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: paymentMethods.length,
                    itemBuilder: (context, index) {
                      final item = paymentMethods[index];
                      return GestureDetector(
                        onTap: () => _toggleDefault(index),
                        child: _buildPaymentCard(
                          index: index,
                          type: item['type'],
                          number: item['type'] == "PayPal"
                              ? item['email']
                              : item['number'],
                          isDefault: item['isDefault'],
                          icon: item['icon'],
                          onDelete: () {
                            setState(() {
                              paymentMethods.removeAt(index);
                              if (item['isDefault'] &&
                                  paymentMethods.isNotEmpty) {
                                paymentMethods[0]['isDefault'] = true;
                              }
                            });
                          },
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            color: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    side: const BorderSide(color: Color(0xFF00E676)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _showAddOptions,
                  icon: const Icon(Icons.add, color: Color(0xFF00E676)),
                  label: const Text(
                    "Add New Method",
                    style: TextStyle(
                      color: Color(0xFF00E676),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: paymentMethods.isEmpty
                        ? Colors.grey
                        : const Color(0xFF00E676),
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: paymentMethods.isEmpty
                      ? null
                      : () => Navigator.pop(context, _getSelectedPayment()),
                  child: const Text(
                    "Use Selected Method",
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

  // Re-using your card builder with a small tweak for types
  Widget _buildPaymentCard({
    required int index,
    required String type,
    required String number,
    required bool isDefault,
    required IconData icon,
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
        children: [
          Radio(
            value: true,
            groupValue: isDefault,
            activeColor: const Color(0xFF00E676),
            onChanged: (val) => _toggleDefault(index),
          ),
          const SizedBox(width: 8),
          Icon(icon, color: isDefault ? const Color(0xFF00E676) : Colors.black),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(number, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  // (Keep your existing _addNewCardSheet code here)
  void _addNewCardSheet() {
    /* ... unchanged ... */
  }
}
