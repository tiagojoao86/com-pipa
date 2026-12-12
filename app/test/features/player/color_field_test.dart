import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pipa/features/auth/providers/auth_providers.dart';
import 'package:pipa/features/player/presentation/widgets/color_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container([
  Map<String, Object> prefs = const {},
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
  );
}

void main() {
  test(
    'últimas cores: mais recente primeiro, sem repetir, no máximo 5',
    () async {
      final c = await _container();
      final recent = c.read(recentColorsProvider.notifier);
      await recent.use([1, 2]);
      await recent.use([3, null, 0xFFFFFFFF]);
      expect(c.read(recentColorsProvider), [3, 1, 2]);
      await recent.use([2]);
      expect(c.read(recentColorsProvider), [2, 3, 1]);
      await recent.use([4, 5, 6]);
      expect(c.read(recentColorsProvider), [4, 5, 6, 2, 3]);

      // Guardadas no aparelho
      final again = await _container({
        'recent_colors': (await SharedPreferences.getInstance()).getStringList(
          'recent_colors',
        )!,
      });
      expect(again.read(recentColorsProvider), [4, 5, 6, 2, 3]);
    },
  );

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget Function() build,
  ) async {
    final c = await _container({
      'recent_colors': ['${0xFF123456}'],
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          home: Scaffold(body: Builder(builder: (_) => build())),
        ),
      ),
    );
    return c;
  }

  testWidgets('outra cor pelo código, e as últimas aparecem', (tester) async {
    int? chosen = 0xFFFFFFFF;
    await pump(
      tester,
      () => StatefulBuilder(
        builder: (context, setState) => ColorField(
          selected: chosen,
          onSelected: (c) => setState(() => chosen = c),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Cor #123456'), findsOneWidget);

    await tester.tap(find.byTooltip('Outra cor'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '#ff8800');
    await tester.tap(find.text('Usar esta cor'));
    await tester.pumpAndSettle();
    expect(chosen, 0xFFFF8800);
    // A cor escolhida aparece selecionada mesmo sem estar nas últimas
    expect(find.bySemanticsLabel('Cor #FF8800'), findsOneWidget);
  });

  testWidgets('copiar num botão e colar em outro', (tester) async {
    CopiedColors? pasted;
    final c = await pump(
      tester,
      () => Column(
        children: [
          ColorClipboardRow(
            current: (bg: 0xFFE3F2FD, border: 0xFF1565C0),
            onPaste: (_) {},
          ),
          ColorClipboardRow(onPaste: (colors) => pasted = colors),
        ],
      ),
    );
    expect(find.text('Copiar cores'), findsOneWidget, reason: 'lote só cola');
    final paste = find.widgetWithText(TextButton, 'Colar cores');
    expect(tester.widget<TextButton>(paste.last).onPressed, isNull);

    await tester.tap(find.text('Copiar cores'));
    await tester.pump();
    expect(c.read(copiedColorsProvider), (bg: 0xFFE3F2FD, border: 0xFF1565C0));
    await tester.tap(paste.last);
    expect(pasted, (bg: 0xFFE3F2FD, border: 0xFF1565C0));
  });
}
