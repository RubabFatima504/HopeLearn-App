import 'package:flame/components.dart';
import '../shape_memory_game.dart';

/// Fills the entire screen with background.png.
/// Image is already landscape-oriented — stretched to exact screen size.
class BackgroundComponent extends SpriteComponent
    with HasGameReference<ShapeMemoryGame> {
  BackgroundComponent() : super(priority: -1);

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('background.png');
    size = game.size;
    position = Vector2.zero();
  }
}
