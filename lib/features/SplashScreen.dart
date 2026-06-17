import 'package:flutter/material.dart';

class SplashScrreen extends StatelessWidget {
  const SplashScrreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Menyiapkan dashboard...',
              style: TextStyle(color: Colors.grey),
            )
          ],
        ),
      ),
    );
  }
}
