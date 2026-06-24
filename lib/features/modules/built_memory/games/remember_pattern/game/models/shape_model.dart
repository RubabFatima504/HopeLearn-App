/// Represents one shape tile used in the game pattern.
class ShapeModel {
  final String id; // unique key
  final String
  assetName; // filename inside assets/images/ e.g. 'shape_star.png'
  final String label; // human-readable name

  const ShapeModel({
    required this.id,
    required this.assetName,
    required this.label,
  });

  /// Full Flutter asset path — use in Image.asset() inside overlays.
  String get flutterAssetPath =>
      'assets/images/modules/built_memory/remember_pattern/$assetName';

  /// Flame prefix for images.load() — must match assetsPrefix in GameWidget.
  String get flamePath => assetName;

  /// All 6 shapes available in the game.
  static const List<ShapeModel> kGameShapes = [
    ShapeModel(id: 'star', assetName: 'shape_star.png', label: 'Star'),
    ShapeModel(id: 'circle', assetName: 'shape_circle.png', label: 'Circle'),
    ShapeModel(
      id: 'triangle',
      assetName: 'shape_triangle.png',
      label: 'Triangle',
    ),
    ShapeModel(id: 'shape4', assetName: 'shape_4.png', label: 'Shape 4'),
    ShapeModel(id: 'shape5', assetName: 'shape_5.png', label: 'Shape 5'),
    ShapeModel(id: 'shape6', assetName: 'shape_6.png', label: 'Shape 6'),
  ];

  @override
  bool operator ==(Object other) => other is ShapeModel && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'ShapeModel($id)';
}
