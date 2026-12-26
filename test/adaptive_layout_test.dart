import 'package:carousel_slider/carousel_slider.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/app/app_constants.dart' show StaticUtils;
import 'package:folio/app/app_dimensions.dart';
import 'package:folio/provider/scroll_provider.dart';
import 'package:folio/sections/about/about.dart';
import 'package:folio/sections/about/about_desktop.dart';
import 'package:folio/sections/about/about_mobile.dart';
import 'package:folio/sections/about/about_tablet.dart';
import 'package:folio/sections/contact/contact.dart';
import 'package:folio/sections/contact/contact_card.dart';
import 'package:folio/sections/contact/contact_desktop.dart';
import 'package:folio/sections/contact/contact_mobile.dart';
import 'package:folio/sections/contact/contact_tablet.dart';
import 'package:folio/sections/home/home.dart';
import 'package:folio/sections/home/home_animated_text_kit.dart';
import 'package:folio/sections/home/home_desktop.dart';
import 'package:folio/sections/home/home_mobile.dart';
import 'package:folio/sections/home/home_tablet.dart';
import 'package:folio/sections/main/main_section.dart';
import 'package:folio/sections/main/widgets/mobile_drawer.dart';
import 'package:folio/sections/main/widgets/nav_bar_desktop.dart';
import 'package:folio/sections/main/widgets/nav_bar_tablet.dart';
import 'package:folio/sections/projects/project_card.dart';
import 'package:folio/sections/projects/projects.dart';
import 'package:folio/sections/projects/projects_desktop.dart';
import 'package:folio/sections/projects/projects_mobile.dart';
import 'package:folio/sections/projects/projects_tablet.dart';
import 'package:folio/sections/skills/skills.dart';
import 'package:folio/sections/skills/skills_desktop.dart';
import 'package:folio/sections/skills/skills_mobile.dart';
import 'package:folio/sections/skills/skills_tablet.dart';
import 'package:folio/sections/skills/widgets/skill_card.dart';
import 'package:folio/sections/skills/widgets/skill_card_back.dart';
import 'package:folio/utils/work_utils.dart';
import 'package:folio/widget/about_me_widget.dart';
import 'package:folio/widget/community_button.dart';
import 'package:folio/widget/localized_text.dart';
import 'package:folio/widget/nav_bar_actions_button.dart';
import 'package:folio/widget/nav_bar_logo.dart';
import 'package:folio/widget/section_heading.dart';
import 'package:folio/widget/section_sub_heading.dart';
import 'package:folio/widget/social_links.dart';
import 'package:folio/widget/tech_tools_widget.dart';
import 'package:folio/widget/two_column_grid.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';

import 'helpers.dart';

const phone = Size(390, 844);
const tablet = Size(800, 1280);
const desktop = Size(1440, 900);

const sizes = [
  phone,
  Size(599, 900),
  Size(600, 960),
  tablet,
  Size(999, 800),
  Size(1000, 800),
  Size(1100, 800),
  desktop,
  Size(844, 390),
];

void useSize(WidgetTester tester, Size size, {double pixelRatio = 1}) {
  tester.view.physicalSize = size * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);
}

Future<void> pumpAt(WidgetTester tester, Size size, {double pixelRatio = 1}) async {
  useSize(tester, size, pixelRatio: pixelRatio);
  await loadImages(tester);
  await pumpApp(tester);
  await settleImages(tester);
}

Future<void> settleImages(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    final waiting = find
        .descendant(of: find.byType(ProjectCard), matching: find.byType(RawImage))
        .evaluate()
        .any((element) => (element.widget as RawImage).image == null);
    if (!waiting) {
      break;
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

Future<void> loadImages(WidgetTester tester) async {
  final projects = [
    'dimri_residents',
    'my-pool',
    'one_code_base',
    'manpower',
    'the_paths_of_memory',
    'agriot',
    'cian',
    'union_radio_one',
    'devfolio',
  ].map((name) => 'assets/projects/${name}_logo.png').toList();
  final images = [
    StaticUtils.mobilePhoto,
    StaticUtils.blackWhitePhoto,
    ...WorkUtils.logos,
    ...projects,
  ];
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.runAsync(() async {
    for (final image in images) {
      await precacheImage(AssetImage(image), tester.element(find.byType(SizedBox)));
    }
  });
}

Future<void> settleResize(WidgetTester tester, Size size, {double pixelRatio = 1}) async {
  tester.view.physicalSize = size * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  await settleImages(tester);
}

ScrollProvider scrollProvider(WidgetTester tester) =>
    Provider.of<ScrollProvider>(tester.element(find.byType(MainPage)), listen: false);

Future<void> finishScroll(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 100));
}

const sectionTypes = [Home, About, Skills, Projects, Contacts];

void expectSectionBelowHeader(WidgetTester tester, int index) {
  final position = scrollProvider(tester).controller.position;
  if (index == 0) {
    expect(position.pixels, 0);
    return;
  }
  final header = find.byWidgetPredicate((widget) => widget is NavBarDesktop || widget is NavBarTablet);
  final sectionTop = tester.getTopLeft(find.byType(sectionTypes[index])).dy;
  final headerBottom = tester.getBottomLeft(header).dy;
  if ((position.pixels - position.maxScrollExtent).abs() < 0.5) {
    expect(sectionTop, greaterThanOrEqualTo(headerBottom - 0.5));
  } else {
    expect(sectionTop, moreOrLessEquals(headerBottom, epsilon: 0.5));
  }
}

bool homeTickersEnabled(WidgetTester tester) =>
    TickerMode.valuesOf(tester.element(find.byType(HomeAnimatedTextKit))).enabled;

Map<String, Object?> snapshot(WidgetTester tester) {
  final result = <String, Object?>{};
  const types = [
    SectionHeading,
    SectionSubHeading,
    NavBarLogo,
    NavBarDesktop,
    NavBarTablet,
    NavBarActionButton,
    AboutMeWidget,
    TechToolsWidget,
    SocialLinks,
    CommunityIconBtn,
    SkillCard,
    ServiceCardBackWidget,
    ProjectCard,
    ContactCard,
  ];
  for (final type in types) {
    final finder = find.byType(type);
    final count = finder.evaluate().length;
    result['$type'] = {for (var i = 0; i < count; i++) tester.getSize(finder.at(i)).toString()}.join(';');
  }
  final typed = find.descendant(of: find.byType(HomeAnimatedTextKit), matching: find.byType(RichText));
  result['typed text size'] = tester.widget<RichText>(typed).text.style?.fontSize;
  for (final type in sectionTypes) {
    result['section $type'] = tester.getSize(find.byType(type)).toString();
  }
  final drawer = find.descendant(of: find.byType(MobileDrawer), matching: find.byType(LocalizedText));
  result['drawer'] = [for (var i = 0; i < drawer.evaluate().length; i++) tester.getSize(drawer.at(i)).toString()].join(';');
  return result;
}

Future<void> openMenu(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> expectSizesFollowResize(
  WidgetTester tester,
  List<(Size, double)> steps, {
  bool openDrawer = false,
}) async {
  final fresh = <(Size, double), Map<String, Object?>>{};
  final ratios = <(Size, double), double>{};
  for (final step in steps.toSet()) {
    await pumpAt(tester, step.$1, pixelRatio: step.$2);
    if (openDrawer) {
      await openMenu(tester);
    }
    await settleResize(tester, step.$1, pixelRatio: step.$2);
    fresh[step] = snapshot(tester);
    ratios[step] = AppDimensions.ratio;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await GetIt.I.reset();
  }
  expect(ratios[steps[0]], isNot(ratios[steps[1]]));

  await pumpAt(tester, steps.first.$1, pixelRatio: steps.first.$2);
  if (openDrawer) {
    await openMenu(tester);
  }
  for (final step in steps) {
    await settleResize(tester, step.$1, pixelRatio: step.$2);
    expect(snapshot(tester), fresh[step], reason: '$step');
    expect(tester.takeException(), isNull, reason: '$step');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(loadFonts);

  tearDown(() => GetIt.I.reset());

  for (final size in sizes) {
    testWidgets('no exceptions at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await pumpAt(tester, size);
      expect(tester.takeException(), isNull);

      for (final type in sectionTypes) {
        expect(find.byType(type), findsOneWidget);
      }
      await scrollToFooter(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('variants at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await pumpAt(tester, size);

      final variants = size.width < 600
          ? [HomeMobile, AboutMobile, SkillsMobile, ProjectsMobile, ContactMobile, NavBarTablet]
          : size.width < 1000
              ? [HomeTablet, AboutTablet, SkillsTablet, ProjectsTablet, ContactTablet, NavBarTablet]
              : [HomeDesktop, AboutDesktop, SkillsDesktop, ProjectsDesktop, ContactDesktop, NavBarDesktop];
      for (final variant in variants) {
        expect(find.byType(variant), findsOneWidget);
      }
    });
  }

  for (final size in sizes) {
    testWidgets('no exceptions at ${size.width.toInt()}x${size.height.toInt()} with pixel ratio 2', (tester) async {
      await pumpAt(tester, size, pixelRatio: 2);
      await scrollToFooter(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [const Size(600, 960), tablet, const Size(999, 800), const Size(844, 390)]) {
    testWidgets('tablet grids at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await pumpAt(tester, size);

      expect(find.byType(CarouselSlider), findsNothing);
      for (final (card, count) in [(SkillCard, 5), (ProjectCard, 9), (ContactCard, 3)]) {
        final cards = find.byType(card);
        expect(cards, findsNWidgets(count));
        final rects = [for (var i = 0; i < count; i++) tester.getRect(cards.at(i))];
        final grid = tester.getRect(find.ancestor(of: cards.first, matching: find.byType(TwoColumnGrid)));
        for (var i = 0; i + 1 < count; i += 2) {
          expect(rects[i].top, rects[i + 1].top);
          expect(rects[i].right, lessThanOrEqualTo(rects[i + 1].left));
          expect(rects[i].width, moreOrLessEquals(rects[i + 1].width));
          if (i > 0) {
            expect(rects[i].top, greaterThan(rects[i - 2].bottom));
          }
        }
        expect(rects.last.center.dx, moreOrLessEquals(grid.center.dx, epsilon: 0.5));
        expect(rects.last.width, moreOrLessEquals(rects.first.width));
        expect(rects.last.top, greaterThan(rects[count - 2].bottom));
        for (final rect in rects) {
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(size.width));
        }
      }
    });

    testWidgets('tablet card backs at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await pumpAt(tester, size);

      for (var i = 0; i < 5; i++) {
        final card = find.byType(SkillCard).at(i);
        final flipCard = find.descendant(of: card, matching: find.byType(FlipCard));
        expect(tester.state<FlipCardState>(flipCard).isFront, isTrue);
        await tester.ensureVisible(card);
        await tester.pump();
        await tester.tap(card);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.state<FlipCardState>(flipCard).isFront, isFalse);
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [950.0, 999.0, 1000.0, 1050.0, 1100.0, 1135.0, 1136.0]) {
    testWidgets('contact titles show once at ${width.toInt()}', (tester) async {
      await pumpAt(tester, Size(width, 800));

      final titles = ['place_label', 'phone_label', 'email_label'];
      for (var i = 0; i < titles.length; i++) {
        final card = find.byType(ContactCard).at(i);
        final title = find.byWidgetPredicate((widget) => widget is LocalizedText && widget.textKey == titles[i]);
        expect(find.descendant(of: card, matching: title), findsOneWidget);
      }
      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
    });
  }

  testWidgets('sizes follow a live window resize', (tester) async {
    await expectSizesFollowResize(tester, const [
      (desktop, 1.0),
      (Size(1000, 1340), 0.75),
      (desktop, 1.0),
      (Size(1100, 1100), 1.0),
      (tablet, 1.0),
      (Size(700, 1200), 1.0),
      (phone, 1.0),
      (Size(500, 844), 1.0),
      (desktop, 1.0),
    ]);
  });

  testWidgets('open drawer sizes follow a live window resize', (tester) async {
    await expectSizesFollowResize(tester, const [
      (tablet, 1.0),
      (Size(700, 1200), 1.0),
      (phone, 1.0),
      (Size(500, 844), 1.0),
      (tablet, 1.0),
    ], openDrawer: true);
  });

  testWidgets('a pixel ratio change alone updates sizes', (tester) async {
    await pumpAt(tester, phone, pixelRatio: 3);
    final expected = tester.getSize(find.byType(SectionHeading).first);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await GetIt.I.reset();

    await pumpAt(tester, phone);
    expect(tester.getSize(find.byType(SectionHeading).first), isNot(expected));
    useSize(tester, phone, pixelRatio: 3);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(SectionHeading).first), expected);
  });

  for (final size in [phone, tablet, desktop]) {
    testWidgets('scrollTo lands each section below the header at ${size.width.toInt()}', (tester) async {
      await pumpAt(tester, size);

      for (final index in [1, 2, 3, 4, 0, 3]) {
        scrollProvider(tester).scrollTo(index);
        await finishScroll(tester);
        expectSectionBelowHeader(tester, index);
      }
      await tester.tap(find.byIcon(Icons.arrow_drop_up_outlined));
      await finishScroll(tester);
      expect(scrollProvider(tester).controller.offset, 0);
    });

    testWidgets('Projects navigation control at ${size.width.toInt()}', (tester) async {
      await pumpAt(tester, size);

      if (size.width < 1000) {
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.descendant(of: find.byType(MobileDrawer), matching: find.text('PROJECTS')));
      } else {
        await tester.tap(find.descendant(of: find.byType(NavBarDesktop), matching: find.text('PROJECTS')));
      }
      await finishScroll(tester);
      expectSectionBelowHeader(tester, 3);
    });

    testWidgets('Home tickers pause off screen at ${size.width.toInt()}', (tester) async {
      await pumpAt(tester, size);
      expect(homeTickersEnabled(tester), isTrue);

      scrollProvider(tester).scrollTo(3);
      await finishScroll(tester);
      expect(homeTickersEnabled(tester), isFalse);

      scrollProvider(tester).scrollTo(0);
      await finishScroll(tester);
      expect(homeTickersEnabled(tester), isTrue);
    });
  }

  testWidgets('Home tickers follow a resize without scrolling', (tester) async {
    await pumpAt(tester, const Size(800, 600));
    final controller = scrollProvider(tester).controller;
    controller.jumpTo(700);
    await tester.pump();
    await tester.pump();
    expect(homeTickersEnabled(tester), isFalse);

    await settleResize(tester, const Size(800, 1280));
    expect(controller.offset, 700);
    expect(homeTickersEnabled(tester), isTrue);

    await settleResize(tester, const Size(800, 600));
    expect(homeTickersEnabled(tester), isFalse);
  });
}
