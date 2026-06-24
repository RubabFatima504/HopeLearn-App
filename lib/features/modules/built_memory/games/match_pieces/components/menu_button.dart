// lib/components/menu_button.dart
//
// Step 9 — Red circle hamburger menu button (top-right corner).
// Matches the reference video exactly: red filled circle, white ≡ icon.

import 'package:flutter/material.dart';
import '../utils/constants.dart';

class MenuButton extends StatelessWidget {
  final VoidCallback onTap;

  const MenuButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width:  AppSizes.menuBtnSize,
        height: AppSizes.menuBtnSize,
        decoration: BoxDecoration(
          shape:  BoxShape.circle,
          color:  AppColors.menuBtn,
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withOpacity(0.30),
              blurRadius: 8,
              offset:     const Offset(0, 3),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.menu_rounded,
            color: Colors.white,
            size:  24,
          ),
        ),
      ),
    );
  }
}
