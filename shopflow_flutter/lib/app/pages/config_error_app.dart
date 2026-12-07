import 'package:material_ui/material_ui.dart';

/// App mínimo exibido quando o ShopFlow não consegue iniciar (configuração
/// ausente ou Firebase indisponível), no lugar de uma página em branco.
///
/// Não depende da DI, do tema nem do Firebase: precisa funcionar justamente
/// quando eles falharam.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({required this.title, required this.message, super.key});

  /// Build feito sem os valores obrigatórios de config/firebase.web.json.
  const ConfigErrorApp.missingConfig({required this.message, super.key})
    : title = 'O app foi iniciado sem a configuração do Firebase.';

  /// O Firebase recusou a configuração ou não respondeu (ex.: SDK JS
  /// bloqueado por um bloqueador de anúncios).
  const ConfigErrorApp.firebaseUnavailable({super.key})
    : title = 'Não foi possível conectar ao serviço de login.',
      message =
          'Tente novamente em alguns minutos. Se usar um bloqueador de '
          'anúncios, libere este site: o login precisa de scripts do Google '
          '(gstatic.com). Se o problema continuar, confira a chave e as '
          'restrições em docs/seguranca/chaves-de-api.md.';

  final String title;
  final String message;

  /// Cor da marca (a mesma do `theme-color` do index.html). Fixa aqui: esta
  /// tela não pode depender do Design System, que talvez nem tenha iniciado.
  static const _brand = Color(0xFF4F46E5);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: _brand),
      home: Builder(
        builder: (context) {
          final colors = Theme.of(context).colorScheme;
          return Scaffold(
            backgroundColor: colors.surfaceContainerLow,
            // Rolável: mensagens longas não podem estourar em telas pequenas.
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: colors.errorContainer,
                            child: Icon(
                              Icons.settings_suggest_outlined,
                              size: 36,
                              color: colors.onErrorContainer,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SelectableText(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
