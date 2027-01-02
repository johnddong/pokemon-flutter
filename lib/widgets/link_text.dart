import 'package:material_ui/material_ui.dart';

class LinkText extends StatelessWidget {
  const LinkText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final linkStyle = theme.bodyMedium!.copyWith(
      fontWeight: FontWeight.w500,
      color: colorScheme.onSurface,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
      child: Text(text, style: style ?? linkStyle),
    );
  }
}
