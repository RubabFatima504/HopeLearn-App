// lib/components/pause_overlay.dart
// Sound button removed from pause menu.

import 'package:flutter/material.dart';
import '../utils/constants.dart';

class PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  // kept in signature so game_screen.dart doesn't need changes
  final bool         muted;
  final VoidCallback onToggleMute;

  const PauseOverlay({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.muted,
    required this.onToggleMute,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.overlayDark,
      child: Center(
        child: Container(
          width:   270,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          decoration: BoxDecoration(
            color:        AppColors.panelWhite,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.panelBorder, width: 3),
            boxShadow: [
              BoxShadow(
                color:      Colors.black.withOpacity(0.35),
                blurRadius: 20,
                offset:     const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '⏸  Paused',
                style: TextStyle(
                  fontSize:   24,
                  fontWeight: FontWeight.w900,
                  color:      Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 22),
              _Btn(label: '▶  Resume',  color: const Color(0xFF4CAF50), onTap: onResume),
              const SizedBox(height: 10),
              _Btn(label: '🔄  Restart', color: const Color(0xFF2196F3), onTap: onRestart),
            ],
          ),
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final String       label;
  final Color        color;
  final VoidCallback onTap;
  const _Btn({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          padding:   const EdgeInsets.symmetric(vertical: 11),
          elevation: 4,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
