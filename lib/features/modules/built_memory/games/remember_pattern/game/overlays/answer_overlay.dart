import 'package:flutter/material.dart';
import '../shape_memory_game.dart';
import '../models/shape_model.dart';

/// Shown after the airplane exits.
/// Bottom section: chalkboard answer slots + shape image picker row.
class AnswerOverlay extends StatefulWidget {
  final ShapeMemoryGame game;
  const AnswerOverlay({super.key, required this.game});

  @override
  State<AnswerOverlay> createState() => _AnswerOverlayState();
}

class _AnswerOverlayState extends State<AnswerOverlay> {
  late List<ShapeModel?> _slots;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _slots = List.filled(widget.game.currentPattern.length, null);
  }

  // ── Slot interactions ──────────────────────────────────────────────────────

  void _onShapeTapped(ShapeModel shape) {
    if (_submitted) return;
    final emptyIdx = _slots.indexWhere((s) => s == null);
    if (emptyIdx == -1) return; // all slots full — wait for auto-submit

    setState(() => _slots[emptyIdx] = shape);

    // Auto-submit when every slot is filled
    if (_slots.every((s) => s != null)) {
      _submitted = true;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          widget.game.submitAnswer(_slots.cast<ShapeModel>().toList());
        }
      });
    }
  }

  void _onSlotTapped(int idx) {
    if (_submitted) return;
    setState(() => _slots[idx] = null);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [_chalkboard(), _shapePicker()],
      ),
    );
  }

  // ── Chalkboard ─────────────────────────────────────────────────────────────

  Widget _chalkboard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        // Classic chalkboard green
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        // Wooden frame look
        border: Border.all(color: const Color(0xFF8D6E63), width: 6),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (int i = 0; i < _slots.length; i++) ...[
            if (i > 0) _chalkDivider(),
            _slot(i),
          ],
        ],
      ),
    );
  }

  Widget _chalkDivider() => Container(
    width: 2,
    height: 72,
    color: Colors.white.withValues(alpha: 0.20),
    margin: const EdgeInsets.symmetric(horizontal: 6),
  );

  Widget _slot(int idx) {
    final shape = _slots[idx];
    return GestureDetector(
      onTap: () => _onSlotTapped(idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: shape != null
                ? Colors.white.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.22),
            width: 2,
          ),
        ),
        child: shape != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  // Shape PNG image
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      shape.flutterAssetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                  // Small ✕ tap-to-clear hint
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.65),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Text(
                  '?',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
              ),
      ),
    );
  }

  // ── Shape picker ───────────────────────────────────────────────────────────

  Widget _shapePicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: ShapeModel.kGameShapes.map(_pickerTile).toList(),
      ),
    );
  }

  Widget _pickerTile(ShapeModel shape) {
    return GestureDetector(
      onTap: () => _onShapeTapped(shape),
      child: Container(
        width: 62,
        height: 62,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Image.asset(shape.flutterAssetPath, fit: BoxFit.contain),
      ),
    );
  }
}
