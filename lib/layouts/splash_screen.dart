import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 10, 44, 71),
              Color(0xFF080B10),
              Color.fromARGB(255, 12, 18, 29),
            ],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Faint icon pattern texture (top ~55% only)
            const Positioned.fill(
              child: IgnorePointer(
                child: _IconPattern(),
              ),
            ),
            // Main content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2A3A),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(Icons.store, size: 52, color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'PIRLO_APP',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kelola Usahamu, Tumbuh Bersama',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const Spacer(flex: 4),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => context.go('/register'),
                        child: const Text('Mulai Sekarang', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => context.go('/login'),
                        child: const Text('Masuk', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconPattern extends StatelessWidget {
  const _IconPattern();

  static const _icons = [
    Icons.store_outlined,
    Icons.book_outlined,
    Icons.settings_outlined,
    Icons.bar_chart_outlined,
    Icons.laptop_outlined,
    Icons.phone_outlined,
    Icons.shopping_bag_outlined,
    Icons.receipt_long_outlined,
    Icons.badge_outlined,
    Icons.trending_up_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final patternHeight = size.height * 0.55;
    const iconSize = 30.0;
    const cols = 5;
    const rows = 6;
    const hSpacing = 72.0;
    const vSpacing = 56.0;

    final random = Random(42);

    return ClipRect(
      child: SizedBox(
        height: patternHeight,
        child: OverflowBox(
          maxWidth: size.width,
          maxHeight: patternHeight,
          child: Stack(
            children: [
              for (int row = 0; row < rows; row++)
                for (int col = 0; col < cols; col++)
                  Positioned(
                    left: col * hSpacing + (row.isOdd ? hSpacing / 2 : 0) + random.nextDouble() * 12 - 6,
                    top: row * vSpacing + random.nextDouble() * 10 - 5,
                    child: Icon(
                      _icons[random.nextInt(_icons.length)],
                      size: iconSize,
                      color: Colors.white.withValues(alpha: 0.06 + random.nextDouble() * 0.06),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
