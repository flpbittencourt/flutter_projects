import 'package:material_ui/material_ui.dart';

import 'ds_text_field.dart';

/// Campo de senha: oculta o valor digitado e oferece um botão para
/// mostrar/ocultar.
class DsPasswordField extends StatefulWidget {
  const DsPasswordField({
    this.label = 'Senha',
    this.hint = 'Digite sua senha',
    this.controller,
    this.validator,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.onSubmitted,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  State<DsPasswordField> createState() => _DsPasswordFieldState();
}

class _DsPasswordFieldState extends State<DsPasswordField> {
  var _obscured = true;

  @override
  Widget build(BuildContext context) => DsTextField(
    label: widget.label,
    hint: widget.hint,
    controller: widget.controller,
    validator: widget.validator,
    keyboardType: TextInputType.visiblePassword,
    textInputAction: widget.textInputAction,
    autofillHints: widget.autofillHints,
    onSubmitted: widget.onSubmitted,
    enabled: widget.enabled,
    obscureText: _obscured,
    suffix: IconButton(
      tooltip: _obscured ? 'Mostrar senha' : 'Ocultar senha',
      icon: Icon(
        _obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
      onPressed: () => setState(() => _obscured = !_obscured),
    ),
  );
}
