import 'package:material_ui/material_ui.dart';

import '../tokens/ds_spacing.dart';

/// Linha divisória com um texto ao centro (ex.: "ou").
class DsLabeledDivider extends StatelessWidget {
  const DsLabeledDivider({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DsSpacing.md),
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
