import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/main.dart';
import 'package:folio/provider/app_provider.dart';
import 'package:folio/provider/scroll_provider.dart';
import 'package:folio/sections/main/main_section.dart';
import 'package:folio/widget/footer.dart';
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
  expect(controller.position.extentAfter, 0);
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
  final agustina = FontLoader('Agustina')..addFont(rootBundle.load('fonts/agustina/agustina.otf'));
  await Future.wait([poppins.load(), montserrat.load(), agustina.load()]);
}
