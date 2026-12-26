import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/app/app_theme.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadFonts);

  tearDown(() => GetIt.I.reset());

  testWidgets('app starts and shows the name', (tester) async {
    await pumpApp(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Elpern'), findsWidgets);
    expect(appProvider(tester).themeMode, ThemeMode.light);
  });

  testWidgets('saved dark theme shows light text', (tester) async {
    await pumpApp(tester, preferences: {'theme': 'dark'});

    expect(appProvider(tester).isDark, isTrue);
    final color = textColor(tester, find.text('Elpern').first);
    expect(color, isNotNull);
    expect(color!.computeLuminance(), greaterThan(0.5));
  });

  testWidgets('unknown saved theme falls back to light', (tester) async {
    await pumpApp(tester, preferences: {'theme': 'unknown'});

    expect(appProvider(tester).themeMode, ThemeMode.light);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('theme'), 'light');
  });

  testWidgets('visible footer follows a theme switch', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpApp(tester);
    await scrollToFooter(tester);
    expect(footerLabelColor(tester), AppTheme.light.text);

    await switchTheme(tester, ThemeMode.dark);
    expect(footerLabelColor(tester), AppTheme.dark.text);

    await switchTheme(tester, ThemeMode.light);
    expect(footerLabelColor(tester), AppTheme.light.text);
  });

  testWidgets('app does not rebuild continuously', (tester) async {
    await pumpApp(tester);

    var notifications = 0;
    appProvider(tester).addListener(() => notifications++);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(notifications, 0);
  });
}
