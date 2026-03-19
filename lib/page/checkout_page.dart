import 'package:flutter/material.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';

List globalCartItems = ["Serum", "Cleanser"];

class CheckoutPage extends StatefulWidget {
  final double subtotal;

  const CheckoutPage({super.key, required this.subtotal});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController _promoController = TextEditingController();

  String userName = "Porpor";
  String userAddress = "RUPP, Russian Blvd, Phnom Penh";
  String selectedMethod = "PayPal";
  double discount = 0;

  // WARNING: In a real app, move these to a secure backend or environment variables
  final String clientId =
      "AX8ku5qQmqy_P1y_BVwGVbDWoxC0u2e9ycUKmBEmLoIs8usTITI7qM7ebx6bL__ITTRVgCMq4RQutYu4";
  final String secretKey =
      "EJLoev9lmI_1j5hXxVRDPn4_S3OUDJqeF7eMgLyezx1mP7Gui9woSYOD01jNzozYR4GWReYwn1fAePgy";

  void applyPromo() {
    if (_promoController.text.toUpperCase() == "FLUTTER20") {
      setState(() => discount = widget.subtotal * 0.20);
    } else {
      setState(() => discount = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid Promo Code"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void startPaypalPayment() {
    // Standard Calculations
    double currentSubtotal = widget.subtotal - discount;
    double shipping = 10.0;
    double tax = currentSubtotal * 0.08;
    double total = currentSubtotal + shipping + tax;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (BuildContext context) => PaypalCheckoutView(
          sandboxMode: true, // Set to false for production
          clientId: clientId,
          secretKey: secretKey,
          transactions: [
            {
              "amount": {
                "total": total.toStringAsFixed(2),
                "currency": "USD",
                "details": {
                  "subtotal": currentSubtotal.toStringAsFixed(2),
                  "shipping": shipping.toStringAsFixed(2),
                  "tax": tax.toStringAsFixed(2),
                },
              },
              "description": "Payment for Beauty Package.",
              "item_list": {
                "items": [
                  {
                    "name": "Beauty Package Items",
                    "quantity": 1,
                    "price": currentSubtotal.toStringAsFixed(2),
                    "currency": "USD",
                  },
                ],
                // Shipping address helps PayPal verify the user
                "shipping_address": {
                  "recipient_name": userName,
                  "line1": userAddress,
                  "line2": "",
                  "city": "Phnom Penh",
                  "country_code": "KH",
                  "postal_code": "12000",
                  "state": "PP",
                },
              },
            },
          ],
          note: "Contact us for any questions on your order.",
          onSuccess: (Map params) async {
            // Log for debugging
            print("onSuccess: $params");
            globalCartItems.clear();

            // Pop the PayPal view first
            Navigator.pop(context);
            showResultDialog(true, total);
          },
          onError: (error) {
            print("onError: $error");
            showResultDialog(false, 0);
          },
          onCancel: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  // ... (Rest of your helper methods like editAddress, showPaymentPicker, handlePayment)

  void handlePayment() {
    if (selectedMethod == "PayPal") {
      startPaypalPayment();
    } else {
      confirmCashOrder();
    }
  }

  void confirmCashOrder() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Order"),
        content: const Text("Pay with Cash on Delivery?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              showResultDialog(true, 0);
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  void showResultDialog(bool success, double total) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(success ? "Order Success" : "Payment Failed"),
        content: success
            ? Text("Total Paid: \$${total.toStringAsFixed(2)}")
            : const Text("Something went wrong or payment was declined."),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              if (success) Navigator.pop(context); // Return to Shop
            },
            child: const Text("Continue"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double currentSubtotal = widget.subtotal - discount;
    double shipping = 10;
    double tax = currentSubtotal * 0.08;
    double total = currentSubtotal + shipping + tax;

    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: SingleChildScrollView(
        // Added scroll for small screens
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.location_on),
                title: Text(userName),
                subtitle: Text(userAddress),
                trailing: TextButton(
                  onPressed: () {},
                  child: const Text("Change"),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.payment),
                title: Text(selectedMethod),
                trailing: TextButton(
                  onPressed: () {},
                  child: const Text("Change"),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _promoController,
                decoration: InputDecoration(
                  labelText: "Promo Code",
                  suffixIcon: TextButton(
                    onPressed: applyPromo,
                    child: const Text("Apply"),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              summaryRow("Subtotal", widget.subtotal),
              if (discount > 0) summaryRow("Discount", -discount),
              summaryRow("Shipping", shipping),
              summaryRow("Tax", tax),
              const Divider(),
              summaryRow("Total", total, isBold: true),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: handlePayment,
                  child: Text(
                    selectedMethod == "PayPal"
                        ? "Pay \$${total.toStringAsFixed(2)} with PayPal"
                        : "Confirm Order",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget summaryRow(String title, double value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          "\$${value.toStringAsFixed(2)}",
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
