import '../../holidays/domain/text_fold.dart';
import '../../schedule/domain/schedule_domain.dart';
import 'import_models.dart';

final RegExp _spaces = RegExp(r'[\s ]+');
final RegExp _edgePunctuation = RegExp(
  r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$',
  unicode: true,
);

/// The key two titles share when they only differ in case, accents,
/// surrounding blanks or decoration: «Mañana», « MAÑANA », «mañana ☀» all give
/// `manana`. Titles made only of symbols keep them («+», «-»).
String normalizeTitle(String title) {
  final folded = foldSpanish(title).replaceAll(_spaces, ' ').trim();
  final stripped = folded.replaceAll(_edgePunctuation, '').trim();
  return stripped.isEmpty ? folded : stripped;
}

/// The start and end (minutes) of one stretch of a day; `null` end when the
/// events have none.
typedef _Hours = (int, int?);

/// Which group each occurrence of an import belongs to. Turnly keeps no hours
/// per day (a day points to shift types), so what is compared is the hours of
/// the whole DAY of a title: one pair for a normal shift, two for a split one
/// (two events, or one with a second segment). The days with the most common
/// hours of their title stay under [normalizeTitle]; each other set of hours
/// is a group of its own, to be mapped to its own shift type. All-day events
/// stay under [normalizeTitle] too.
///
/// Built from ALL the occurrences of the import: [groupEvents] and the import
/// plan share it, so both agree on the keys.
class GroupKeys {
  GroupKeys(Iterable<EventOccurrence> occurrences) {
    final days = <(String, CivilDate), List<EventOccurrence>>{};
    final balance = <String, int>{};
    for (final o in occurrences) {
      final titleKey = titleKeyOf(o);
      balance[titleKey] = (balance[titleKey] ?? 0) + (o.hasTimes ? 1 : -1);
      if (o.hasTimes) days.putIfAbsent((titleKey, o.date), () => []).add(o);
    }
    final hoursByText = <String, List<_Hours>>{};
    final textByDay = <(String, CivilDate), String>{};
    final counts = <String, Map<String, int>>{};
    for (final MapEntry(:key, :value) in days.entries) {
      final hours = _dayHours(value);
      final text = [for (final h in hours) '${h.$1}-${h.$2 ?? ''}'].join(',');
      hoursByText[text] = hours;
      textByDay[key] = text;
      final of = counts.putIfAbsent(key.$1, () => {});
      of[text] = (of[text] ?? 0) + 1;
    }
    final usual = <String, String>{};
    for (final MapEntry(key: titleKey, :value) in counts.entries) {
      // The most common one; the earliest among ties.
      usual[titleKey] = value.keys.reduce((a, b) {
        final byCount = value[a]!.compareTo(value[b]!);
        if (byCount != 0) return byCount > 0 ? a : b;
        return _compareDays(hoursByText[a]!, hoursByText[b]!) <= 0 ? a : b;
      });
      if (balance[titleKey]! >= 0) _mostlyTimed.add(titleKey);
    }
    for (final MapEntry(:key, value: text) in textByDay.entries) {
      final titleKey = key.$1;
      // A line break is something no normalized title has.
      final group = text == usual[titleKey] ? titleKey : '$titleKey\n$text';
      _keyByDay[key] = group;
      _hoursByKey[group] = hoursByText[text]!;
    }
  }

  final _titleKeys = <String, String>{};
  final _keyByDay = <(String, CivilDate), String>{};
  final _hoursByKey = <String, List<_Hours>>{};
  final _mostlyTimed = <String>{};

  /// [normalizeTitle] of the title of [o].
  String titleKeyOf(EventOccurrence o) =>
      _titleKeys[o.title] ??= normalizeTitle(o.title);

  /// The key of the group of [o].
  String keyOf(EventOccurrence o) {
    final titleKey = titleKeyOf(o);
    return o.hasTimes ? _keyByDay[(titleKey, o.date)] ?? titleKey : titleKey;
  }

  /// The hours of a day of the group [key], in the order of the day; empty for
  /// a group with no timed event.
  List<(int, int?)> hoursOf(String key) => _hoursByKey[key] ?? const [];

  /// Whether at least half of the occurrences of [titleKey] have hours.
  bool mostlyTimed(String titleKey) => _mostlyTimed.contains(titleKey);

  /// The hours of one day: its events by start, each with its second segment
  /// right after it, without repeats.
  static List<_Hours> _dayHours(List<EventOccurrence> events) {
    final sorted = [...events]
      ..sort((a, b) {
        final byHours = _compareHours(
          (a.startMinute!, a.endMinute),
          (b.startMinute!, b.endMinute),
        );
        if (byHours != 0) return byHours;
        return _compareHours(
          (a.segment2StartMinute ?? -1, a.segment2EndMinute),
          (b.segment2StartMinute ?? -1, b.segment2EndMinute),
        );
      });
    final hours = <_Hours>{};
    for (final o in sorted) {
      hours.add((o.startMinute!, o.endMinute));
      final start = o.segment2StartMinute;
      final end = o.segment2EndMinute;
      if (start != null && end != null) hours.add((start, end));
    }
    return hours.toList();
  }

  static int _compareHours(_Hours a, _Hours b) {
    final byStart = a.$1.compareTo(b.$1);
    return byStart != 0 ? byStart : (a.$2 ?? -1).compareTo(b.$2 ?? -1);
  }

  static int _compareDays(List<_Hours> a, List<_Hours> b) {
    for (var i = 0; i < a.length && i < b.length; i++) {
      final by = _compareHours(a[i], b[i]);
      if (by != 0) return by;
    }
    return a.length.compareTo(b.length);
  }
}

/// The events of an import that share one normalized title (and, when that
/// title comes with several hours, the same ones: see [GroupKeys]).
class EventGroup {
  const EventGroup({
    required this.key,
    required this.title,
    required this.count,
    required this.timedCount,
    required this.allDayCount,
    required this.sampleDates,
    this.startMinute,
    this.endMinute,
    this.colorValue,
    this.segment2StartMinute,
    this.segment2EndMinute,
    this.hours = const [],
    this.timedDates = const [],
    this.mostlyAllDay = false,
    this.codeHint,
    String? titleKey,
  }) : titleKey = titleKey ?? key;

  /// Unique among the groups of an import ([GroupKeys.keyOf]).
  final String key;

  /// [normalizeTitle] of the titles; shared by the groups of one title.
  final String titleKey;

  /// Whether these events have other hours than the rest of their title.
  bool get isVariant => key != titleKey;

  /// The spelling to show (the most common one; may be empty).
  final String title;

  /// Days the group covers: a day with two shifts of the same title counts
  /// once (the days, not the shifts).
  final int count;
  final int timedCount;
  final int allDayCount;

  /// Start and end (minutes) of the first stretch of its days ([GroupKeys]),
  /// `null` when none of its events has hours. [endMinute] is `null` when the
  /// events have no end.
  final int? startMinute;
  final int? endMinute;

  /// The most common colour the source gives these events.
  final int? colorValue;

  /// The second stretch of its days (clock minutes): a split shift.
  final int? segment2StartMinute;
  final int? segment2EndMinute;

  /// Every stretch (start, end) of its days, in the order of the day.
  final List<(int, int?)> hours;

  /// The days that have events with hours, in order.
  final List<CivilDate> timedDates;

  /// All-day events are most of its title: a new type for it has no hours.
  final bool mostlyAllDay;

  /// Its days have more than the two stretches a shift type can hold.
  bool get moreSegments => hours.length > 2;

  /// Every stretch says when it ends.
  bool get hasEnds => hours.every((h) => h.$2 != null);

  /// The short code the source uses, when it knows it (an LRHSoft backup).
  final String? codeHint;

  /// A few dates to recognise the group by (first, middle and last).
  final List<CivilDate> sampleDates;

  bool get hasTimes => startMinute != null;
}

/// Groups [occurrences] by [GroupKeys], biggest group first (ties by key).
List<EventGroup> groupEvents(Iterable<EventOccurrence> occurrences) {
  final all = occurrences.toList();
  final keys = GroupKeys(all);
  final byKey = <String, List<EventOccurrence>>{};
  for (final o in all) {
    byKey.putIfAbsent(keys.keyOf(o), () => []).add(o);
  }
  final groups = [
    for (final MapEntry(:key, :value) in byKey.entries)
      _buildGroup(keys, key, value),
  ];
  groups.sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    return byCount != 0 ? byCount : a.key.compareTo(b.key);
  });
  return groups;
}

EventGroup _buildGroup(
  GroupKeys keys,
  String key,
  List<EventOccurrence> items,
) {
  final titleKey = keys.titleKeyOf(items.first);
  final spellings = <String, int>{};
  final colors = <int, int>{};
  final hints = <String, int>{};
  var timed = 0;
  var allDay = 0;
  for (final o in items) {
    final title = o.title.trim();
    spellings[title] = (spellings[title] ?? 0) + 1;
    if (o.hasTimes) {
      timed++;
    } else {
      allDay++;
    }
    final color = o.colorValue;
    if (color != null) colors[color] = (colors[color] ?? 0) + 1;
    final hint = o.codeHint;
    if (hint != null) hints[hint] = (hints[hint] ?? 0) + 1;
  }
  final dates = {for (final o in items) o.date}.toList()..sort();
  final timedDates = {
    for (final o in items)
      if (o.hasTimes) o.date,
  }.toList()..sort();
  final samples = <CivilDate>[
    dates.first,
    if (dates.length > 2) dates[dates.length ~/ 2],
    if (dates.length > 1) dates.last,
  ];
  final hours = keys.hoursOf(key);
  final first = hours.isEmpty ? null : hours.first;
  final second = hours.length > 1 ? hours[1] : null;
  return EventGroup(
    key: key,
    titleKey: titleKey,
    title: _mostCommon(spellings)!,
    count: dates.length,
    timedCount: timed,
    allDayCount: allDay,
    sampleDates: samples,
    startMinute: first?.$1,
    endMinute: first?.$2,
    colorValue: _mostCommon(colors),
    segment2StartMinute: second?.$1,
    segment2EndMinute: second?.$2,
    hours: hours,
    timedDates: timedDates,
    mostlyAllDay: key == titleKey && !keys.mostlyTimed(titleKey),
    codeHint: _mostCommon(hints),
  );
}

/// The key with the highest count; the smallest key among ties, so the answer
/// never depends on the order of the events.
K? _mostCommon<K extends Object>(Map<K, int> counts) {
  K? best;
  var bestCount = 0;
  for (final MapEntry(:key, :value) in counts.entries) {
    if (value > bestCount || (value == bestCount && _less(key, best))) {
      best = key;
      bestCount = value;
    }
  }
  return best;
}

bool _less(Object a, Object? b) {
  if (b == null) return true;
  if (a is String && b is String) return a.compareTo(b) < 0;
  if (a is int && b is int) return a < b;
  return false;
}
