{{flutter_js}}
{{flutter_build_config}}

// Some o aviso de carregamento quando o app desenha o primeiro quadro
window.addEventListener('flutter-first-frame', () => {
  document.getElementById('carregando')?.remove();
});

// Sem service worker: o app web só funciona online (docs/APP_WEB_PLANO.md).
// Fontes de reserva (Roboto, ícones, emoji...) pelo nginx do portal, que as
// busca no Google e guarda: o navegador não fala com o Google.
_flutter.loader.load({
  config: { fontFallbackBaseUrl: '/fontes/' },
});
