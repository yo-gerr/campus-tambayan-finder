import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_copy.dart';
import '../../app/app_layout.dart';
import '../../app/app_theme.dart';
import '../../app/app_widgets.dart';
import 'google_maps_directions.dart';
import 'open_status_badge.dart';
import 'opening_hours.dart';
import 'place.dart';
import 'place_photo.dart';

typedef DirectionsUrlLauncher = Future<bool> Function(Uri url);

Future<void> showPlaceDetails({
  required BuildContext context,
  required Place place,
  required AppCopy copy,
  DirectionsUrlLauncher? launchDirections,
  DateTime? now,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.background,
    builder: (context) => _PlaceDetailSheet(
      place: place,
      copy: copy,
      launchDirections: launchDirections ?? _launchExternalUrl,
      now: now,
    ),
  );
}

class _PlaceDetailSheet extends StatelessWidget {
  const _PlaceDetailSheet({
    required this.place,
    required this.copy,
    required this.launchDirections,
    this.now,
  });

  final Place place;
  final AppCopy copy;
  final DirectionsUrlLauncher launchDirections;
  final DateTime? now;

  // It only decides how tall the photo area is.
  bool get _hasPhotos => place.coverPhoto != null;

  // Study essentials lead. Anything not listed keeps its original order after
  // them.
  static const _activityOrder = [
    'study',
    'eat',
    'relax',
    'social',
    'socialize',
  ];
  static const _amenityOrder = ['wifi', 'outlets', 'aircon'];

  static List<String> _byPriority(Iterable<String> items, List<String> order) {
    int rank(String item) {
      final i = order.indexOf(item);
      return i < 0 ? order.length : i;
    }

    final indexed = items.toList().asMap().entries.toList()
      ..sort((a, b) {
        final byRank = rank(a.value).compareTo(rank(b.value));
        return byRank != 0 ? byRank : a.key.compareTo(b.key);
      });
    return [for (final entry in indexed) entry.value];
  }

  Future<void> _openDirections(BuildContext context) async {
    if (!place.locationVerified) {
      await _showDirectionsUnavailable(
        context,
        copy.get('directions_location_unverified'),
      );
      return;
    }

    final uri = googleMapsDirectionsUri(place);
    if (uri == null) {
      await _showDirectionsUnavailable(
        context,
        copy.get('directions_coordinates_missing'),
      );
      return;
    }

    var launched = false;
    try {
      launched = await launchDirections(uri);
    } on PlatformException {
      launched = false;
    } on MissingPluginException {
      launched = false;
    }
    if (!context.mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(copy.get('directions_could_not_open'))),
      );
    }
  }

  Future<void> _showDirectionsUnavailable(
    BuildContext context,
    String message,
  ) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.route_outlined),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(copy.get('got_it')),
          ),
        ],
      ),
    );
  }

  Future<void> _copyAddress(BuildContext context, String address) async {
    await Clipboard.setData(ClipboardData(text: address));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(copy.get('address_copied'))),
    );
  }

  // Order, top to bottom (the Directions bar stays pinned below the list),
  // following how a student scans a place:
  //   1. Open/Closed status and close button
  //   2. Name, category · area, and when it closes/opens next
  //   3. Photo: the vibe check
  //   4. Stat bar: price, setting and capacity at a glance
  //   5. Good for, then Amenities
  //   6. About — temporarily hidden (house rules such as time limits live here)
  //   7. Details: address, then the expandable hours, in one grouped card
  @override
  Widget build(BuildContext context) {
    final layout = AppLayout.of(context);
    final textTheme = Theme.of(context).textTheme;
    // TODO: restore this local with the About section below.
    // final description = copy.isTagalog
    //     ? place.descriptionTl
    //     : place.descriptionEn;
    final address = place.address;
    final capacity = place.capacityNote?.trim();
    final capacityText = (capacity == null || capacity.isEmpty)
        ? null
        : capacity;
    final openingHours = place.openingHours;
    final clock = now ?? DateTime.now();
    final status = openingHours?.isOpenAt(clock);
    // Next-open/close summary at the top; the Hours row below only discloses
    // the full week.
    final openDetail = openingHours == null
        ? null
        : _statusDetail(
            hours: openingHours,
            status: status,
            now: clock,
            copy: copy,
          );
    final activities = _byPriority(place.activities, _activityOrder);
    final amenities = _byPriority(place.amenities, _amenityOrder);

    final photo = PlacePhotoGallery(
      place: place,
      width: double.infinity,
      // A missing photo should not push the decision facts below the fold.
      height: _hasPhotos ? 210 : 72,
      borderRadius: 22,
      loadingLabel: copy.get('loading_photo'),
      placeholder: PlacePhotoPlaceholder(
        category: place.category,
        label: copy.get('no_photo'),
        iconSize: _hasPhotos ? 40 : 30,
      ),
      photoPosition: copy.photoPosition,
      viewPhotoLabel: copy.get('view_photo'),
      closeLabel: copy.get('close'),
      photoCaption: (photo) => copy.isTagalog
          ? photo.captionTl ?? photo.captionEn
          : photo.captionEn ?? photo.captionTl,
    );

    final stats = [
      _Stat(
        icon: Icons.payments_outlined,
        label: copy.get('price'),
        value: copy.priceRange(place.priceMin, place.priceMax),
      ),
      _Stat(
        icon: place.setting == 'outdoor'
            ? Icons.park_outlined
            : Icons.storefront_outlined,
        label: copy.get('setting'),
        value: copy.get(place.setting),
      ),
      if (capacityText != null)
        _Stat(
          icon: Icons.groups_outlined,
          label: copy.get('capacity_label'),
          value: capacityText,
        ),
    ];

    return SizedBox(
      height: layout.sheetHeight(0.85),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              key: const Key('place-detail-list'),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              children: [
                // 1. Is it open? Always visible, next to the close button.
                const Center(child: SheetHandle()),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            if (status != null)
                              OpenStatusBadge(open: status, copy: copy),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: copy.get('close'),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // 2. What is it called, and where?
                Text(
                  place.name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${copy.category(place.category)} · ${place.area}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedInk,
                  ),
                ),
                if (openDetail != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_outlined,
                        size: 14,
                        color: AppColors.mutedInk,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          openDetail,
                          key: const Key('place-open-detail'),
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),

                // 3. What does it feel like?
                photo,
                const SizedBox(height: 12),

                // 4. Price and setting at a glance.
                _StatBar(stats: stats, stacked: layout.usesLargeText),

                // 5. What the place offers.
                if (activities.isNotEmpty) ...[
                  _SectionTitle(copy.get('good_for'), top: 22),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final activity in activities)
                        _Pill(
                          icon: _activityIcon(activity),
                          label: copy.activity(activity),
                        ),
                    ],
                  ),
                ],
                _SectionTitle(
                  copy.get('amenities'),
                  top: activities.isEmpty ? 22 : 20,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: amenities.isEmpty
                      ? [
                          _Pill(
                            icon: Icons.info_outline,
                            label: copy.get('not_listed'),
                          ),
                        ]
                      : [
                          for (final amenity in amenities)
                            _Pill(
                              icon: _amenityIcon(amenity),
                              label: copy.get(amenity),
                            ),
                        ],
                ),

                // 6. About — temporarily hidden. Restore this block and the
                //    `description` local in build() when the copy is ready.
                // if (description.trim().isNotEmpty) ...[
                //   _SectionTitle(copy.get('about'), top: 20),
                //   Text(description, style: textTheme.bodyMedium),
                // ],

                // 7. Address and hours share one grouped card. The address
                // stays first so expanding the full week below it cannot push
                // it out of view.
                _SectionTitle(copy.get('details'), top: 24),
                _DetailsCard(
                  children: [
                    if (address != null)
                      _InfoRow(
                        key: const Key('place-detail-address'),
                        icon: Icons.location_on_outlined,
                        label: copy.get('address'),
                        value: address,
                        trailing: const Icon(
                          Icons.copy_outlined,
                          size: 18,
                          color: AppColors.mutedInk,
                        ),
                        onTap: () => _copyAddress(context, address),
                      ),
                    if (openingHours != null)
                      _HoursRow(
                        key: const Key('place-detail-hours'),
                        hours: openingHours,
                        copy: copy,
                        now: clock,
                        note: place.hours,
                      )
                    else
                      _InfoRow(
                        key: const Key('place-detail-hours'),
                        icon: Icons.schedule_outlined,
                        label: copy.get('hours'),
                        value: place.hours ?? copy.get('hours_not_listed'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          _DirectionsBar(
            copy: copy,
            verified: place.locationVerified,
            onPressed: () => _openDirections(context),
          ),
        ],
      ),
    );
  }
}

Future<bool> _launchExternalUrl(Uri url) {
  return launchUrl(url, mode: LaunchMode.externalApplication);
}

/// Pinned at the bottom so the main action is always one tap away, however
/// long the details are.
class _DirectionsBar extends StatelessWidget {
  const _DirectionsBar({
    required this.copy,
    required this.verified,
    required this.onPressed,
  });

  final AppCopy copy;
  final bool verified;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.directions_outlined);
    final label = Text(copy.get('directions'));
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: verified
                  ? FilledButton.icon(
                      key: const Key('place-directions'),
                      onPressed: onPressed,
                      icon: icon,
                      label: label,
                    )
                  : FilledButton.tonalIcon(
                      key: const Key('place-directions'),
                      onPressed: onPressed,
                      icon: icon,
                      label: label,
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              verified
                  ? copy.get('opens_google_maps')
                  : copy.get('location_unverified'),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
            ),
          ],
        ),
      ),
    );
  }
}

/// One quick fact: icon, small label, bold value. Labels always precede values
/// so the reading order is the same at every text scale.
class _Stat {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;
}

/// Price, setting and capacity in a single card with thin dividers, instead of
/// separate blocks.
class _StatBar extends StatelessWidget {
  const _StatBar({required this.stats, required this.stacked});

  final List<_Stat> stats;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final divider = Divider(
      height: 1,
      thickness: 1,
      color: AppColors.outline.withAlpha(120),
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) divider,
                  _StatCell(
                    key: ValueKey('place-stat-$i'),
                    stat: stats[i],
                    inline: true,
                  ),
                ],
              ],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < stats.length; i++) ...[
                    if (i > 0)
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: AppColors.outline.withAlpha(120),
                      ),
                    Expanded(
                      child: _StatCell(
                        key: ValueKey('place-stat-$i'),
                        stat: stats[i],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

/// One stat cell. The value leads so it lines up across cells; a wrapping
/// label (such as the two-line "Estimated spend") sits underneath without
/// pushing the value down.
class _StatCell extends StatelessWidget {
  const _StatCell({super.key, required this.stat, this.inline = false});

  final _Stat stat;

  /// Large-text layout: icon and text side by side in a full-width row.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final value = Text(
      stat.value,
      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
    );
    final label = Text(
      stat.label,
      style: textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
    );
    return Semantics(
      container: true,
      label: '${stat.label}: ${stat.value}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: inline
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(stat.icon, size: 20, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [value, const SizedBox(height: 2), label],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(stat.icon, size: 20, color: AppColors.primary),
                  const SizedBox(height: 8),
                  value,
                  const SizedBox(height: 2),
                  label,
                ],
              ),
      ),
    );
  }
}

/// Rows separated by thin dividers inside one card.
class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 48,
                color: AppColors.outline.withAlpha(120),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Label and value row, optionally tappable. Lives inside [_DetailsCard].
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(value, style: textTheme.bodyMedium),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}

/// "Closes 8:00 PM" while open, "Opens 8:00 AM" / "Opens Monday 8:00 AM"
/// while closed. Null when the schedule cannot answer. Shared by the header
/// summary and the hours row so both always say the same thing.
String? _statusDetail({
  required OpeningHours hours,
  required bool? status,
  required DateTime now,
  required AppCopy copy,
}) {
  if (status == null) return null;
  final manila = manilaTimeOf(now);
  final minute = manila.hour * 60 + manila.minute;
  final weekday = manila.weekday;

  if (status) {
    final today = hours.hoursFor(weekday);
    final DayHours? running =
        (today != null &&
            today.containsMinute(minute) &&
            minute >= today.openMinutes)
        ? today
        : hours.hoursFor(_previousWeekday(weekday));
    if (running == null) return null;
    return '${copy.get('closes')} ${copy.timeOfDay(running.closeMinutes)}';
  }

  for (var offset = 0; offset <= 7; offset++) {
    final day = (weekday - 1 + offset) % 7 + 1;
    final window = hours.hoursFor(day);
    if (window == null) continue;
    if (offset == 0 && window.openMinutes <= minute) continue;
    final time = copy.timeOfDay(window.openMinutes);
    final label = offset == 0 ? time : '${copy.weekday(day)} $time';
    return '${copy.get('opens')} $label';
  }
  return null;
}

int _previousWeekday(int weekday) =>
    weekday == DateTime.monday ? DateTime.sunday : weekday - 1;

/// Collapsed: a "See full week" disclosure only — the current status and
/// next-open time already appear once at the top of the sheet. Expanded: the
/// full week with today highlighted.
///
/// Only days with data are listed: an unknown day is omitted rather than shown
/// as "Closed", so a half-filled schedule never reads as a closed shop.
class _HoursRow extends StatefulWidget {
  const _HoursRow({
    super.key,
    required this.hours,
    required this.copy,
    required this.now,
    this.note,
  });

  final OpeningHours hours;
  final AppCopy copy;
  final DateTime now;

  /// Free-text summary or exception note kept from the original field.
  final String? note;

  @override
  State<_HoursRow> createState() => _HoursRowState();
}

class _HoursRowState extends State<_HoursRow> {
  bool _expanded = false;

  int get _today => manilaTimeOf(widget.now).weekday;

  String _dayLabel(int weekday) {
    final day = widget.hours.hoursFor(weekday);
    if (day == null) return widget.copy.get('closed');
    return '${widget.copy.timeOfDay(day.openMinutes)}–'
        '${widget.copy.timeOfDay(day.closeMinutes)}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final copy = widget.copy;
    final days = [
      for (final weekday in OpeningHours.weekdayKeys.values)
        if (widget.hours.isKnownOn(weekday)) weekday,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          hint: copy.get(_expanded ? 'hide_full_week' : 'see_full_week'),
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          copy.get('hours'),
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedInk,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          copy.get(
                            _expanded ? 'hide_full_week' : 'see_full_week',
                          ),
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.mutedInk,
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: _expanded
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final weekday in days)
                        _DayRow(
                          day: copy.weekday(weekday),
                          value: _dayLabel(weekday),
                          highlighted: weekday == _today,
                        ),
                      if (widget.note != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            widget.note!,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedInk,
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.value,
    required this.highlighted,
  });

  final String day;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary.withAlpha(24) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              day,
              style: style?.copyWith(
                color: highlighted ? null : AppColors.mutedInk,
                fontWeight: highlighted ? FontWeight.w800 : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.end,
            style: style?.copyWith(
              fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.top = 20});

  final String text;

  /// Space above the title. Smaller for the first section under the header.
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 10),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _amenityIcon(String amenity) => switch (amenity) {
  'wifi' => Icons.wifi,
  'aircon' => Icons.ac_unit,
  'outlets' => Icons.power,
  _ => Icons.check_circle_outline,
};

IconData _activityIcon(String activity) => switch (activity) {
  'study' => Icons.menu_book_outlined,
  'eat' => Icons.restaurant_outlined,
  'relax' => Icons.self_improvement_outlined,
  'social' || 'socialize' => Icons.groups_outlined,
  _ => Icons.check_circle_outline,
};