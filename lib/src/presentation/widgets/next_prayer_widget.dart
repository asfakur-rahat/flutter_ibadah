import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_ibadah/src/core/utils/common_utils.dart';
import 'package:flutter_ibadah/src/domain/entities/salat_time_table_entity.dart';

import '../core/ibadah_strings.dart';
import '../core/ibadah_text_styles.dart';
import '../core/ibadah_theme.dart';

class NextPrayerWidget extends StatefulWidget {
  final SalatTimeTableEntity salatTimes;
  final IbadahTheme ibadahTheme;
  final IbadahTextStyles textStyles;
  final List<IbadahStrings> ibadahStrings;
  final List<String> supportedLocals;
  final String currentLocale;

  final Function(String) getNextPrayerName;

  /// UTC offset of the city these times belong to.
  ///
  /// Only affects how the next prayer's clock time is rendered. The countdown
  /// itself compares absolute instants, so it is already zone-independent.
  final Duration? utcOffset;

  const NextPrayerWidget({
    super.key,
    required this.salatTimes,
    required this.ibadahTheme,
    this.textStyles = const IbadahTextStyles(),
    required this.ibadahStrings,
    required this.supportedLocals,
    required this.currentLocale,
    required this.getNextPrayerName,
    this.utcOffset,
  });

  @override
  State<NextPrayerWidget> createState() => _NextPrayerWidgetState();
}

class _NextPrayerWidgetState extends State<NextPrayerWidget> {
  late Timer _timer;
  String _nextPrayerName = '';
  DateTime? _nextPrayerTime;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateNextPrayer();
    });
  }

  void _updateNextPrayer() {
    final now = DateTime.now();

    final prayerTimes = {
      CommonUtils.getIbadahString(
        supportedLocals: widget.supportedLocals,
        ibadahStrings: widget.ibadahStrings,
        currentLocale: widget.currentLocale,
      ).fajr: widget.salatTimes.fajr,
      if (widget.salatTimes.isFriday)
        CommonUtils.getIbadahString(
          supportedLocals: widget.supportedLocals,
          ibadahStrings: widget.ibadahStrings,
          currentLocale: widget.currentLocale,
        ).jummah: widget.salatTimes.dhuhr,
      if (!widget.salatTimes.isFriday)
        CommonUtils.getIbadahString(
          supportedLocals: widget.supportedLocals,
          ibadahStrings: widget.ibadahStrings,
          currentLocale: widget.currentLocale,
        ).dhuhr: widget.salatTimes.dhuhr,
      CommonUtils.getIbadahString(
        supportedLocals: widget.supportedLocals,
        ibadahStrings: widget.ibadahStrings,
        currentLocale: widget.currentLocale,
      ).asr: widget.salatTimes.asr,
      CommonUtils.getIbadahString(
        supportedLocals: widget.supportedLocals,
        ibadahStrings: widget.ibadahStrings,
        currentLocale: widget.currentLocale,
      ).maghrib: widget.salatTimes.maghrib,
      CommonUtils.getIbadahString(
        supportedLocals: widget.supportedLocals,
        ibadahStrings: widget.ibadahStrings,
        currentLocale: widget.currentLocale,
      ).isha: widget.salatTimes.isha,
    };

    final upcoming = prayerTimes.entries
        .where((entry) => entry.value?.isAfter(now) ?? false)
        .toList()
      ..sort((a, b) => a.value!.compareTo(b.value!));

    if (upcoming.isNotEmpty) {
      setState(() {
        _nextPrayerName = upcoming.first.key;
        _nextPrayerTime = upcoming.first.value;
        widget.getNextPrayerName(upcoming.first.key);
      });
    } else {
      setState(() {
        _nextPrayerName = CommonUtils.getIbadahString(
          supportedLocals: widget.supportedLocals,
          ibadahStrings: widget.ibadahStrings,
          currentLocale: widget.currentLocale,
        ).fajrNextDay;
        _nextPrayerTime = widget.salatTimes.fajr?.add(const Duration(days: 1));
        widget.getNextPrayerName(
          CommonUtils.getIbadahString(
            supportedLocals: widget.supportedLocals,
            ibadahStrings: widget.ibadahStrings,
            currentLocale: widget.currentLocale,
          ).fajrNextDay,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _getNextPrayerName(String name, BuildContext context) {
    return name;
  }

  @override
  Widget build(BuildContext context) {
    return _nextPrayerTime == null
        ? Center(
            // A bare Text, not one in a Row, so a long translation wraps on a
            // narrow screen instead of overflowing.
            child: Text(
              CommonUtils.getIbadahString(
                supportedLocals: widget.supportedLocals,
                ibadahStrings: widget.ibadahStrings,
                currentLocale: widget.currentLocale,
              ).somethingWentWrong,
              textAlign: TextAlign.center,
              style: widget.textStyles.errorMessage,
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // A Wrap, not a Row, so on a narrow screen or at a large text
              // scale the time drops under the name instead of overflowing.
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    '${CommonUtils.getIbadahString(
                      supportedLocals: widget.supportedLocals,
                      ibadahStrings: widget.ibadahStrings,
                      currentLocale: widget.currentLocale,
                    ).upcoming}: ${_getNextPrayerName(_nextPrayerName, context)}',
                    style: CommonUtils.mergeTextStyle(
                      Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      widget.textStyles.nextPrayerName,
                    ),
                  ),
                  Text(
                    '( ${CommonUtils.formatNumber(
                      CommonUtils.formatTimeDefault(
                        _nextPrayerTime,
                        am: CommonUtils.getIbadahString(
                          supportedLocals: widget.supportedLocals,
                          ibadahStrings: widget.ibadahStrings,
                          currentLocale: widget.currentLocale,
                        ).am,
                        pm: CommonUtils.getIbadahString(
                          supportedLocals: widget.supportedLocals,
                          ibadahStrings: widget.ibadahStrings,
                          currentLocale: widget.currentLocale,
                        ).pm,
                        utcOffset: widget.utcOffset,
                      ),
                      locale: widget.currentLocale,
                    )} )',
                    style: CommonUtils.mergeTextStyle(
                      Theme.of(context).textTheme.bodyMedium,
                      widget.textStyles.nextPrayerTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${CommonUtils.getIbadahString(
                  supportedLocals: widget.supportedLocals,
                  ibadahStrings: widget.ibadahStrings,
                  currentLocale: widget.currentLocale,
                ).startIn}: ${CommonUtils.formatNumber(
                  _formatDuration(_nextPrayerTime?.difference(DateTime.now()) ??
                      const Duration(seconds: 0)),
                  locale: widget.currentLocale,
                )}',
                textAlign: TextAlign.center,
                style: CommonUtils.mergeTextStyle(
                  Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: widget.ibadahTheme.currentPrayerColor),
                  widget.textStyles.countdown,
                ),
              ),
            ],
          );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }
}
