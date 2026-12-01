import 'package:material_ui/material_ui.dart';

import '../tokens/ds_spacing.dart';
import 'ds_button.dart';

/// Tela de feedback para estados de erro e de conteúdo vazio.
class DsFeedbackView extends StatelessWidget {
  const DsFeedbackView({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  const DsFeedbackView.error({
    required String message,
    VoidCallback? onRetry,
    Key? key,
  }) : this(
         icon: Icons.error_outline,
         title: 'Algo deu errado',
         message: message,
         actionLabel: onRetry == null ? null : 'Tentar novamente',
         onAction: onRetry,
         key: key,
       );

  const DsFeedbackView.empty({
    required String title,
    String? message,
    IconData icon = Icons.inbox_outlined,
    Key? key,
  }) : this(icon: icon, title: title, message: message, key: key);

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = this.message;
    final actionLabel = this.actionLabel;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: DsSpacing.md),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: DsSpacing.xs),
              Text(
                message,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: DsSpacing.lg),
              DsButton(
                label: actionLabel,
                onPressed: onAction,
                variant: DsButtonVariant.secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
