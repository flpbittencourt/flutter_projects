import 'dart:js_interop';

@JS('shopflowHideLoading')
external JSFunction? get _shopflowHideLoading;

/// Chama a função do index.html que remove a tela de carregamento.
///
/// Ausente (ex.: index.html antigo em cache), não faz nada.
void hideLoadingScreen() => _shopflowHideLoading?.callAsFunction();
