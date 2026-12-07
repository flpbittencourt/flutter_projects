/// Remove a tela de carregamento do `web/index.html`.
///
/// Na web, chama a função `shopflowHideLoading` definida no index.html; fora
/// dela (testes na VM, outras plataformas) não faz nada.
library;

export 'loading_screen_stub.dart'
    if (dart.library.js_interop) 'loading_screen_web.dart';
