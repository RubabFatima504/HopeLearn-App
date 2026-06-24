// lib/components/menu_button.dart
import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Green square pause button (top-left) as seen in reference video.
class MenuButton extends StatelessWidget {
  final VoidCallback onTap;
  const MenuButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSizes.menuBtnSize,
        height: AppSizes.menuBtnSize,
        decoration: BoxDecoration(
          color: AppColors.pauseBtn,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.25),
                blurRadius: 6, offset: const Offset(0, 3)),
          ],
        ),
        child: const Center(
          child: Icon(Icons.pause_rounded, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}
