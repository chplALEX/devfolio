import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/sections/contact/contact.dart' as contact_section;
import 'package:folio/sections/contact/contact_card.dart';
import 'package:folio/sections/contact/contact_desktop.dart';
import 'package:folio/sections/main/main_section.dart';
import 'package:folio/sections/main/widgets/mobile_drawer.dart';
import 'package:folio/sections/main/widgets/nav_bar_tablet.dart';
import 'package:folio/sections/projects/project_card.dart';
import 'package:folio/sections/projects/projects.dart';
import 'package:folio/sections/skills/skills.dart';
import 'package:folio/sections/skills/widgets/hire_me_popup.dart';
import 'package:folio/widget/arrow_on_top.dart';
import 'package:get_it/get_it.dart';

import 'adaptive_layout_test.dart'
    show desktop, expectSectionBelowHeader, finishScroll, phone, pumpAt, scrollProvider, settleResize, tablet;
import 'helpers.dart';

Finder carousel(Type section) => find.descendant(of: find.byType(section), matching: find.byType(CarouselSlider));

bool autoPlay(WidgetTester tester, Type section) =>
    tester.widget<CarouselSlider>(carousel(section)).options.autoPlay;

double page(WidgetTester tester, Type section) {
  final pageView = find.descendant(of: carousel(section), matching: find.byType(PageView));
  return tester.widget<PageView>(pageView).controller!.page!;
}

Future<void> pumpSeconds(WidgetTester tester, int seconds) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

List<double> contactOpacities(WidgetTester tester) => tester
    .widgetList<Opacity>(find.ancestor(of: find.byType(ContactCard), matching: find.byType(Opacity)))
    .map((opacity) => opacity.opacity)
    .toList();

const carouselSections = [Skills, Projects, contact_section.Contacts];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadFonts);

  tearDown(() => GetIt.I.reset());

  for (final size in const [Size(1032, 1376), Size(1024, 1366), Size(1000, 1600), Size(1135, 2000)]) {
    for (final pixelRatio in [1.0, 2.0]) {
      testWidgets('desktop contact cards fit at $size x$pixelRatio', (tester) async {
        final report = FlutterError.onError!;
        final errors = <String>[];
        FlutterError.onError = (details) {
          final description = details.toString();
          if (!description.contains('project_card.dart')) {
            errors.add(description);
          }
        };
        try {
          await pumpAt(tester, size, pixelRatio: pixelRatio);
          scrollProvider(tester).scrollTo(4);
          await finishScroll(tester);
          await pumpSeconds(tester, 2);
        } finally {
          FlutterError.onError = report;
        }
        expect(find.byType(ContactDesktop), findsOneWidget);
        expect(contactOpacities(tester), [1, 1, 1]);
        expect(errors, isEmpty);
      });
    }
  }

  testWidgets('open hire me popup follows a resize', (tester) async {
    Future<double?> titleSize() async {
      final title = find.descendant(of: find.byType(AlertDialog), matching: find.byType(RichText)).first;
      return tester.widget<RichText>(title).text.style?.fontSize;
    }

    Future<void> openPopup() async {
      const HireMePopup().show(tester.element(find.byType(MainPage)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await pumpAt(tester, phone);
    await openPopup();
    final expected = await titleSize();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await GetIt.I.reset();

    await pumpAt(tester, tablet);
    await openPopup();
    expect(await titleSize(), isNot(expected));
    tester.view.physicalSize = phone;
    await tester.pump();
    expect(await titleSize(), expected);
  });

  for (final size in const [Size(874, 402), Size(844, 390)]) {
    for (final (index, label) in [(3, 'PROJECTS'), (4, 'CONTACT')]) {
      testWidgets('drawer $label is reachable at $size', (tester) async {
        await pumpAt(tester, size);
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);

        final item = find.descendant(of: find.byType(MobileDrawer), matching: find.text(label));
        final list = find.descendant(of: find.byType(MobileDrawer), matching: find.byType(Scrollable));
        await tester.scrollUntilVisible(item, 50, scrollable: list);
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(item);
        await finishScroll(tester);
        await pumpSeconds(tester, 1);
        expect(find.byType(MobileDrawer), findsNothing);
        expectSectionBelowHeader(tester, index);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('scrolled drawer stays below the status bar', (tester) async {
    await pumpAt(tester, const Size(844, 390));
    tester.view.padding = const FakeViewPadding(top: 50);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final list = find.descendant(of: find.byType(MobileDrawer), matching: find.byType(SingleChildScrollView));
    expect(tester.getRect(list).top, 50);
    expect(tester.takeException(), isNull);
  });

  for (final size in [phone, const Size(844, 390), tablet, desktop]) {
    testWidgets('back to top arrow is usable at $size', (tester) async {
      await pumpAt(tester, size);
      scrollProvider(tester).scrollTo(3);
      await finishScroll(tester);

      final arrow = find.descendant(of: find.byType(ArrowOnTop), matching: find.byType(InkWell));
      final rect = tester.getRect(arrow);
      expect(rect.width, greaterThanOrEqualTo(48));
      expect(rect.height, greaterThanOrEqualTo(48));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(size.width));
      expect(rect.bottom, lessThanOrEqualTo(size.height));
      final header = size.width < 1000 ? find.byType(NavBarTablet) : null;
      expect(rect.top, greaterThanOrEqualTo(header == null ? 100 : tester.getRect(header).bottom));

      await tester.tapAt(rect.center);
      await finishScroll(tester);
      expect(scrollProvider(tester).controller.offset, 0);
    });
  }

  testWidgets('phone carousels rotate only while on screen', (tester) async {
    await pumpAt(tester, phone);
    for (final section in carouselSections) {
      expect(autoPlay(tester, section), isFalse, reason: '$section');
    }
    await pumpSeconds(tester, 20);
    for (final section in carouselSections) {
      expect(page(tester, section), 0, reason: '$section');
    }

    scrollProvider(tester).scrollTo(3);
    await finishScroll(tester);
    expect(autoPlay(tester, Projects), isTrue);
    expect(page(tester, Projects), 0);
    final first = tester.getCenter(find.byType(ProjectCard).first);
    expect(first.dx, moreOrLessEquals(phone.width / 2, epsilon: 1));
    await pumpSeconds(tester, 7);
    expect(page(tester, Projects), 1);

    await tester.pump(const Duration(milliseconds: 4200));
    scrollProvider(tester).scrollTo(0);
    await finishScroll(tester);
    await pumpSeconds(tester, 2);
    expect(autoPlay(tester, Projects), isFalse);
    final stopped = page(tester, Projects);
    expect(stopped, stopped.roundToDouble());
    expect(stopped, greaterThanOrEqualTo(1));
    await pumpSeconds(tester, 20);
    expect(page(tester, Projects), stopped);

    scrollProvider(tester).scrollTo(3);
    await finishScroll(tester);
    expect(page(tester, Projects), stopped);
    await pumpSeconds(tester, 6);
    expect(page(tester, Projects), stopped + 1);
  });

  testWidgets('carousels start after a jump or a resize brings them on screen', (tester) async {
    await pumpAt(tester, phone);
    final controller = scrollProvider(tester).controller;
    final skillsTop = tester.getTopLeft(find.byType(Skills)).dy;

    controller.jumpTo(skillsTop - controller.position.viewportDimension - 40);
    await tester.pump();
    await tester.pump();
    expect(autoPlay(tester, Skills), isFalse);

    await settleResize(tester, const Size(390, 500));
    tester.takeException();
    expect(autoPlay(tester, Skills), isTrue);
    expect(autoPlay(tester, contact_section.Contacts), isFalse);

    await settleResize(tester, phone);
    expect(autoPlay(tester, Skills), isFalse);

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    expect(autoPlay(tester, contact_section.Contacts), isTrue);
    expect(autoPlay(tester, Skills), isFalse);
  });

  testWidgets('contact entrance waits until Contacts is on screen', (tester) async {
    await pumpAt(tester, desktop);
    await pumpSeconds(tester, 3);
    expect(contactOpacities(tester), [0, 0, 0]);
    final top = tester.getTopLeft(find.byType(contact_section.Contacts)).dy;
    final size = tester.getSize(find.byType(contact_section.Contacts));

    scrollProvider(tester).scrollTo(4);
    await finishScroll(tester);
    await pumpSeconds(tester, 2);
    expect(contactOpacities(tester), [1, 1, 1]);
    expectSectionBelowHeader(tester, 4);
    final offset = scrollProvider(tester).controller.offset;
    expect(tester.getTopLeft(find.byType(contact_section.Contacts)).dy, moreOrLessEquals(top - offset, epsilon: 0.5));
    expect(tester.getSize(find.byType(contact_section.Contacts)), size);
  });

  testWidgets('contact cards are visible after resizing around Contacts', (tester) async {
    await pumpAt(tester, tablet);
    final controller = scrollProvider(tester).controller;
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();

    await settleResize(tester, desktop);
    await pumpSeconds(tester, 2);
    final contacts = tester.getRect(find.byType(contact_section.Contacts));
    expect(contacts.overlaps(Offset.zero & desktop), isTrue);
    expect(contactOpacities(tester), [1, 1, 1]);
  });

  for (final size in [phone, tablet, desktop, const Size(1050, 900)]) {
    testWidgets('project logos keep their full resolution at $size', (tester) async {
      await pumpAt(tester, size, pixelRatio: 3);
      scrollProvider(tester).scrollTo(3);
      await finishScroll(tester);
      await settleResize(tester, size, pixelRatio: 3);

      final images = find.descendant(of: find.byType(ProjectCard), matching: find.byType(Image));
      expect(images.evaluate(), isNotEmpty);
      for (var i = 0; i < images.evaluate().length; i++) {
        final raw = find.descendant(of: images.at(i), matching: find.byType(RawImage));
        final decoded = tester.widget<RawImage>(raw).image!;
        expect(decoded.height, 1024);
      }
    });
  }
}
