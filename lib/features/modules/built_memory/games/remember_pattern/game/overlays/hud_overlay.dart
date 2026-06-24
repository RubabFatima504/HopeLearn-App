import 'package:flutter/material.dart';
import '../shape_memory_game.dart';
import '../models/level_config.dart';

class HudOverlay extends StatelessWidget {
  final ShapeMemoryGame game;
  final BuildContext context;

  const HudOverlay({super.key, required this.game, required this.context});

  @override
  Widget build(BuildContext outerCtx) {
    return AnimatedBuilder(
      animation: game,
      builder: (_, __) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                // ── Back → Home ──────────────────────────────────────────
                _CircleBtn(
                  icon: Icons.arrow_back_rounded,
                  color: Colors.blue.shade700,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 14),

                // ── Hearts ───────────────────────────────────────────────
                Row(
                  children: List.generate(
                    ShapeMemoryGame.maxTries,
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        i < game.tries ? '❤️' : '🖤',
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // ── Score ────────────────────────────────────────────────
                _Badge(text: '⭐  ${game.score}', bg: Colors.amber.shade600),
                const SizedBox(width: 10),

                // ── Level selector button ────────────────────────────────
                GestureDetector(
                  onTap: () => _showLevelPicker(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade400,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Level  ${game.currentLevel}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLevelPicker(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        // ConstrainedBox prevents the dialog from ever overflowing the screen
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 320,
            maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Title ────────────────────────────────────────────────
                const Text(
                  'Select Level',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap a level to jump to it',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 12),

                // ── Grid — Flexible prevents overflow ────────────────────
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    // Allow scrolling if somehow still too tall
                    physics: const ClampingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1.05,
                        ),
                    itemCount: LevelConfig.maxLevel,
                    itemBuilder: (_, i) {
                      final lvl = i + 1;
                      final isCurrent = lvl == game.currentLevel;
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          game.jumpToLevel(lvl);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? Colors.deepPurple.shade400
                                : Colors.deepPurple.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: isCurrent
                                ? Border.all(
                                    color: Colors.deepPurple.shade700,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Text(
                                  'L$lvl',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: isCurrent
                                        ? Colors.white
                                        : Colors.deepPurple.shade700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared widgets ─────────────────────────────────────────────────────────────

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _CircleBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    ),
  );
}

class _Badge extends StatelessWidget {
  final String text;
  final Color bg;
  const _Badge({required this.text, required this.bg});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
      ],
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    ),
  );
}
