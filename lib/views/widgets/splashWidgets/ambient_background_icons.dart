import 'package:flutter/material.dart';

class AmbientIcons extends StatelessWidget {
  const AmbientIcons();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const color = Color(0xFFB5D9B5);
    const iconSize = 32.0;

    return SizedBox.expand(
      child: Stack(
        children: [
          // Top-left bulb
          Positioned(
            top: size.height * 0.12,
            left: size.width * 0.1,
            child: const Icon(Icons.lightbulb_outline,
                color: color, size: iconSize),
          ),
          // Top-right book
          Positioned(
            top: size.height * 0.10,
            right: size.width * 0.1,
            child: const Icon(Icons.menu_book_outlined,
                color: color, size: iconSize),
          ),
          // Middle-left cards
          Positioned(
            top: size.height * 0.62,
            left: size.width * 0.08,
            child: const Icon(Icons.style_outlined,
                color: color, size: iconSize),
          ),
          // Middle-right star
          Positioned(
            top: size.height * 0.35,
            right: size.width * 0.07,
            child: const Icon(Icons.star_outline,
                color: color, size: 22),
          ),
          // Small sparkle top center
          Positioned(
            top: size.height * 0.22,
            left: size.width * 0.42,
            child: const Icon(Icons.add, color: color, size: 18),
          ),
          // Bottom-right graduation
          Positioned(
            bottom: size.height * 0.22,
            right: size.width * 0.12,
            child: const Icon(Icons.school_outlined,
                color: color, size: iconSize),
          ),
        ],
      ),
    );
  }
}
