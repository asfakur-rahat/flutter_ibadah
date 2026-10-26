import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_ibadah/src/core/local/hive_service.dart';
import 'package:flutter_ibadah/src/core/utils/common_utils.dart';
import 'package:flutter_ibadah/src/core/utils/svg_color_mapper.dart';
import 'package:flutter_ibadah/src/domain/entities/salat_time_table_entity.dart';
import 'package:flutter_ibadah/src/presentation/bloc/ibadah_bloc.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_controller.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_strings.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_text_styles.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_theme.dart';
import 'package:flutter_ibadah/src/presentation/core/bangladesh_districts.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_calculation.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_location.dart';
import 'package:flutter_ibadah/src/presentation/core/ibadah_layout.dart';
import 'package:flutter_ibadah/src/presentation/widgets/location_selection_bottom_sheet.dart';
import 'package:flutter_ibadah/src/presentation/widgets/salah_time_widget.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hive_flutter/adapters.dart';

import 'next_prayer_widget.dart';

export 'package:flutter_ibadah/src/presentation/core/ibadah_strings.dart';
export 'package:flutter_ibadah/src/presentation/core/ibadah_text_styles.dart';
export 'package:flutter_ibadah/src/presentation/core/ibadah_theme.dart';
export 'package:flutter_ibadah/src/presentation/core/ibadah_controller.dart';
export 'package:flutter_ibadah/src/presentation/core/ibadah_location.dart';
export 'package:flutter_ibadah/src/presentation/core/ibadah_calculation.dart';
export 'package:flutter_ibadah/src/presentation/core/bangladesh_districts.dart';

class IbadahWidget extends StatefulWidget {
  IbadahWidget({
    super.key,
    required this.ibadahTheme,
    required this.currentLocale,
    this.supportedLocals = const ['en'],
    this.ibadahStrings = const [IbadahStrings()],
    this.useGradient = false,
    this.controller,
    this.locations = bangladeshDistricts,
    this.initialLocation,
    this.calculationMethod = IbadahCalculationMethod.karachi,
    this.school = IbadahSchool.hanafi,
    this.textStyles = const IbadahTextStyles(),
  })  : assert(
          supportedLocals.length == ibadahStrings.length,
          'supportedLocals and ibadahStrings must have the same length',
        ),
        assert(
          supportedLocals.contains(currentLocale),
          'currentLocale must be present in supportedLocals',
        ),
        assert(
          locations.isNotEmpty,
          'locations must not be empty',
        ),
        assert(
          initialLocation == null || locations.contains(initialLocation),
          'initialLocation must be present in locations',
        );

  final IbadahTheme ibadahTheme;
  final List<IbadahStrings> ibadahStrings;
  final List<String> supportedLocals;
  final String currentLocale;
  final bool useGradient;

  /// The places the user can choose between.
  ///
  /// Defaults to [bangladeshDistricts], the 64 districts of Bangladesh, so a
  /// widget that does not pass this behaves exactly as it did before the
  /// package supported other countries. Pass any list of cities, in any
  /// countries, to show somewhere else:
  ///
  /// ```dart
  /// locations: const [
  ///   IbadahLocation(city: 'Mecca', country: 'Saudi Arabia'),
  ///   IbadahLocation(city: 'Istanbul', country: 'Turkey'),
  /// ],
  /// ```
  final List<IbadahLocation> locations;

  /// The location to show on first run, when nothing is cached yet.
  ///
  /// Must be one of [locations], matched by city and country (the label may
  /// differ). When omitted, Dhaka is used if it is in [locations], otherwise
  /// the first entry.
  final IbadahLocation? initialLocation;

  /// Whose convention to follow when computing the prayer times.
  ///
  /// Defaults to [IbadahCalculationMethod.karachi], which is what Bangladesh
  /// and the rest of South Asia follow. Set this to match the convention your
  /// users' local mosques use — see [IbadahCalculationMethod].
  final IbadahCalculationMethod calculationMethod;

  /// The juristic school used for the Asr calculation.
  ///
  /// Defaults to [IbadahSchool.hanafi], the prevailing school in Bangladesh.
  final IbadahSchool school;

  /// Per-element text style overrides.
  ///
  /// Each style is merged onto the package default for that element, so
  /// anything left unset keeps its current look. Defaults to no overrides —
  /// see [IbadahTextStyles].
  final IbadahTextStyles textStyles;

  /// An optional handle that lets the host application trigger a prayer-time
  /// refresh on demand and observe the fetch state.
  ///
  /// See [IbadahController]. The widget attaches to the controller while it
  /// is mounted and detaches on dispose; disposing the controller itself is
  /// the caller's responsibility.
  final IbadahController? controller;

  @override
  State<IbadahWidget> createState() => _IbadahWidgetState();
}

class _IbadahWidgetState extends State<IbadahWidget>
    with TickerProviderStateMixin
    implements IbadahRefreshHandle {
  //late Alerts _alerts;
  late Timer _timer;
  final IbadahBloc _ibadahBloc = IbadahBloc();
  late final ValueNotifier<IbadahLocation> selectedLocation =
      ValueNotifier(_defaultLocation);
  final ValueNotifier<SalatTimeTableEntity> salatTimeEntity = ValueNotifier(
    const SalatTimeTableEntity(),
  );
  final ValueNotifier<bool> periodicRefresh = ValueNotifier(true);
  final ValueNotifier<String> currentPrayer = ValueNotifier("Fajr");
  final ValueNotifier<IbadahFetchStatus> fetchStatus = ValueNotifier(
    IbadahFetchStatus.initial,
  );

  /// Backoff retry after a failed fetch, so the widget recovers on its own
  /// once connectivity returns instead of staying empty until restart.
  Timer? _retryTimer;
  int _retryAttempt = 0;

  /// One-shot timer that refetches just after midnight, so the timetable
  /// does not stay on yesterday's date.
  Timer? _midnightTimer;
  DateTime? _lastFetchedDay;

  /// Completed by the bloc listener once the in-flight fetch settles, so
  /// `IbadahController.refresh()` can be awaited.
  Completer<void>? _pendingFetch;

  String? _errorMessage;
  DateTime? _lastUpdated;

  /// Whether the last failure was the API rejecting the address itself.
  bool _lastFailureWasLocation = false;

  /// Keeps the countdown's state — and its once-a-second timer — when a fold,
  /// unfold or rotation moves it between the stacked and two-pane layouts.
  final GlobalKey _nextPrayerKey = GlobalKey();

  /// A vertical hinge or half-open fold running through this widget, in its
  /// own coordinates. Always null on devices without display features.
  final ValueNotifier<Rect?> _hinge = ValueNotifier(null);
  List<DisplayFeature> _displayFeatures = const [];
  ScrollPosition? _scrollPosition;
  bool _hingeCheckScheduled = false;

  /// The initial location, resolved from [IbadahWidget.initialLocation] with a
  /// Dhaka-preferring fallback so existing widgets open on the city they
  /// always have.
  IbadahLocation get _defaultLocation {
    final initial = widget.initialLocation;
    if (initial != null) return _findPlace(initial) ?? initial;
    return _findPlace(kDefaultIbadahLocation) ?? widget.locations.first;
  }

  /// The entry of [IbadahWidget.locations] for the same place as [location],
  /// whatever its label, or null when the list does not offer that place.
  ///
  /// Returning the list's own entry is what picks up a relabelled list: after
  /// a locale switch the header shows `'সিলেট'` rather than keeping `'Sylhet'`.
  IbadahLocation? _findPlace(IbadahLocation location) {
    for (final candidate in widget.locations) {
      if (candidate.isSamePlace(location)) return candidate;
    }
    return null;
  }

  /// The UTC offset of the city currently on screen, once known.
  Duration? get _utcOffset => salatTimeEntity.value.utcOffset == Duration.zero
      ? null
      : salatTimeEntity.value.utcOffset;

  /// Wall-clock "now" in the selected city, falling back to the device clock
  /// until the first response tells us the city's offset.
  DateTime _cityNow() {
    final offset = _utcOffset;
    return offset == null
        ? DateTime.now()
        : CommonUtils.inZone(DateTime.now(), offset);
  }

  @override
  void initState() {
    super.initState();
    CommonUtils.debugLog('Inside ibadah screen initstate');
    widget.controller?.attach(this);
    _initHive();
    _timer = Timer.periodic(const Duration(minutes: 30), (_) {
      periodicRefresh.value = !periodicRefresh.value;
      // Safety net for the midnight timer: if the day rolled over without a
      // refetch (timer drift, clock or timezone change), fetch now.
      if (_lastFetchedDay != null && !_isToday(_lastFetchedDay!)) {
        _fetchSalatTime(selectedLocation.value);
      }
    });
    _scheduleMidnightRefresh();
  }

  @override
  void didUpdateWidget(covariant IbadahWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, widget.controller)) {
      oldWidget.controller?.detach(this);
      widget.controller?.attach(this);
      _syncController();
    }
    // Method and school change the timetable itself, so a new one is needed.
    if (oldWidget.calculationMethod != widget.calculationMethod ||
        oldWidget.school != widget.school) {
      _fetchSalatTime(selectedLocation.value);
    }
    // The host may swap the list on a locale change (same cities, new
    // labels): keep the selected place and take on its new label. Only a
    // place the new list no longer offers falls back to the default.
    final current = selectedLocation.value;
    final kept = _findPlace(current);
    if (kept == null) {
      final fallback = _defaultLocation;
      selectedLocation.value = fallback;
      _fetchSalatTime(fallback);
    } else if (kept != current) {
      // A relabel is not a new place, so no refetch — but the bloc must know
      // the new value, or the picker would refetch the same city on reselect.
      selectedLocation.value = kept;
      if (_ibadahBloc.selectedLocation?.isSamePlace(kept) ?? false) {
        _ibadahBloc.selectedLocation = kept;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Scrolling moves the widget without rebuilding it, so it can slide on
    // or off a hinge; re-check whenever the enclosing scrollable moves.
    final position = Scrollable.maybeOf(context)?.position;
    if (!identical(position, _scrollPosition)) {
      _scrollPosition?.removeListener(_scheduleHingeCheck);
      _scrollPosition = position;
      _scrollPosition?.addListener(_scheduleHingeCheck);
    }
  }

  /// Re-measures [_hinge] once the current frame is laid out.
  void _scheduleHingeCheck() {
    // Nothing to measure against, and nothing stale to clear.
    if (_displayFeatures.isEmpty && _hinge.value == null) return;
    if (_hingeCheckScheduled) return;
    _hingeCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hingeCheckScheduled = false;
      if (!mounted) return;
      Rect? hinge;
      final box = context.findRenderObject();
      if (_displayFeatures.isNotEmpty && box is RenderBox && box.hasSize) {
        hinge = separatingVerticalFeature(
          box.localToGlobal(Offset.zero) & box.size,
          _displayFeatures,
        );
      }
      // Only the horizontal span drives the layout. Comparing the height too
      // would re-trigger once the split changes the widget's own height.
      final current = _hinge.value;
      if (hinge?.left != current?.left || hinge?.right != current?.right) {
        _hinge.value = hinge;
      }
    });
  }

  void _initHive() async {
    // A cache failure must not stop the fetch — prayer times still work
    // without a remembered location.
    try {
      await Hive.initFlutter();
      await HiveService.instance.init();
    } catch (e) {
      CommonUtils.debugLog('Ibadah cache unavailable: $e');
    }
    if (!mounted) return;
    _initSalatTime();
  }

  void _initSalatTime() {
    final restored = _restoreCachedLocation();
    selectedLocation.value = restored;
    _fetchSalatTime(restored);
  }

  /// Reads the last selected location out of the cache.
  ///
  /// Falls back to [_defaultLocation] when nothing is cached, when the cached
  /// value is unreadable, or when it is not in the host's [IbadahWidget.locations]
  /// (the host may have changed the list between runs).
  ///
  /// Also migrates the pre-multi-country `"district"` key, which held a bare
  /// Bangladeshi city name, then deletes it.
  IbadahLocation _restoreCachedLocation() {
    var raw = HiveService.instance.retrieveData(kIbadahLocationKey) as String?;
    if (raw == null) {
      final legacy =
          HiveService.instance.retrieveData(kLegacyDistrictKey) as String?;
      if (legacy != null) {
        raw = legacy;
        HiveService.instance.deleteCacheByKey(kLegacyDistrictKey);
      }
    }
    final cached = IbadahLocation.decode(raw);
    if (cached == null) return _defaultLocation;
    // Match by place: the cached label is from whatever locale was active
    // when it was saved, which need not be today's.
    return _findPlace(cached) ?? _defaultLocation;
  }

  /// The single dispatch point for [FetchSalatTime].
  ///
  /// Returns a future that completes once the fetch settles, whether it
  /// succeeded or failed.
  Future<void> _fetchSalatTime(IbadahLocation location,
      {bool isRetry = false}) {
    _retryTimer?.cancel();
    _retryTimer = null;
    if (!isRetry) _retryAttempt = 0;

    final pending = _pendingFetch;
    if (pending != null && !pending.isCompleted) {
      if (location == _ibadahBloc.selectedLocation) {
        // Same location already in flight; ride along rather than dispatching
        // a duplicate the bloc would drop anyway.
        return pending.future;
      }
      // Switching location mid-fetch: release the old waiter, the new fetch
      // supersedes it.
      _completePendingFetch();
    }

    final completer = Completer<void>();
    _pendingFetch = completer;
    _ibadahBloc.selectedLocation = location;
    _ibadahBloc.add(
      FetchSalatTime(
        location: location,
        method: widget.calculationMethod,
        school: widget.school,
      ),
    );
    return completer.future;
  }

  @override
  Future<void> refreshSalatTime() => _fetchSalatTime(selectedLocation.value);

  void _completePendingFetch() {
    final pending = _pendingFetch;
    _pendingFetch = null;
    if (pending != null && !pending.isCompleted) pending.complete();
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    final delay = ibadahRetryDelay(_retryAttempt);
    _retryAttempt++;
    _retryTimer = Timer(delay, () {
      if (!mounted) return;
      _fetchSalatTime(selectedLocation.value, isRetry: true);
    });
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    // Midnight *in the selected city*, not on the device — the two differ as
    // soon as the user picks a city in another zone.
    final cityNow = _cityNow();
    final nextCityMidnight = DateTime(
      cityNow.year,
      cityNow.month,
      cityNow.day + 1,
      0,
      1, // a minute past, so the API is asked for the new date
    );
    _midnightTimer = Timer(nextCityMidnight.difference(cityNow), () {
      if (!mounted) return;
      _fetchSalatTime(selectedLocation.value);
      _scheduleMidnightRefresh();
    });
  }

  /// Whether [day] falls on the current calendar day in the selected city.
  bool _isToday(DateTime day) {
    final offset = _utcOffset;
    final there = offset == null ? day : CommonUtils.inZone(day, offset);
    final now = _cityNow();
    return there.year == now.year &&
        there.month == now.month &&
        there.day == now.day;
  }

  void _syncController() {
    widget.controller?.sync(
      status: fetchStatus.value,
      location: selectedLocation.value,
      lastUpdated: _lastUpdated,
      errorMessage: _errorMessage,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _retryTimer?.cancel();
    _midnightTimer?.cancel();
    _completePendingFetch();
    widget.controller?.detach(this);
    _scrollPosition?.removeListener(_scheduleHingeCheck);
    _hinge.dispose();
    periodicRefresh.dispose();
    selectedLocation.dispose();
    salatTimeEntity.dispose();
    currentPrayer.dispose();
    fetchStatus.dispose();
    super.dispose();
  }

  IbadahStrings get _strings => CommonUtils.getIbadahString(
        supportedLocals: widget.supportedLocals,
        ibadahStrings: widget.ibadahStrings,
        currentLocale: widget.currentLocale,
      );

  /// A spinner while a fetch is in flight and a retry button when the last
  /// one failed. Renders nothing otherwise, so the happy path is unchanged.
  Widget _buildRefreshIndicator() {
    return ValueListenableBuilder(
      valueListenable: fetchStatus,
      builder: (_, status, __) {
        if (status == IbadahFetchStatus.loading) {
          return Padding(
            padding: const EdgeInsets.only(top: 8, right: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: widget.ibadahTheme.primaryColor,
                ),
              ),
            ),
          );
        }
        if (status != IbadahFetchStatus.failure) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 4, right: 8),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _fetchSalatTime(selectedLocation.value),
              style: TextButton.styleFrom(
                foregroundColor: widget.ibadahTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(
                _strings.retry,
                style: widget.textStyles.retryButton,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Shown in place of the countdown when a fetch failed and there are no
  /// prayer times to fall back on.
  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Center(
        child: Text(
          _lastFailureWasLocation
              ? _strings.locationNotFound
              : _errorMessage ?? _strings.somethingWentWrong,
          textAlign: TextAlign.center,
          style: CommonUtils.mergeTextStyle(
            Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: widget.ibadahTheme.foregroundOnBackground,
                ),
            widget.textStyles.errorMessage,
          ),
        ),
      ),
    );
  }

  /// The widget's own centre on screen, so the location sheet opens on the
  /// same half of a foldable as the widget rather than defaulting to the left.
  Offset? _anchorPoint() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _openLocationPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.ibadahTheme.foregroundOnPrimary,
      barrierColor: const Color(0x1A1925A6),
      enableDrag: true,
      isDismissible: true,
      isScrollControlled: true,
      anchorPoint: _anchorPoint(),
      // Material 3 already caps sheets at 640; Material 2 hosts would
      // otherwise get one stretched across a whole tablet.
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        child: PopScope(
          canPop: true,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 14,
              sigmaY: 14,
            ),
            child: SafeArea(
              child: Padding(
                padding: MediaQuery.of(context).viewInsets,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 36,
                      // Not the screen width: on a foldable the sheet is
                      // confined to one side of the hinge.
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.ibadahTheme.foregroundOnPrimary,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                        child: Center(
                          child: SizedBox(
                            height: 6,
                            width: 36,
                            child: Container(
                              decoration: BoxDecoration(
                                color: widget.ibadahTheme.border,
                                borderRadius: BorderRadius.circular(
                                  20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      // Material, not ColoredBox: the sheet's
                      // ListTiles paint their ink splashes on
                      // the nearest Material ancestor, and an
                      // opaque box in between hides them.
                      child: Material(
                        color: widget.ibadahTheme.foregroundOnPrimary,
                        child: LocationSelectionBottomSheet(
                          ibadahTheme: widget.ibadahTheme,
                          locations: widget.locations,
                          textStyles: widget.textStyles,
                          searchHintText: _strings.searchHintText,
                          onSelect: (location) {
                            selectedLocation.value = location;
                            if (location != _ibadahBloc.selectedLocation) {
                              _fetchSalatTime(location);
                            }
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 24,
                      width: double.infinity,
                      child: Container(
                        color: widget.ibadahTheme.foregroundOnPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Title and location chip. [width] is the pane the header sits in.
  Widget _buildHeader(double width) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // The title is capped rather than Flexible so the chip, which is
          // Flexible, gets all the space the title does not use — two
          // Flexibles would each be held to half even if the other were short.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * .55),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  "assets/icons/ic_mosque.svg",
                  height: 24,
                  package: 'flutter_ibadah',
                  colorMapper: SvgColorMapper(
                    toColor: widget.ibadahTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _strings.ibadah,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CommonUtils.mergeTextStyle(
                      Theme.of(context).textTheme.titleLarge,
                      widget.textStyles.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: GestureDetector(
              onTap: _openLocationPicker,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.ibadahTheme.border,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 4,
                    bottom: 4,
                    right: 16,
                    left: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Icon(
                        Icons.location_pin,
                        color: widget.ibadahTheme.foregroundOnBackground,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: ValueListenableBuilder(
                          valueListenable: selectedLocation,
                          builder: (_, location, __) {
                            return Text(
                              location.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CommonUtils.mergeTextStyle(
                                Theme.of(context).textTheme.bodyLarge,
                                widget.textStyles.location,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The next prayer and its countdown, or the error state.
  Widget _buildCountdown() {
    return ValueListenableBuilder(
      valueListenable: fetchStatus,
      builder: (_, status, __) {
        return ValueListenableBuilder(
          valueListenable: salatTimeEntity,
          builder: (_, timeTable, __) {
            // Only replace the countdown when the fetch failed and
            // there is nothing to show; stale times stay visible and
            // the header button offers the retry instead.
            if (status == IbadahFetchStatus.failure && timeTable.fajr == null) {
              return _buildErrorState();
            }
            return Center(
              child: NextPrayerWidget(
                key: _nextPrayerKey,
                salatTimes: timeTable,
                utcOffset: timeTable.utcOffset,
                ibadahTheme: widget.ibadahTheme,
                textStyles: widget.textStyles,
                ibadahStrings: widget.ibadahStrings,
                supportedLocals: widget.supportedLocals,
                currentLocale: widget.currentLocale,
                getNextPrayerName: (prayerName) {
                  currentPrayer.value = prayerName;
                },
              ),
            );
          },
        );
      },
    );
  }

  /// The five prayer columns, sized for a row [width] wide.
  Widget _buildPrayerRow(double width) {
    return ValueListenableBuilder(
      valueListenable: currentPrayer,
      builder: (_, currentPrayer, __) {
        return ValueListenableBuilder(
          valueListenable: salatTimeEntity,
          builder: (_, timeTable, __) {
            return ValueListenableBuilder(
              valueListenable: periodicRefresh,
              builder: (_, __, ___) {
                return PrayerTimesRow(
                  timeTable: timeTable,
                  currentPrayer: currentPrayer,
                  ibadahTheme: widget.ibadahTheme,
                  textStyles: widget.textStyles,
                  supportedLocals: widget.supportedLocals,
                  ibadahStrings: widget.ibadahStrings,
                  currentLocale: widget.currentLocale,
                  dimensions: IbadahDimensions.forWidth(width),
                );
              },
            );
          },
        );
      },
    );
  }

  /// The phone layout: header, countdown and prayers stacked.
  Widget _buildStacked(double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(width),
        _buildRefreshIndicator(),
        const Divider(height: 20),
        _buildCountdown(),
        const Divider(height: 20),
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
          child: _buildPrayerRow(width - 16),
        ),
      ],
    );
  }

  /// Header and countdown in a [leftWidth] pane, prayers in a [rightWidth]
  /// one, with [separator] between them — a divider, or the hinge's gap.
  Widget _buildTwoPane({
    required double leftWidth,
    required double rightWidth,
    required Widget separator,
  }) {
    // IntrinsicHeight lets the divider span the taller pane. Nothing below it
    // may be a LayoutBuilder, which cannot report intrinsic sizes.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: leftWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(leftWidth),
                _buildRefreshIndicator(),
                const SizedBox(height: 12),
                _buildCountdown(),
                const SizedBox(height: 16),
              ],
            ),
          ),
          separator,
          SizedBox(
            width: rightWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              child: Center(child: _buildPrayerRow(rightWidth - 16)),
            ),
          ),
        ],
      ),
    );
  }

  /// Picks a layout for [width]: split at a hinge running through the
  /// widget, else two panes from [kIbadahTwoPaneBreakpoint], else stacked.
  Widget _buildLayout(double width, Rect? hinge) {
    if (hinge != null) {
      // The hinge is measured from the widget's outer edge, the panes from
      // inside its border.
      final leftWidth = hinge.left - _kBorderWidth;
      final rightWidth = width - leftWidth - hinge.width;
      if (leftWidth >= kIbadahMinPaneWidth &&
          rightWidth >= kIbadahMinPaneWidth) {
        return _buildTwoPane(
          leftWidth: leftWidth,
          rightWidth: rightWidth,
          separator: SizedBox(width: hinge.width),
        );
      }
    }
    if (width >= kIbadahTwoPaneBreakpoint) {
      const dividerWidth = 1.0;
      final leftWidth = (width - dividerWidth) * 4 / 9;
      return _buildTwoPane(
        leftWidth: leftWidth,
        rightWidth: width - dividerWidth - leftWidth,
        separator: const VerticalDivider(width: dividerWidth),
      );
    }
    return _buildStacked(width);
  }

  @override
  Widget build(BuildContext context) {
    _displayFeatures = MediaQuery.displayFeaturesOf(context);
    _scheduleHingeCheck();
    return BlocProvider<IbadahBloc>(
      create: (_) => _ibadahBloc,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient:
              widget.useGradient ? widget.ibadahTheme.backgroundGradient : null,
          color: widget.useGradient ? null : widget.ibadahTheme.backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.ibadahTheme.border,
            width: _kBorderWidth,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder(
              valueListenable: _hinge,
              builder: (_, hinge, __) => LayoutBuilder(
                builder: (_, constraints) {
                  // A resize can move the widget across a hinge too.
                  _scheduleHingeCheck();
                  return _buildLayout(constraints.maxWidth, hinge);
                },
              ),
            ),
            // Outside the layout switch, so a fold or rotation never drops
            // a state the bloc has already emitted.
            BlocListener<IbadahBloc, IbadahState>(
              bloc: _ibadahBloc,
              listener: (_, state) {
                switch (state) {
                  case SalatTimeFetching():
                    fetchStatus.value = IbadahFetchStatus.loading;
                  case SalatTimeFetchSuccess():
                    salatTimeEntity.value = state.salatTime;
                    _lastFailureWasLocation = false;
                    _lastFetchedDay = DateTime.now();
                    _lastUpdated = _lastFetchedDay;
                    _errorMessage = null;
                    _retryAttempt = 0;
                    _retryTimer?.cancel();
                    _retryTimer = null;
                    fetchStatus.value = IbadahFetchStatus.success;
                    _completePendingFetch();
                    // The city's UTC offset is only known once a response
                    // lands, and it changes when the user switches city — so
                    // the rollover timer has to be re-aimed at *that* city's
                    // midnight rather than the device's.
                    _scheduleMidnightRefresh();
                  case SalatTimeFetchFailed():
                    // Keep any previously fetched times on screen.
                    _errorMessage = state.message;
                    _lastFailureWasLocation = state.isLocationError;
                    fetchStatus.value = IbadahFetchStatus.failure;
                    _completePendingFetch();
                    _scheduleRetry();
                  case IbadahInitial():
                    break;
                }
                _syncController();
              },
              child: const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card's outline. Hinge positions are measured from outside it.
const double _kBorderWidth = 1;
