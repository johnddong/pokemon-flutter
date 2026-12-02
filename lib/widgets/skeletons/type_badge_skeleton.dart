import 'package:material_ui/material_ui.dart';

class TypeBadgeSkeleton extends StatelessWidget {
  const TypeBadgeSkeleton({super.key, this.radius = 10});

  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    );
  }
}
