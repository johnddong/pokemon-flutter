import 'package:material_ui/material_ui.dart';
import 'package:pokemon/extensions/string_capitalized.dart';
import 'package:pokemon/theme/type_colors.dart';

class TypeBadge extends StatelessWidget {
  final String type;
  final double radius;
  final double iconPadding;

  const TypeBadge({
    super.key,
    required this.type,
    this.radius = 11,
    this.iconPadding = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: type.capitalized,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: typeColor(type),
        child: Padding(
          padding: EdgeInsets.all(iconPadding),
          child: Image.asset(
            typeBadgeAsset(type),
            color: Colors.white,
            filterQuality: FilterQuality.none,
          ),
        ),
      ),
    );
  }
}
