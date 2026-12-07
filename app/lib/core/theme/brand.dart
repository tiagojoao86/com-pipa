import 'package:flutter/material.dart';

/// Cores da marca Vila Azul (docs/PORTAL_REDESIGN.md e o manual da marca;
/// as mesmas variáveis --va-* do portal). Versão "fundo claro · colorida".
abstract final class VilaAzul {
  // Paleta do manual
  static const marinho = Color(0xFF1A3346); // texto principal
  static const mare = Color(0xFF235D80); // ação principal
  static const terracota = Color(0xFFCB7042); // detalhes (não usar como texto)
  static const nevoa = Color(0xFF96B7C6);
  static const argila = Color(0xFFD2AF99);
  static const oliva = Color(0xFF7D8537);
  static const creme = Color(0xFFF7F0DC); // fundo

  // Derivadas, com contraste conferido sobre creme
  static const terracotaTexto = Color(0xFFA4532B);
  static const terracotaEscuro = Color(0xFF8A4421);
  static const texto2 = Color(0xFF4A5B68); // texto secundário
  static const superficie = Color(0xFFFBF7EC); // cartões, folhas, diálogos
  static const superficieTopo = Color(0xFFF1E8D0);
  static const trilho = Color(0xFFEFE5CB);
  static const borda = Color(0xFFE6DBC0);
  static const bordaForte = Color(0xFFD9CBA8);
  static const bordaCampo = Color(0xFFB9AC8C);
  static const nevoaClaro = Color(0xFFE3EDF1);
  static const argilaClaro = Color(0xFFF3E2D6);
  static const olivaClaro = Color(0xFFE8EAD3);

  static const fonteTitulo = 'ZillaSlab';
  static const fonteTexto = 'Barlow';
}
