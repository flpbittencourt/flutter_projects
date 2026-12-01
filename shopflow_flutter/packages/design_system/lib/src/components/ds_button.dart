import 'package:material_ui/material_ui.dart';

import '../tokens/ds_spacing.dart';

enum DsButtonVariant { primary, secondary, text }

/// Botão padrão do Design System.
///
/// Encapsula as variações de botão do Material para que as features
/// escolham uma *intenção* (primary/secondary/text) e não um widget concreto.
class DsButton extends StatelessWidget {
  const DsButton({
    required this.label,
    required this.onPressed,
    this.variant = DsButtonVariant.primary,
    this.icon,
    this.leading,
    this.isLoading = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final IconData? icon;

  /// Widget à esquerda do texto (ex.: logotipo). Tem prioridade sobre [icon].
  final Widget? leading;

  /// Exibe um indicador de progresso e desabilita o botão.
  final bool isLoading;

  /// Ocupa toda a largura disponível.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final callback = isLoading ? null : onPressed;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else if (leading case final leading?)
          SizedBox.square(dimension: 18, child: leading)
        else if (icon != null)
          Icon(icon, size: 18),
        if (isLoading || leading != null || icon != null)
          const SizedBox(width: DsSpacing.sm),
        // Em larguras pequenas o texto encolhe com reticências em vez de
        // estourar o botão.
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    final button = switch (variant) {
      DsButtonVariant.primary => FilledButton(
        onPressed: callback,
        child: child,
      ),
      DsButtonVariant.secondary => OutlinedButton(
        onPressed: callback,
        child: child,
      ),
      DsButtonVariant.text => TextButton(onPressed: callback, child: child),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
