import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    home: PaymentMethodScreen(),
    debugShowCheckedModeBanner: false,
  ));
}

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String tempSelected = "PayPal";
  bool isProcessing = false;

  final List<Map<String, String>> methods = [
    {
      "name": "Apple Pay",
      "sub": "Secure biometric payment",
      "url": "https://upload.wikimedia.org/wikipedia/commons/b/b0/Apple_Pay_logo.png"
    },
    {
      "name": "Google Pay",
      "sub": "Fast checkout with Google",
      "url": "https://upload.wikimedia.org/wikipedia/commons/f/f2/Google_Pay_Logo.png"
    },
    {
      "name": "PayPal",
      "sub": "Fast & Secure",
      "url": "https://upload.wikimedia.org/wikipedia/commons/b/b5/PayPal.svg.png"
    },
    {
      "name": "Visa Card",
      "sub": "**** 4242",
      "url": "https://upload.wikimedia.org/wikipedia/commons/thumb/5/5e/Visa_Inc._logo.svg/2560px-Visa_Inc._logo.svg.png"
    },
  ];

  Future<void> _handlePayment() async {
    setState(() => isProcessing = true);

    // Simulate network communication with a payment gateway
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => isProcessing = false);
      
      // Navigate to a Success Screen instead of just popping
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SuccessScreen(method: tempSelected),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Select Payment",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: methods.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _methodTile(
                  methods[index]["name"]!,
                  methods[index]["sub"]!,
                  methods[index]["url"]!,
                );
              },
            ),
          ),
          _bottomActionButton(),
        ],
      ),
    );
  }

  Widget _methodTile(String name, String sub, String url) {
    bool isMe = tempSelected == name;
    return GestureDetector(
      onTap: () => setState(() => tempSelected = name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMe ? const Color(0xFF1DE9B6) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 35,
              padding: const EdgeInsets.all(4),
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => const Icon(Icons.payment),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(sub, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                ],
              ),
            ),
            Icon(
              isMe ? Icons.check_circle : Icons.radio_button_off,
              color: isMe ? const Color(0xFF1DE9B6) : Colors.grey.shade300,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomActionButton() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1DE9B6),
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            elevation: 0,
          ),
          onPressed: isProcessing ? null : _handlePayment,
          child: isProcessing
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                )
              : Text("Pay with $tempSelected",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

// --- NEW SUCCESS SCREEN ---
class SuccessScreen extends StatelessWidget {
  final String method;
  const SuccessScreen({super.key, required this.method});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, color: Color(0xFF1DE9B6), size: 100),
            const SizedBox(height: 20),
            const Text("Payment Successful!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Your transaction via $method was completed.",
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 40),
            TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const PaymentMethodScreen()),
              ),
              child: const Text("Back to Shopping", style: TextStyle(color: Color(0xFF1DE9B6))),
            ),
          ],
        ),
      ),
    );
  }
}