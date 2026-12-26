import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/app/app_theme.dart';
import 'package:folio/main.dart';
import 'package:folio/provider/app_provider.dart';
import 'package:folio/provider/scroll_provider.dart';
import 'package:folio/sections/main/main_section.dart';
import 'package:folio/widget/footer.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(WidgetTester tester, {Map<String, Object> preferences = const {}}) async {
  SharedPreferences.setMockInitialValues(preferences);
  await tester.runAsync(() async {
    await setupDI();
    await tester.pumpWidget(const MyApp());
    for (var i = 0; i < 200 && find.byType(MainPage).evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
      await tester.pump();
    }
  });
  expect(find.byType(MainPage), findsOneWidget);
  await tester.pump(const Duration(seconds: 3));
}

AppProvider appProvider(WidgetTester tester) =>
    Provider.of<AppProvider>(tester.element(find.byType(MainPage)), listen: false);

Color? textColor(WidgetTester tester, Finder finder) {
  final richText = find.descendant(of: finder, matching: find.byType(RichText));
  return tester.widget<RichText>(richText).text.style?.color;
}

Color? footerLabelColor(WidgetTester tester) {
  final richText = find.descendant(of: find.byType(Footer), matching: find.byType(RichText));
  final text = tester.widget<RichText>(richText).text as TextSpan;
  return text.children!.first.style?.color;
}

Future<void> scrollToFooter(WidgetTester tester) async {
  final context = tester.element(find.byType(MainPage));
  final controller = Provider.of<ScrollProvider>(context, listen: false).controller;
  for (var i = 0; i < 50 && controller.position.extentAfter > 0; i++) {
    controller.jumpTo(min(controller.offset + 200, controller.position.maxScrollExtent));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(find.byType(Footer), findsOneWidget);
}

Future<void> switchTheme(WidgetTester tester, ThemeMode themeMode) async {
  appProvider(tester).setTheme(themeMode);
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> loadFonts() async {
  final poppins = FontLoader('Poppins')..addFont(rootBundle.load('fonts/poppins/Poppins-Regular.ttf'));
  final montserrat = FontLoader('Montserrat')..addFont(rootBundle.load('fonts/montserrat/montserrat.ttf'));
  await Future.wait([poppins.load(), montserrat.load()]);
}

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
