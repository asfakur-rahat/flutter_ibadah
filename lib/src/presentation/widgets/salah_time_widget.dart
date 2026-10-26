import 'package:flutter/material.dart';
import 'package:flutter_ibadah/src/core/utils/svg_color_mapper.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/utils/common_utils.dart';
import '../../domain/entities/salat_time_table_entity.dart';
import '../core/ibadah_layout.dart';
import '../core/ibadah_strings.dart';
import '../core/ibadah_text_styles.dart';
import '../core/ibadah_theme.dart';

class SalahTimeWidget extends StatelessWidget {
  final String iconPath;
  final String title;
  final DateTime? startTime;
  final IbadahTheme ibadahTheme;
  final IbadahTextStyles textStyles;
  final List<String> supportedLocals;
  final List<IbadahStrings> ibadahStrings;
  final String currentLocale;
  final String currentPrayer;

  /// UTC offset of the city these times belong to, so they render in its
  /// wall clock rather than the device's.
  final Duration? utcOffset;

  /// Icon and text sizes for the row this column sits in.
  final IbadahDimensions dimensions;

  const SalahTimeWidget({
    super.key,
    required this.iconPath,
    required this.title,
    required this.startTime,
    required this.ibadahTheme,
    this.textStyles = const IbadahTextStyles(),
    required this.currentLocale,
    required this.supportedLocals,
    required this.ibadahStrings,
    required this.currentPrayer,
    this.utcOffset,
    this.dimensions = const IbadahDimensions.regular(),
  });

  bool _isActive(DateTime? time) {
    if (time == null) return false;
    return DateTime.now().isBefore(time);
  }

  bool _isCurrentPrayer() {
    return title == currentPrayer;
  }

  /// The theme colour for this prayer's past / current / upcoming state.
  Color get _stateColor => _isActive(startTime)
      ? _isCurrentPrayer()
          ? ibadahTheme.currentPrayerColor
          : ibadahTheme.upcomingPrayerColor
      : ibadahTheme.previousPrayerColor;

  /// Layers the host's base and per-state overrides onto [defaultStyle].
  TextStyle? _resolveStyle(
    TextStyle? defaultStyle, {
    required TextStyle? base,
    required TextStyle? previous,
    required TextStyle? current,
    required TextStyle? upcoming,
  }) {
    final TextStyle? stateStyle = !_isActive(startTime)
        ? previous
        : _isCurrentPrayer()
            ? current
            : upcoming;
    return CommonUtils.mergeTextStyle(
      CommonUtils.mergeTextStyle(defaultStyle, base),
      stateStyle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          color: _stateColor,
          fontSize: dimensions.prayerFontSize,
        );
    // Shrinks rather than overflows when five columns do not fit — a cover
    // screen, or a large accessibility text scale.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _stateColor,
                  width: _isActive(startTime) ? 1.5 : 0.5,
                ),
                color: ibadahTheme.salatIconBackground != null
                    ? _isActive(startTime)
                        ? ibadahTheme.salatIconBackground
                        : ibadahTheme.salatIconBackground?.withAlpha(100)
                    : const Color(0XffF8F8FF)),
            child: Padding(
              padding: EdgeInsets.all(dimensions.iconPadding),
              child: Center(
                child: SvgPicture(
                  SvgAssetLoader(
                    iconPath,
                    packageName: 'flutter_ibadah',
                    colorMapper: SvgColorMapper(
                      toColor: _stateColor,
                    ),
                  ),
                  height: dimensions.iconSize,
                  width: dimensions.iconSize,
                ),
              ),
            ),
          ),
          SizedBox(height: dimensions.labelGap),
          Text(
            title,
            style: _resolveStyle(
              defaultStyle,
              base: textStyles.prayerName,
              previous: textStyles.previousPrayerName,
              current: textStyles.currentPrayerName,
              upcoming: textStyles.upcomingPrayerName,
            ),
          ),
          // const SizedBox(height: 4),
          Text(
            CommonUtils.formatNumber(
              CommonUtils.formatTimeDefault(
                startTime,
                am: CommonUtils.getIbadahString(
                  supportedLocals: supportedLocals,
                  ibadahStrings: ibadahStrings,
                  currentLocale: currentLocale,
                ).am,
                pm: CommonUtils.getIbadahString(
                  supportedLocals: supportedLocals,
                  ibadahStrings: ibadahStrings,
                  currentLocale: currentLocale,
                ).pm,
                utcOffset: utcOffset,
              ),
              locale: currentLocale,
            ),
            style: _resolveStyle(
              defaultStyle,
              base: textStyles.prayerTime,
              previous: textStyles.previousPrayerTime,
              current: textStyles.currentPrayerTime,
              upcoming: textStyles.upcomingPrayerTime,
            ),
          ),
        ],
      ),
    );
  }
}

/// The five prayer columns, each given an equal share of the row.
class PrayerTimesRow extends StatelessWidget {
  final SalatTimeTableEntity timeTable;
  final String currentPrayer;
  final IbadahTheme ibadahTheme;
  final IbadahTextStyles textStyles;
  final List<String> supportedLocals;
  final List<IbadahStrings> ibadahStrings;
  final String currentLocale;
  final IbadahDimensions dimensions;

  const PrayerTimesRow({
    super.key,
    required this.timeTable,
    required this.currentPrayer,
    required this.ibadahTheme,
    this.textStyles = const IbadahTextStyles(),
    required this.supportedLocals,
    required this.ibadahStrings,
    required this.currentLocale,
    this.dimensions = const IbadahDimensions.regular(),
  });

  @override
  Widget build(BuildContext context) {
    final strings = CommonUtils.getIbadahString(
      supportedLocals: supportedLocals,
      ibadahStrings: ibadahStrings,
      currentLocale: currentLocale,
    );

    Widget column(String title, String iconPath, DateTime? startTime) {
      return Expanded(
        child: SalahTimeWidget(
          // Titles are what `currentPrayer` is matched against, so they must
          // come from the same `getIbadahString` lookup as NextPrayerWidget's.
          key: ValueKey(title + currentLocale),
          ibadahTheme: ibadahTheme,
          textStyles: textStyles,
          currentLocale: currentLocale,
          supportedLocals: supportedLocals,
          ibadahStrings: ibadahStrings,
          iconPath: iconPath,
          title: title,
          startTime: startTime,
          currentPrayer: currentPrayer,
          utcOffset: timeTable.utcOffset,
          dimensions: dimensions,
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        column(strings.fajr, 'assets/icons/ic_fajr.svg', timeTable.fajr),
        timeTable.isFriday
            ? column(
                strings.jummah, 'assets/icons/ic_jummah.svg', timeTable.dhuhr)
            : column(
                strings.dhuhr, 'assets/icons/ic_duhr.svg', timeTable.dhuhr),
        column(strings.asr, 'assets/icons/ic_asr.svg', timeTable.asr),
        column(
            strings.maghrib, 'assets/icons/ic_maghrib.svg', timeTable.maghrib),
        column(strings.isha, 'assets/icons/ic_isha.svg', timeTable.isha),
      ],
    );
  }
}
