import 'package:flutter/material.dart';
import 'package:flutter_ibadah/src/core/utils/svg_color_mapper.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/utils/common_utils.dart';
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
          fontSize: CommonUtils.getSp(14, context),
        );
    return SizedBox(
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
              padding: const EdgeInsets.all(10.0),
              child: Center(
                child: SvgPicture(
                  SvgAssetLoader(
                    iconPath,
                    packageName: 'flutter_ibadah',
                    colorMapper: SvgColorMapper(
                      toColor: _stateColor,
                    ),
                  ),
                  height: 30,
                  width: 30,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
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
