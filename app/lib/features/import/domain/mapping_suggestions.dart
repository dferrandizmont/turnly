import 'dart:math' show min;

import '../../schedule/domain/schedule_domain.dart';
import '../../shift_types/domain/free_color.dart';
import '../../shift_types/domain/shift_type_draft.dart';
import 'event_grouping.dart';

/// Why a shift type is suggested for a group.
enum SuggestionReason {
  /// The title is the name of the type («Mañana»).
  name,

  /// The title is the code of the type («M»).
  code,

  /// The title contains the name or the code («Turno mañana», «Turno M»), or
  /// the name contains the title («Guardia» for «Guardia 24 h»).
  similar,

  /// Same hours, nothing in the title (needs a recurring group).
  times,
}

class MappingSuggestion {
  const MappingSuggestion(this.type, this.reason, this.score);

  final ShiftType type;
  final SuggestionReason reason;

  /// 0..100; only 50 and above is ever suggested.
  final int score;
}

/// A hours-only suggestion needs at least this many days of the group: one
/// «Dentista» at 08:00-14:00 is not a Mañana.
const int minDaysForTimesSuggestion = 4;

/// The best shift type of [types] for [group], or `null` when none fits well
/// enough. By title first (name, code, one inside the other), then by hours
/// (same start and end, or within half an hour, for recurring groups).
///
/// A group with other hours than its title ([EventGroup.isVariant]) only takes
/// a type that matches by title AND has exactly those hours: any other would
/// change the hours of its days. Hours are the ones the type had on each day of
/// the group ([typesOnDays] with [schedule]).
///
/// A type named as [draftFromGroup] names the one for these hours
/// («M 09:00–17:00», from an earlier import) goes before any other, as long as
/// it still has them.
MappingSuggestion? suggestMapping(
  EventGroup group,
  Iterable<ShiftType> types, {
  Schedule? schedule,
}) {
  MappingSuggestion? best;
  final generated = group.hasTimes
      ? normalizeTitle(_typeName(group, _fallbackName, withHours: true).name)
      : null;
  for (final type in types) {
    final onDays = typesOnDays(group, type, schedule);
    final sameHours = onDays.every((t) => _sameHours(group, t));
    if (sameHours && normalizeTitle(type.name) == generated) {
      return MappingSuggestion(type, SuggestionReason.name, 100);
    }
    if (group.isVariant && !sameHours) continue;
    final candidate = _score(group, type, onDays);
    if (candidate == null) continue;
    if (group.isVariant && candidate.reason == SuggestionReason.times) continue;
    if (best == null || candidate.score > best.score) best = candidate;
  }
  return best;
}

/// [type] as it is on each day of [group] that has hours: an edit «only from
/// today» leaves the earlier days with the old ones.
List<ShiftType> typesOnDays(
  EventGroup group,
  ShiftType type,
  Schedule? schedule,
) => schedule == null || group.timedDates.isEmpty
    ? [type]
    : [
        for (final day in group.timedDates)
          schedule.shiftTypeOn(type.id, day) ?? type,
      ];

/// Whether the days of [group] would get hours other than theirs as [type]
/// (or none, for a type without hours). Nothing to say for all-day groups;
/// events with no end only give their starts.
bool changesHours(EventGroup group, ShiftType type) {
  if (!group.hasTimes) return false;
  if (!type.hasTimes) return true;
  bool otherEnd(int? end, int? own) => end != null && end != own;
  return group.moreSegments ||
      group.startMinute != type.startMinute ||
      otherEnd(group.endMinute, type.endMinute) ||
      group.segment2StartMinute != type.segment2StartMinute ||
      otherEnd(group.segment2EndMinute, type.segment2EndMinute);
}

bool _sameHours(EventGroup group, ShiftType type) =>
    !group.moreSegments &&
    group.startMinute == type.startMinute &&
    group.endMinute == type.endMinute &&
    group.segment2StartMinute == type.segment2StartMinute &&
    group.segment2EndMinute == type.segment2EndMinute;

MappingSuggestion? _score(
  EventGroup group,
  ShiftType type,
  List<ShiftType> onDays,
) {
  final title = group.titleKey;
  final name = normalizeTitle(type.name);
  final code = normalizeTitle(type.code);

  if (title.isNotEmpty) {
    if (title == name) {
      return MappingSuggestion(type, SuggestionReason.name, 100);
    }
    if (title == code) {
      return MappingSuggestion(type, SuggestionReason.code, 95);
    }
    // Turnly's own export writes «Name · Code»: the name part is the type.
    if (_exportedName(group.title) case final exported?) {
      if (normalizeTitle(exported.name) == name) {
        final sameCode = normalizeTitle(exported.code) == code;
        return MappingSuggestion(
          type,
          SuggestionReason.name,
          sameCode ? 100 : 99,
        );
      }
    }
    // A title that only looks like the type («Mañana QA» for «Mañana») is no
    // reason to give its days other hours.
    if (onDays.any((t) => changesHours(group, t))) {
      return _byTimes(group, type, onDays);
    }
    final words = title.split(' ');
    if (name.isNotEmpty && _containsWords(words, name.split(' '))) {
      return MappingSuggestion(type, SuggestionReason.similar, 85);
    }
    if (title.length >= 3 &&
        name.isNotEmpty &&
        _containsWords(name.split(' '), words)) {
      return MappingSuggestion(type, SuggestionReason.similar, 80);
    }
    if (code.isNotEmpty && words.length > 1 && words.contains(code)) {
      return MappingSuggestion(type, SuggestionReason.similar, 75);
    }
    // «Descanso», «Free», «Day off»... are the day off of any calendar.
    if (type.category == ShiftCategory.rest && _restTitles.contains(title)) {
      final isLibre = name == 'libre' || name == 'descanso';
      return MappingSuggestion(
        type,
        SuggestionReason.similar,
        isLibre ? 83 : 82,
      );
    }
  }

  return _byTimes(group, type, onDays);
}

/// By hours alone only when they are close on every day: the worst of them.
MappingSuggestion? _byTimes(
  EventGroup group,
  ShiftType type,
  List<ShiftType> onDays,
) {
  int? byTimes = 100;
  for (final onDay in onDays) {
    final score = _timesScore(group, onDay);
    byTimes = score == null || byTimes == null ? null : min(score, byTimes);
  }
  if (byTimes != null) {
    return MappingSuggestion(type, SuggestionReason.times, byTimes);
  }
  return null;
}

final RegExp _exportedTitle = RegExp(r'^(.+?) · ([^·]+)$');

/// The name and code of a title written by Turnly's export («Mañana · M»).
({String name, String code})? _exportedName(String title) {
  final match = _exportedTitle.firstMatch(title.trim());
  if (match == null) return null;
  return (name: match.group(1)!.trim(), code: match.group(2)!.trim());
}

/// Titles (normalized) that mean a day off in the calendars people come from.
const Set<String> _restTitles = {
  'libre',
  'dia libre',
  'descanso',
  'dia de descanso',
  'free',
  'free time',
  'day off',
  'off',
  'rest',
  'rest day',
};

/// Whether [haystack] holds all of [needle] as consecutive words.
bool _containsWords(List<String> haystack, List<String> needle) {
  if (needle.isEmpty || needle.length > haystack.length) return false;
  for (var i = 0; i + needle.length <= haystack.length; i++) {
    var all = true;
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) {
        all = false;
        break;
      }
    }
    if (all) return true;
  }
  return false;
}

int? _timesScore(EventGroup group, ShiftType type) {
  final secondStart = group.segment2StartMinute;
  final secondEnd = group.segment2EndMinute;
  if (!group.hasTimes ||
      group.mostlyAllDay ||
      group.endMinute == null ||
      !type.hasTimes ||
      group.count < minDaysForTimesSuggestion ||
      group.moreSegments ||
      (secondStart != null) != type.hasSegment2 ||
      (secondStart != null && secondEnd == null)) {
    return null;
  }
  final gaps = [
    _circularGap(group.startMinute!, type.startMinute!),
    _circularGap(group.endMinute!, type.endMinute!),
    if (secondStart != null) ...[
      _circularGap(secondStart, type.segment2StartMinute!),
      _circularGap(secondEnd!, type.segment2EndMinute!),
    ],
  ];
  if (gaps.every((g) => g == 0)) return 70;
  if (gaps.every((g) => g <= 30)) return 60;
  return null;
}

/// Distance between two times of day, going round midnight.
int _circularGap(int a, int b) {
  final d = (a - b).abs() % 1440;
  return d > 720 ? 1440 - d : d;
}

/// A shift type the user can create from [group]: the name and the hours of
/// the events, a code nobody uses yet and a colour not in use. A group with
/// other hours than its title carries them in the name, to tell both types
/// apart.
///
/// [existing] are the shift types already there (their codes and colours are
/// avoided); [alsoTaken] are the codes and colours of the types created for
/// other groups of the same import. With [keepSourceColor] (a source that
/// has real shift types, an LRHSoft backup) the colour of the source is used
/// as it is (free colours are allowed) instead of moving to one nobody uses.
ShiftTypeDraft draftFromGroup(
  EventGroup group, {
  required Iterable<ShiftType> existing,
  Iterable<ShiftTypeDraft> alsoTaken = const [],
  List<int> palette = const [],
  String fallbackName = _fallbackName,
  bool keepSourceColor = false,
}) {
  final rawName = group.title.trim();
  final (:base, :name) = _typeName(
    group,
    fallbackName,
    withHours: group.isVariant,
  );
  final takenCodes = <String>[
    for (final t in existing) t.code,
    for (final d in alsoTaken) d.code,
  ];
  final upper = rawName.toUpperCase();
  // A title that is already short (M, LD, N12) is the code itself.
  final direct = rawName.length <= maxShiftCodeLength
      ? sanitizeShiftCode(upper)
      : '';
  final lowered = {for (final c in takenCodes) c.toLowerCase()};
  final hint = group.codeHint;
  final fromHint = hint == null
      ? ''
      : suggestCodeFromAbbreviation(hint, base, takenCodes);
  final code = fromHint.isNotEmpty
      ? fromHint
      : direct.isNotEmpty && !lowered.contains(direct.toLowerCase())
      ? direct
      : suggestShiftCode(base, takenCodes);
  final safeCode = _freeCode(code.isEmpty ? 'X' : code, takenCodes);

  final usedColors = <int>{
    for (final t in existing) t.colorValue,
    for (final d in alsoTaken) d.colorValue,
  };
  final fromSource = group.colorValue;
  final int color;
  if (fromSource != null && keepSourceColor) {
    color = FreeColor.normalize(fromSource);
  } else if (fromSource != null && !usedColors.contains(fromSource)) {
    color = fromSource;
  } else {
    color = palette.firstWhere(
      (c) => !usedColors.contains(c),
      orElse: () => palette.isEmpty ? 0xFF4B4FD1 : palette.first,
    );
  }

  final timed = group.hasTimes && !group.mostlyAllDay;
  return ShiftTypeDraft(
    name: name,
    code: safeCode,
    colorValue: color,
    category: timed ? ShiftCategory.work : _categoryFor(group.titleKey),
    hasTimes: timed,
    startMinute: group.startMinute ?? 8 * 60,
    endMinute:
        group.endMinute ?? ((group.startMinute ?? 8 * 60) + 8 * 60) % 1440,
    segment2StartMinute:
        timed && group.endMinute != null && group.segment2EndMinute != null
        ? group.segment2StartMinute
        : null,
    segment2DurationMinutes:
        timed &&
            group.endMinute != null &&
            group.segment2StartMinute != null &&
            group.segment2EndMinute != null
        ? _minutesBetween(group.segment2StartMinute!, group.segment2EndMinute!)
        : null,
  );
}

/// The name of a new type of a group whose title has no letters.
const String _fallbackName = 'Turno';

/// The name of a new type for [group] and the title part of it. With
/// [withHours] the name carries them («Mañana 09:00–17:00»), the title cut
/// short to fit.
({String base, String name}) _typeName(
  EventGroup group,
  String fallbackName, {
  required bool withHours,
}) {
  final title = group.title.trim();
  final hours = withHours ? ' ${_hoursText(group)}' : '';
  final room = maxShiftNameLength - hours.length;
  final base = title.isEmpty
      ? fallbackName
      : title.length > room
      ? title.substring(0, room).trim()
      : title;
  return (base: base, name: '$base$hours');
}

/// [code] when nobody in [taken] uses it (any case); else its first letter,
/// or another one, with a number, and when those are all taken any three
/// characters. [suggestShiftCode] gives a used code back when every prefix of
/// the name is taken.
String _freeCode(String code, Iterable<String> taken) {
  final used = {for (final c in taken) c.toLowerCase()};
  if (!used.contains(code.toLowerCase())) return code;
  final first = String.fromCharCode(code.runes.first);
  final letters = 'XABCDEFGHIJKLMNOPQRSTUVWYZ'.split('');
  final any = [...letters, ...'0123456789'.split('')];
  Iterable<String> candidates() sync* {
    for (final letter in [first, ...letters]) {
      for (var n = 2; n <= 99; n++) {
        yield '$letter$n';
      }
    }
    for (final a in letters) {
      for (final b in any) {
        for (final c in any) {
          yield '$a$b$c';
        }
      }
    }
  }

  // Over thirty thousand codes, more than the types anyone has: never all
  // taken.
  return candidates().firstWhere(
    (c) => c.length <= maxShiftCodeLength && !used.contains(c.toLowerCase()),
  );
}

/// «09:00–17:00», or «09:00» when the events have no end. A split day gives
/// «09–13/17–21», or only its two starts when that is too long for a name.
String _hoursText(EventGroup group) {
  String two(int n) => n.toString().padLeft(2, '0');
  String clock(int minute) => '${two(minute ~/ 60)}:${two(minute % 60)}';
  String short(int minute) =>
      minute % 60 == 0 ? two(minute ~/ 60) : clock(minute);
  final start = group.startMinute!;
  final end = group.endMinute;
  final second = group.segment2StartMinute;
  if (second == null) {
    return end == null ? clock(start) : '${clock(start)}–${clock(end)}';
  }
  final secondEnd = group.segment2EndMinute;
  if (end != null && secondEnd != null) {
    final text =
        '${short(start)}–${short(end)}/${short(second)}–${short(secondEnd)}';
    if (text.length <= 15) return text;
  }
  return '${clock(start)}/${clock(second)}';
}

/// Minutes from [start] to [end] going forward; the same time twice is 24 h.
int _minutesBetween(int start, int end) {
  final d = (end - start) % 1440;
  return d == 0 ? 1440 : d;
}

final RegExp _nonAlphanumeric = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// A code for a new shift type from the short text another app uses for it
/// («Mor.», «Mor./Aft.», «N», «GM»), or `''` when there is nothing to use.
///
/// One word of up to three characters is the code itself («Mor.» is «Mor»);
/// a longer word is cut to three; several words give their initials
/// («Mor./Aft.» is «MA»). A code that [taken] already uses (any case) is
/// replaced by the first letters of [name], as in the shift editor.
String suggestCodeFromAbbreviation(
  String abbreviation,
  String name,
  Iterable<String> taken,
) {
  final words = [
    for (final w in abbreviation.split(_nonAlphanumeric))
      if (w.isNotEmpty) w,
  ];
  if (words.isEmpty) return suggestShiftCode(name, taken);
  final candidate = words.length == 1
      ? fitShiftCode(words.first, fallback: '')
      : fitShiftCode(
          words.take(maxShiftCodeLength).map((w) => w.substring(0, 1)).join(),
          fallback: '',
        ).toUpperCase();
  final used = {for (final c in taken) c.toLowerCase()};
  if (candidate.isNotEmpty && !used.contains(candidate.toLowerCase())) {
    return candidate;
  }
  return suggestShiftCode(name, taken);
}

final RegExp _restWords = RegExp(
  r'\b(libre|libres|descanso|descansos|festivo|festivos|off|rest|free|saliente)\b',
);
final RegExp _absenceWords = RegExp(
  r'\b(vacaciones|vacacion|permiso|baja|moscoso|moscosos|asuntos propios|'
  r'libre disposicion|ausencia|enfermedad|licencia|excedencia|holiday)\b',
);

ShiftCategory _categoryFor(String key) {
  if (_absenceWords.hasMatch(key)) return ShiftCategory.absence;
  if (_restWords.hasMatch(key)) return ShiftCategory.rest;
  return ShiftCategory.work;
}
