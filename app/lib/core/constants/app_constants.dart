class AppConstants {
  // Grid sizes suportados
  static const List<({int rows, int cols})> gridSizes = [
    (rows: 2, cols: 2),
    (rows: 3, cols: 3),
    (rows: 4, cols: 4),
    (rows: 5, cols: 5),
    (rows: 6, cols: 6),
    (rows: 8, cols: 8),
    (rows: 10, cols: 10),
    (rows: 16, cols: 16),
  ];

  // Tamanho das imagens do banco bundled
  static const int imageBankSize = 1024;

  // Delay mínimo para TTS iniciar (ms)
  static const int ttsStartDelayMs = 500;
}
