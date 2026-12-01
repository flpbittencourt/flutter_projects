import 'package:material_ui/material_ui.dart';

/// Link textual em negrito, na cor da marca (ex.: "Esqueceu sua senha?").
class DsLink extends StatelessWidget {
  const DsLink({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
    child: Text(label),
  );
}
