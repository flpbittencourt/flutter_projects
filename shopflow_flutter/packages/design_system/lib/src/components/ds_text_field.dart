import 'package:material_ui/material_ui.dart';

import '../tokens/ds_spacing.dart';

/// Campo de formulário com rótulo acima do campo e texto de exemplo (hint).
///
/// Integra-se a um [Form]: use [validator] e `Form.validate()`.
class DsTextField extends StatelessWidget {
  const DsTextField({
    required this.label,
    this.hint,
    this.controller,
    this.fieldKey,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.obscureText = false,
    this.suffix,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;

  /// Chave do campo interno, para validá-lo isoladamente
  /// (`fieldKey.currentState!.validate()`).
  final GlobalKey<FormFieldState<String>>? fieldKey;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;

  /// Widget à direita, dentro do campo (ex.: botão de mostrar senha).
  final Widget? suffix;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // O rótulo visual é ignorado pelo leitor de tela, que já anuncia o
        // `labelText` semântico do campo.
        ExcludeSemantics(
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: DsSpacing.xs),
        Semantics(
          label: label,
          child: TextFormField(
            key: fieldKey,
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            onFieldSubmitted: onSubmitted,
            obscureText: obscureText,
            enabled: enabled,
            autovalidateMode: AutovalidateMode.onUnfocus,
            decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
          ),
        ),
      ],
    );
  }
}
