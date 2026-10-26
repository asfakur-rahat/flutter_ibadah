import 'package:flutter/painting.dart';

import 'ibadah_theme.dart';

/// Per-element text styles for `IbadahWidget`.
///
/// Every field is optional. A field left `null` keeps the package's default
/// look for that element, which is derived from the host app's
/// `Theme.of(context).textTheme` and coloured from the [IbadahTheme].
///
/// A style you do pass is **merged** onto that default rather than replacing
/// it, so you only need to name what you want to change:
///
/// ```dart
/// IbadahWidget(
///   currentLocale: 'en',
///   ibadahTheme: IbadahTheme.light(),
///   textStyles: const IbadahTextStyles(
///     title: TextStyle(fontSize: 22),            // keeps titleLarge otherwise
///     countdown: TextStyle(fontWeight: FontWeight.w700), // keeps its colour
///     currentPrayerName: TextStyle(fontWeight: FontWeight.bold),
///   ),
/// )
/// ```
///
/// To discard the default entirely, pass a style with `inherit: false`; it is
/// then used exactly as given.
///
/// The five prayer columns are layered: the default (which carries the
/// past / current / upcoming colour from [IbadahTheme]), then [prayerName] or
/// [prayerTime], then the matching per-state field — [previousPrayerName],
/// [currentPrayerName] or [upcomingPrayerName] (and the `*Time` equivalents).
class IbadahTextStyles {
  /// Creates a set of text style overrides. Every field defaults to `null`,
  /// meaning "keep the package default".
  const IbadahTextStyles({
    this.title,
    this.location,
    this.nextPrayerName,
    this.nextPrayerTime,
    this.countdown,
    this.prayerName,
    this.prayerTime,
    this.previousPrayerName,
    this.previousPrayerTime,
    this.currentPrayerName,
    this.currentPrayerTime,
    this.upcomingPrayerName,
    this.upcomingPrayerTime,
    this.errorMessage,
    this.retryButton,
    this.searchText,
    this.searchHint,
    this.locationListTitle,
    this.locationListSubtitle,
  });

  /// The header title, `IbadahStrings.ibadah`.
  ///
  /// Default: `textTheme.titleLarge`.
  final TextStyle? title;

  /// The selected location shown in the header's location chip.
  ///
  /// Default: `textTheme.bodyLarge`.
  final TextStyle? location;

  /// The "Upcoming: Asr" line above the countdown.
  ///
  /// Default: `textTheme.titleMedium`, bold.
  final TextStyle? nextPrayerName;

  /// The next prayer's clock time beside its name, e.g. "( 3:45 PM )".
  ///
  /// Default: `textTheme.bodyMedium`.
  final TextStyle? nextPrayerTime;

  /// The "Start in: 01:02:03" countdown.
  ///
  /// Default: `textTheme.labelLarge` in [IbadahTheme.currentPrayerColor].
  final TextStyle? countdown;

  /// The prayer name in each of the five columns.
  ///
  /// Default: `textTheme.titleSmall` at a responsive 14sp, coloured by the
  /// prayer's state from [IbadahTheme]. Applied to every column, before the
  /// per-state fields below.
  final TextStyle? prayerName;

  /// The start time in each of the five columns.
  ///
  /// Same default and layering as [prayerName].
  final TextStyle? prayerTime;

  /// Layered over [prayerName] for prayers whose time has already passed
  /// today. Their default colour is [IbadahTheme.previousPrayerColor].
  final TextStyle? previousPrayerName;

  /// Layered over [prayerTime] for prayers whose time has already passed
  /// today.
  final TextStyle? previousPrayerTime;

  /// Layered over [prayerName] for the highlighted prayer — the one the
  /// countdown is counting down to. Its default colour is
  /// [IbadahTheme.currentPrayerColor].
  final TextStyle? currentPrayerName;

  /// Layered over [prayerTime] for the highlighted prayer.
  final TextStyle? currentPrayerTime;

  /// Layered over [prayerName] for the prayers still to come after the
  /// highlighted one. Their default colour is
  /// [IbadahTheme.upcomingPrayerColor].
  final TextStyle? upcomingPrayerName;

  /// Layered over [prayerTime] for the prayers still to come after the
  /// highlighted one.
  final TextStyle? upcomingPrayerTime;

  /// The message shown when prayer times could not be loaded.
  ///
  /// Default: `textTheme.bodyMedium` in [IbadahTheme.foregroundOnBackground].
  final TextStyle? errorMessage;

  /// The label of the Retry button shown after a failed fetch.
  ///
  /// Default: the `TextButton` label style, in [IbadahTheme.primaryColor].
  final TextStyle? retryButton;

  /// The text typed into the location picker's search field.
  ///
  /// Default: `textTheme.bodyMedium`.
  final TextStyle? searchText;

  /// The location picker's search placeholder, `IbadahStrings.searchHintText`.
  ///
  /// Merged onto [searchText], then onto the platform's secondary-label grey.
  final TextStyle? searchHint;

  /// The location name on each row of the location picker.
  ///
  /// Default: the `ListTile` title style.
  final TextStyle? locationListTitle;

  /// The country under each location in the picker. Only shown when the
  /// location list spans more than one country.
  ///
  /// Default: the `ListTile` subtitle style.
  final TextStyle? locationListSubtitle;

  /// Returns a copy with the given fields replaced.
  IbadahTextStyles copyWith({
    TextStyle? title,
    TextStyle? location,
    TextStyle? nextPrayerName,
    TextStyle? nextPrayerTime,
    TextStyle? countdown,
    TextStyle? prayerName,
    TextStyle? prayerTime,
    TextStyle? previousPrayerName,
    TextStyle? previousPrayerTime,
    TextStyle? currentPrayerName,
    TextStyle? currentPrayerTime,
    TextStyle? upcomingPrayerName,
    TextStyle? upcomingPrayerTime,
    TextStyle? errorMessage,
    TextStyle? retryButton,
    TextStyle? searchText,
    TextStyle? searchHint,
    TextStyle? locationListTitle,
    TextStyle? locationListSubtitle,
  }) {
    return IbadahTextStyles(
      title: title ?? this.title,
      location: location ?? this.location,
      nextPrayerName: nextPrayerName ?? this.nextPrayerName,
      nextPrayerTime: nextPrayerTime ?? this.nextPrayerTime,
      countdown: countdown ?? this.countdown,
      prayerName: prayerName ?? this.prayerName,
      prayerTime: prayerTime ?? this.prayerTime,
      previousPrayerName: previousPrayerName ?? this.previousPrayerName,
      previousPrayerTime: previousPrayerTime ?? this.previousPrayerTime,
      currentPrayerName: currentPrayerName ?? this.currentPrayerName,
      currentPrayerTime: currentPrayerTime ?? this.currentPrayerTime,
      upcomingPrayerName: upcomingPrayerName ?? this.upcomingPrayerName,
      upcomingPrayerTime: upcomingPrayerTime ?? this.upcomingPrayerTime,
      errorMessage: errorMessage ?? this.errorMessage,
      retryButton: retryButton ?? this.retryButton,
      searchText: searchText ?? this.searchText,
      searchHint: searchHint ?? this.searchHint,
      locationListTitle: locationListTitle ?? this.locationListTitle,
      locationListSubtitle: locationListSubtitle ?? this.locationListSubtitle,
    );
  }
}
