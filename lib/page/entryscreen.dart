import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'Register_screen.dart';

class EntryScreen extends StatelessWidget {
  const EntryScreen({super.key});

  static const String _bgImageUrl =
      'https://i.pinimg.com/736x/5c/e8/5d/5ce85d244551a34b161442dec550d9e7.jpg';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _BackgroundLayer(imageUrl: _bgImageUrl),
          const _MainContent(), // Combined Title and Buttons
        ],
      ),
    );
  }
}

/// 1. Background Layer
class _BackgroundLayer extends StatelessWidget {
  final String imageUrl;
  const _BackgroundLayer({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.4),
            BlendMode.darken,
          ),
        ),
      ),
    );
  }
}

/// 2. Centered Content (Title + Buttons)
class _MainContent extends StatelessWidget {
  const _MainContent();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Shrinks column to fit content
          children: [
            Text(
              'GEN STORE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 35,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                height: 1.2,
              ),
            ),
            SizedBox(height: 15),
            Text(
              'Discover the best skincare products tailored for you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16,
                height: 1.3,
              ),
            ),
            SizedBox(height: 30), // Space between text and buttons
            _CustomButton(
              label: 'Login',
              color: Colors.green,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LogScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
            _CustomButton(
              label: 'Sign Up',
              color: Colors.grey,
              isOutlined: true,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RegisterScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 3. Reusable Styled Button
class _CustomButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;
  final bool isOutlined;

  const _CustomButton({
    required this.label,
    required this.color,
    required this.onPressed,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: isOutlined ? 0 : 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: isOutlined
              ? const BorderSide(color: Colors.white, width: 1.5)
              : null,
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
