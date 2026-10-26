import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_ibadah/flutter_ibadah.dart';
import 'package:flutter_ibadah/src/domain/entities/salat_time_table_entity.dart';
import 'package:flutter_ibadah/src/presentation/widgets/next_prayer_widget.dart';
import 'package:flutter_ibadah/src/presentation/widgets/salah_time_widget.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every `IbadahTextStyles` field is merged onto the package default for its
/// element, so these tests check both halves: the override lands, and what it
/// does not mention survives. The network is never reached — the widgets are
/// either built directly or rendered before any fetch resolves.
void main() {
  /// `NextPrayerWidget` ticks once a second forever, so `pumpAndSettle` never
  /// settles. Pump a bounded amount instead — enough for a route transition.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Widget host(Widget child) =>
      MaterialApp(home: Scaffold(body: Center(child: child)));

  TextTheme textThemeOf(WidgetTester tester, Finder finder) =>
      Theme.of(tester.element(finder)).textTheme;

  /// The style actually painted, after any `DefaultTextStyle` merge — needed
  /// where the default comes from an ancestor such as a `ListTile`.
  TextStyle? paintedStyle(WidgetTester tester, Finder finder) =>
      tester.renderObject<RenderParagraph>(finder).text.style;

  group('IbadahTextStyles', () {
    test('copyWith replaces only the given fields', () {
      const original = IbadahTextStyles(
        title: TextStyle(fontSize: 20),
        countdown: TextStyle(fontWeight: FontWeight.w700),
      );
      final copy = original.copyWith(title: const TextStyle(fontSize: 30));

      expect(copy.title?.fontSize, 30);
      expect(copy.countdown, original.countdown);
      expect(copy.prayerName, isNull);
    });
  });

  group('IbadahWidget header', () {
    testWidgets('keeps the default title style when no overrides are given',
        (tester) async {
      await tester.pumpWidget(host(IbadahWidget(
        ibadahTheme: IbadahTheme.light(),
        currentLocale: 'en',
      )));

      final title = find.text('Ibadah');
      expect(
        tester.widget<Text>(title).style,
        textThemeOf(tester, title).titleLarge,
      );
    });

    testWidgets('merges a title override onto the default', (tester) async {
      await tester.pumpWidget(host(IbadahWidget(
        ibadahTheme: IbadahTheme.light(),
        currentLocale: 'en',
        textStyles: const IbadahTextStyles(
          title: TextStyle(fontSize: 31, letterSpacing: 2),
        ),
      )));

      final title = find.text('Ibadah');
      final style = tester.widget<Text>(title).style!;
      final defaults = textThemeOf(tester, title).titleLarge!;
      expect(style.fontSize, 31);
      expect(style.letterSpacing, 2);
      expect(style.fontWeight, defaults.fontWeight);
      expect(style.color, defaults.color);
    });

    testWidgets('an inherit: false override replaces the default outright',
        (tester) async {
      const replacement = TextStyle(inherit: false, fontSize: 12);
      await tester.pumpWidget(host(IbadahWidget(
        ibadahTheme: IbadahTheme.light(),
        currentLocale: 'en',
        textStyles: const IbadahTextStyles(title: replacement),
      )));

      expect(tester.widget<Text>(find.text('Ibadah')).style, replacement);
    });

    testWidgets('styles the selected location chip', (tester) async {
      await tester.pumpWidget(host(IbadahWidget(
        ibadahTheme: IbadahTheme.light(),
        currentLocale: 'en',
        textStyles: const IbadahTextStyles(
          location: TextStyle(fontStyle: FontStyle.italic),
        ),
      )));

      final chip = find.text('Dhaka');
      final style = tester.widget<Text>(chip).style!;
      expect(style.fontStyle, FontStyle.italic);
      expect(style.fontSize, textThemeOf(tester, chip).bodyLarge!.fontSize);
    });
  });

  group('NextPrayerWidget', () {
    final now = DateTime.now();
    final salatTimes = SalatTimeTableEntity(
      fajr: now.add(const Duration(hours: 1)),
      dhuhr: now.add(const Duration(hours: 3)),
      asr: now.add(const Duration(hours: 4)),
      maghrib: now.add(const Duration(hours: 6)),
      isha: now.add(const Duration(hours: 7)),
    );

    Widget nextPrayer(SalatTimeTableEntity times, IbadahTextStyles styles) =>
        host(NextPrayerWidget(
          salatTimes: times,
          ibadahTheme: IbadahTheme.light(),
          textStyles: styles,
          ibadahStrings: const [IbadahStrings()],
          supportedLocals: const ['en'],
          currentLocale: 'en',
          getNextPrayerName: (_) {},
        ));

    testWidgets('merges the name, time and countdown overrides',
        (tester) async {
      await tester.pumpWidget(nextPrayer(
        salatTimes,
        const IbadahTextStyles(
          nextPrayerName: TextStyle(fontSize: 25),
          nextPrayerTime: TextStyle(fontSize: 11),
          countdown: TextStyle(fontSize: 19),
        ),
      ));
      await tester.pump(const Duration(seconds: 1));

      final name = tester.widget<Text>(find.textContaining('Upcoming:')).style!;
      expect(name.fontSize, 25);
      expect(name.fontWeight, FontWeight.bold, reason: 'default is bold');

      final time = tester.widget<Text>(find.textContaining('( ')).style!;
      expect(time.fontSize, 11);

      final countdown =
          tester.widget<Text>(find.textContaining('Start in:')).style!;
      expect(countdown.fontSize, 19);
      expect(countdown.color, IbadahTheme.light().currentPrayerColor,
          reason: 'colour comes from the theme unless overridden');
    });

    testWidgets('styles the fallback with errorMessage', (tester) async {
      await tester.pumpWidget(nextPrayer(
        const SalatTimeTableEntity(),
        const IbadahTextStyles(errorMessage: TextStyle(fontSize: 17)),
      ));

      expect(
        tester.widget<Text>(find.text('Something went wrong')).style?.fontSize,
        17,
      );
    });
  });

  group('SalahTimeWidget', () {
    final theme = IbadahTheme.light();
    const styles = IbadahTextStyles(
      prayerName: TextStyle(fontSize: 10, letterSpacing: 1),
      prayerTime: TextStyle(fontSize: 9),
      previousPrayerName: TextStyle(fontStyle: FontStyle.italic),
      previousPrayerTime: TextStyle(decoration: TextDecoration.lineThrough),
      currentPrayerName: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
      currentPrayerTime: TextStyle(color: Color(0xFFFF0000)),
      upcomingPrayerName: TextStyle(fontStyle: FontStyle.normal),
    );

    Widget column(String title, DateTime start, {required String current}) =>
        host(SalahTimeWidget(
          iconPath: 'assets/icons/ic_fajr.svg',
          title: title,
          startTime: start,
          ibadahTheme: theme,
          textStyles: styles,
          currentLocale: 'en',
          supportedLocals: const ['en'],
          ibadahStrings: const [IbadahStrings()],
          currentPrayer: current,
        ));

    testWidgets('a passed prayer gets the base and then the previous layer',
        (tester) async {
      final start = DateTime.now().subtract(const Duration(hours: 2));
      await tester.pumpWidget(column('Fajr', start, current: 'Asr'));

      final name = tester.widget<Text>(find.text('Fajr')).style!;
      expect(name.fontSize, 10);
      expect(name.letterSpacing, 1);
      expect(name.fontStyle, FontStyle.italic);
      expect(name.color, theme.previousPrayerColor);

      final time = tester
          .widgetList<Text>(find.byType(Text))
          .firstWhere((t) => t.data != 'Fajr')
          .style!;
      expect(time.fontSize, 9);
      expect(time.decoration, TextDecoration.lineThrough);
      expect(time.color, theme.previousPrayerColor);
    });

    testWidgets('the current prayer layers its own style over the base',
        (tester) async {
      final start = DateTime.now().add(const Duration(hours: 1));
      await tester.pumpWidget(column('Asr', start, current: 'Asr'));

      final name = tester.widget<Text>(find.text('Asr')).style!;
      expect(name.fontSize, 18, reason: 'per-state beats the base');
      expect(name.fontWeight, FontWeight.w900);
      expect(name.letterSpacing, 1, reason: 'the base still applies');
      expect(name.color, theme.currentPrayerColor);

      final time = tester
          .widgetList<Text>(find.byType(Text))
          .firstWhere((t) => t.data != 'Asr')
          .style!;
      expect(time.color, const Color(0xFFFF0000),
          reason: 'an explicit colour overrides the state colour');
    });

    testWidgets('an upcoming prayer keeps the upcoming colour', (tester) async {
      final start = DateTime.now().add(const Duration(hours: 3));
      await tester.pumpWidget(column('Isha', start, current: 'Asr'));

      final name = tester.widget<Text>(find.text('Isha')).style!;
      expect(name.fontStyle, FontStyle.normal);
      expect(name.fontSize, 10);
      expect(name.color, theme.upcomingPrayerColor);
    });
  });

  group('Location picker', () {
    testWidgets('styles rows and the search field', (tester) async {
      await tester.pumpWidget(host(IbadahWidget(
        ibadahTheme: IbadahTheme.light(),
        currentLocale: 'en',
        locations: const [
          IbadahLocation(city: 'Mecca', country: 'Saudi Arabia'),
          IbadahLocation(city: 'Istanbul', country: 'Turkey'),
        ],
        textStyles: const IbadahTextStyles(
          locationListTitle: TextStyle(fontSize: 21),
          locationListSubtitle: TextStyle(fontStyle: FontStyle.italic),
          searchText: TextStyle(fontSize: 13),
          searchHint: TextStyle(fontWeight: FontWeight.w300),
        ),
      )));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.location_pin));
      await settle(tester);

      final row = find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Istanbul'),
      );
      expect(paintedStyle(tester, row)?.fontSize, 21);

      final subtitle = paintedStyle(tester, find.text('Turkey'))!;
      expect(subtitle.fontStyle, FontStyle.italic);
      expect(subtitle.fontSize, isNotNull,
          reason: 'merged onto the ListTile subtitle default');

      final hint = paintedStyle(tester, find.text('Search location'))!;
      expect(hint.fontWeight, FontWeight.w300);
      expect(hint.fontSize, 13, reason: 'the hint inherits searchText');
      expect(hint.color, isNotNull, reason: 'keeps the placeholder grey');

      expect(tester.takeException(), isNull);
    });
  });
}
