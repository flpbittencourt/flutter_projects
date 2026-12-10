import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopflow_design_system/shopflow_design_system.dart';

import '../cubits/login_cubit.dart';
import '../cubits/login_state.dart';
import '../validators/login_validators.dart';
import '../widgets/google_logo.dart';
import '../widgets/login_brand_header.dart';

/// Page: cria o [LoginCubit] via DI e entrega a [LoginView].
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.instance<LoginCubit>(),
    child: const LoginView(),
  );
}

/// View: UI pura da tela de login (testada com um Cubit mockado).
///
/// Estrutura: logo + nome (fora do cartão) → Google → "ou" → e-mail → senha →
/// "Esqueceu sua senha?" → Entrar.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  /// Largura máxima do cartão em telas largas.
  static const maxWidth = 440.0;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailKey = GlobalKey<FormFieldState<String>>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Avisa o navegador para oferecer salvar a senha.
    TextInput.finishAutofillContext();
    context.read<LoginCubit>().signInWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _forgotPassword() {
    // Só o e-mail é necessário: valida apenas esse campo.
    if (!(_emailKey.currentState?.validate() ?? false)) return;
    context.read<LoginCubit>().sendPasswordReset(_emailController.text);
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    final message = switch (state) {
      LoginFailed(:final message) => message,
      LoginPasswordResetSent(:final email) =>
        'Se houver uma conta para $email, enviaremos um link para '
            'redefinir a senha.',
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    final form = BlocConsumer<LoginCubit, LoginState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final busy = state.isBusy;
        bool loading(LoginAction action) =>
            state is LoginInProgress && state.action == action;
        final cubit = context.read<LoginCubit>();

        return Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DsButton(
                  label: 'Continuar com o Google',
                  variant: DsButtonVariant.secondary,
                  leading: const GoogleLogo(),
                  isLoading: loading(LoginAction.google),
                  onPressed: busy ? null : cubit.signInWithGoogle,
                  expand: true,
                ),
                const SizedBox(height: DsSpacing.lg),
                const DsLabeledDivider(label: 'ou'),
                const SizedBox(height: DsSpacing.lg),
                DsTextField(
                  fieldKey: _emailKey,
                  label: 'E-mail',
                  hint: 'nome@email.com',
                  controller: _emailController,
                  validator: LoginValidators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  enabled: !busy,
                ),
                const SizedBox(height: DsSpacing.md),
                DsPasswordField(
                  controller: _passwordController,
                  validator: LoginValidators.password,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  enabled: !busy,
                ),
                const SizedBox(height: DsSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: DsLink(
                    label: 'Esqueceu sua senha?',
                    onPressed: busy ? null : _forgotPassword,
                  ),
                ),
                const SizedBox(height: DsSpacing.lg),
                DsButton(
                  label: 'Entrar',
                  isLoading: loading(LoginAction.email),
                  onPressed: busy ? null : _submit,
                  expand: true,
                ),
              ],
            ),
          ),
        );
      },
    );

    return Scaffold(
      backgroundColor: isWide
          ? theme.colorScheme.surfaceContainerLow
          : theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DsSpacing.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: LoginView.maxWidth),
              // Em telas largas o formulário fica num cartão, como na
              // referência; no celular ocupa a tela, sem moldura.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LoginBrandHeader(),
                  const SizedBox(height: DsSpacing.lg),
                  if (isWide)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(DsSpacing.xl),
                        child: form,
                      ),
                    )
                  else
                    form,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
