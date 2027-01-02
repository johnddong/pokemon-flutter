import 'package:material_ui/material_ui.dart';

class LoadErrorView extends StatelessWidget {
  const LoadErrorView({
    super.key,
    required this.icon,
    required this.errorMessage,
    this.actionLabel = 'Back',
  });

  final IconData icon;
  final String errorMessage;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 16,
        children: [
          Icon(icon, size: 72),
          Text(
            errorMessage,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
