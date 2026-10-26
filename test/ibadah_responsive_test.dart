import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_ibadah/flutter_ibadah.dart';
import 'package:flutter_ibadah/src/domain/entities/salat_time_table_entity.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_layout.dart';
import 'package:flutter_ibadah/src/presentation/widgets/next_prayer_widget.dart';
import 'package:flutter_ibadah/src/presentation/widgets/salah_time_widget.dart';
import 'package:flutter_test/flutter_test.dart';

/// Layout across screen sizes, pixel densities, text scales and foldable
/// postures. The network is never reached: `IbadahWidget` renders its header,
/// countdown fallback and empty prayer columns before any fetch resolves, and
/// `PrayerTimesRow` is built directly where real times are needed.
void main() {
  /// `NextPrayerWidget` ticks once a second forever, so `pumpAndSettle` never
  /// settles. Pump a bounded amount instead — enough for a route transition.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Sizes the test view to [width]×[height] logical pixels at [dpr].
  void setView(
    WidgetTester tester, {
    required double width,
    double height = 900,
    double dpr = 1,
  }) {
    tester.view.devicePixelRatio = dpr;
    tester.view.physicalSize = Size(width * dpr, height * dpr);
    addTearDown(tester.view.reset);
  }

  Widget host(Widget child, {double textScale = 1}) => MaterialApp(
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: app!,
        ),
        home: Scaffold(body: Center(child: child)),
      );

  IbadahWidget ibadah() => IbadahWidget(
        ibadahTheme: IbadahTheme.light(),
        currentLocale: 'en',
        locations: const [
          IbadahLocation(city: 'Santa Cruz de la Sierra', country: 'Bolivia'),
        ],
      );

  /// A full timetable, with times late enough in the day to be wide.
  SalatTimeTableEntity timetable() {
    final base = DateTime(2026, 10, 23);
    return SalatTimeTableEntity(
      fajr: base.add(const Duration(hours: 4, minutes: 58)),
      dhuhr: base.add(const Duration(hours: 12, minutes: 59)),
      asr: base.add(const Duration(hours: 16, minutes: 18)),
      maghrib: base.add(const Duration(hours: 18, minutes: 48)),
      isha: base.add(const Duration(hours: 20, minutes: 11)),
      isFriday: true,
      utcOffset: const Duration(hours: 6),
    );
  }

  group('No overflow', () {
    for (final width in [280.0, 320.0, 360.0, 412.0, 600.0, 840.0, 1280.0]) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('IbadahWidget at ${width}dp, ${textScale}x text',
            (tester) async {
          setView(tester, width: width);
          await tester.pumpWidget(host(ibadah(), textScale: textScale));
          await settle(tester);
          expect(tester.takeException(), isNull);
        });

        testWidgets('PrayerTimesRow at ${width}dp, ${textScale}x text',
            (tester) async {
          setView(tester, width: width);
          await tester.pumpWidget(host(
            textScale: textScale,
            SizedBox(
              width: width - 16,
              child: PrayerTimesRow(
                timeTable: timetable(),
                currentPrayer: 'Asr',
                ibadahTheme: IbadahTheme.light(),
                supportedLocals: const ['en'],
                ibadahStrings: const [IbadahStrings()],
                currentLocale: 'en',
                dimensions: IbadahDimensions.forWidth(width - 16),
              ),
            ),
          ));
          expect(tester.takeException(), isNull);
          expect(find.text("Jum'ah"), findsOneWidget);
        });
      }
    }
  });

  group('Pixel density', () {
    testWidgets('prayer text size depends on logical width, not density',
        (tester) async {
      final sizes = <double>[];
      for (final dpr in [1.0, 2.0, 3.5]) {
        setView(tester, width: 412, dpr: dpr);
        await tester.pumpWidget(host(ibadah()));
        sizes.add(tester.widget<Text>(find.text('Fajr')).style!.fontSize!);
      }
      expect(sizes.toSet(), hasLength(1), reason: '$sizes');
    });

    testWidgets('prayer text stays within its clamp', (tester) async {
      setView(tester, width: 280);
      await tester.pumpWidget(host(ibadah()));
      final narrow = tester.widget<Text>(find.text('Fajr')).style!.fontSize!;

      setView(tester, width: 2400);
      await tester.pumpWidget(host(ibadah()));
      final wide = tester.widget<Text>(find.text('Fajr')).style!.fontSize!;

      expect(narrow, closeTo(12 * .85, 0.01));
      expect(wide, closeTo(12 * 1.25, 0.01));
    });
  });

  group('Breakpoint', () {
    testWidgets('below 600dp the countdown is stacked above the prayers',
        (tester) async {
      setView(tester, width: 412);
      await tester.pumpWidget(host(ibadah()));
      final countdown = tester.getRect(find.byType(NextPrayerWidget));
      final fajr = tester.getRect(find.text('Fajr'));
      expect(countdown.bottom, lessThanOrEqualTo(fajr.top));
    });

    testWidgets('from 600dp the countdown sits beside the prayers',
        (tester) async {
      setView(tester, width: 840);
      await tester.pumpWidget(host(ibadah()));
      final countdown = tester.getRect(find.byType(NextPrayerWidget));
      final fajr = tester.getRect(find.text('Fajr'));
      expect(countdown.right, lessThanOrEqualTo(fajr.left));
      expect(find.byType(VerticalDivider), findsOneWidget);
    });

    testWidgets('crossing the breakpoint keeps the countdown state',
        (tester) async {
      setView(tester, width: 412);
      await tester.pumpWidget(host(ibadah()));
      final before = tester.state(find.byType(NextPrayerWidget));

      setView(tester, width: 840);
      await tester.pump();
      expect(tester.state(find.byType(NextPrayerWidget)), same(before));
    });
  });

  group('Foldables', () {
    /// No piece of text may straddle the separating feature [hinge].
    void expectNothingOn(WidgetTester tester, Rect hinge) {
      for (final element in find.byType(Text).evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        final crosses = hinge.width == 0
            ? rect.left < hinge.left && rect.right > hinge.left
            : rect.overlaps(hinge);
        expect(crosses, isFalse,
            reason: '"${(element.widget as Text).data}" at $rect');
      }
    }

    Future<void> pumpWithFeature(
      WidgetTester tester,
      DisplayFeature feature,
    ) async {
      setView(tester, width: 800, height: 600);
      tester.view.displayFeatures = [feature];
      await tester.pumpWidget(host(ibadah()));
      // The hinge is measured after the first layout, then applied.
      await tester.pump();
    }

    testWidgets('splits the content around a hinge', (tester) async {
      const hinge = Rect.fromLTWH(390, 0, 20, 600);
      await pumpWithFeature(
        tester,
        const DisplayFeature(
          bounds: hinge,
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
      );

      expect(tester.takeException(), isNull);
      expectNothingOn(tester, hinge);
      expect(tester.getRect(find.text('Fajr')).left,
          greaterThanOrEqualTo(hinge.right));
      expect(tester.getRect(find.byType(NextPrayerWidget)).right,
          lessThanOrEqualTo(hinge.left));
      expect(find.byType(VerticalDivider), findsNothing,
          reason: 'the hinge itself separates the panes');
    });

    testWidgets('splits at a half-open fold', (tester) async {
      const fold = Rect.fromLTWH(400, 0, 0, 600);
      await pumpWithFeature(
        tester,
        const DisplayFeature(
          bounds: fold,
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      );

      expect(tester.takeException(), isNull);
      expectNothingOn(tester, fold);
      expect(tester.getRect(find.text('Fajr')).left,
          greaterThanOrEqualTo(fold.left));
    });

    testWidgets('a flat fold does not split', (tester) async {
      await pumpWithFeature(
        tester,
        const DisplayFeature(
          bounds: Rect.fromLTWH(400, 0, 0, 600),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureFlat,
        ),
      );
      expect(find.byType(VerticalDivider), findsOneWidget,
          reason: 'the ordinary two-pane layout');
    });
  });

  group('separatingVerticalFeature', () {
    const widgetRect = Rect.fromLTWH(100, 50, 600, 300);

    DisplayFeature feature(
      Rect bounds, {
      DisplayFeatureType type = DisplayFeatureType.hinge,
      DisplayFeatureState state = DisplayFeatureState.unknown,
    }) =>
        DisplayFeature(bounds: bounds, type: type, state: state);

    test('converts a crossing hinge to local coordinates', () {
      final local = separatingVerticalFeature(
        widgetRect,
        [feature(const Rect.fromLTWH(390, 0, 20, 900))],
      );
      expect(local, const Rect.fromLTWH(290, 0, 20, 300));
    });

    test('ignores a hinge beside the widget', () {
      expect(
        separatingVerticalFeature(
          widgetRect,
          [feature(const Rect.fromLTWH(720, 0, 20, 900))],
        ),
        isNull,
      );
    });

    test('ignores a horizontal (tabletop) hinge', () {
      expect(
        separatingVerticalFeature(
          widgetRect,
          [feature(const Rect.fromLTWH(0, 190, 800, 20))],
        ),
        isNull,
      );
    });

    test('a zero-width fold separates only when half open', () {
      const bounds = Rect.fromLTWH(400, 0, 0, 900);
      expect(
        separatingVerticalFeature(widgetRect, [
          feature(bounds,
              type: DisplayFeatureType.fold,
              state: DisplayFeatureState.postureFlat),
        ]),
        isNull,
      );
      expect(
        separatingVerticalFeature(widgetRect, [
          feature(bounds,
              type: DisplayFeatureType.fold,
              state: DisplayFeatureState.postureHalfOpened),
        ]),
        const Rect.fromLTWH(300, 0, 0, 300),
      );
    });

    test('ignores a cutout', () {
      expect(
        separatingVerticalFeature(widgetRect, [
          feature(const Rect.fromLTWH(380, 50, 40, 40),
              type: DisplayFeatureType.cutout),
        ]),
        isNull,
        reason: 'a punch-hole camera has bounds but separates nothing',
      );
    });
  });

  group('Location sheet', () {
    testWidgets('shows several rows on a landscape phone', (tester) async {
      setView(tester, width: 844, height: 390);
      await tester.pumpWidget(host(IbadahWidget(
        ibadahTheme: IbadahTheme.light(),
        currentLocale: 'en',
      )));
      await tester.tap(find.byIcon(Icons.location_pin));
      await settle(tester);

      expect(tester.takeException(), isNull);
      // ListTile rows are 56dp with 8dp gaps; three need 184dp.
      expect(tester.getSize(find.byType(ListView)).height,
          greaterThanOrEqualTo(184));
    });

    testWidgets('opens on the widget\'s side of a hinge', (tester) async {
      setView(tester, width: 800, height: 600);
      tester.view.displayFeatures = const [
        DisplayFeature(
          bounds: Rect.fromLTWH(390, 0, 20, 600),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
      ];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              const Spacer(),
              SizedBox(width: 380, child: ibadah()),
            ],
          ),
        ),
      ));
      await tester.tap(find.byIcon(Icons.location_pin));
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byType(ListView)).left,
          greaterThanOrEqualTo(410));
    });
  });
}
