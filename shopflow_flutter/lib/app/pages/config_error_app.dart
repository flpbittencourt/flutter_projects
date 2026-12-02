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

  /// O Firebase recusou a configuração ou não respondeu.
  const ConfigErrorApp.firebaseUnavailable({super.key})
    : title = 'Não foi possível conectar ao serviço de login.',
      message =
          'Tente novamente em alguns minutos. Se o problema continuar, '
          'confira a chave e as restrições em docs/seguranca/chaves-de-api.md.';

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopFlow',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        // Rolável: mensagens longas não podem estourar em telas pequenas.
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.settings_suggest_outlined, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
