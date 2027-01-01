// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get backupSwapApplicationsSkipped =>
      'Some shift swap records couldn’t be restored. Their data was kept for recovery.';

  @override
  String swapRestoreSkipped(String date) {
    return 'Your shift for $date stayed as it was because the applied swap couldn’t be verified.';
  }

  @override
  String get swapRemoveKept =>
      'The swap wasn’t removed: it’s still in the swap book and none of its dates were changed.';

  @override
  String swapApplyConflict(String date, String name) {
    return 'There’s already another swap applied on $date (with $name): take it off the schedule first.';
  }

  @override
  String get swapRestoreOnSave =>
      'Saving will restore the previous shifts where possible.';

  @override
  String get onboardingRestoreReceived => 'Review received backup';

  @override
  String get dayDetailResetManual => 'Remove manual change';

  @override
  String get dayDetailNoRotation => 'This day has no rotation.';

  @override
  String get summaryEstimateExtrasExcluded => 'Overtime excluded from estimate';

  @override
  String monthStripUnrecorded(String date) {
    return 'No shift recorded: $date';
  }

  @override
  String get swapEditReturnDate => 'Change return date';

  @override
  String get swapUnapplyNoSnapshot =>
      'There’s no record of the shifts before this swap. Your schedule is unchanged.';

  @override
  String swapDates(String given, String received) {
    return 'Give on $given and receive on $received';
  }

  @override
  String get appName => 'Turnly';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get keyboardDone => 'Done';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get retry => 'Try again';

  @override
  String get back => 'Back';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get calendarToday => 'Today';

  @override
  String calendarPickMonth(String month) {
    return '$month, choose month';
  }

  @override
  String get calendarPreviousMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String calendarHeaderTomorrow(String date, String shifts) {
    return 'Tomorrow ($date): $shifts shift';
  }

  @override
  String calendarHeaderTomorrowNone(String date) {
    return 'Tomorrow ($date): no shift';
  }

  @override
  String get todayLabelNow => 'Now';

  @override
  String get todayLabelTonight => 'Tonight';

  @override
  String get todayLabelToday => 'Today';

  @override
  String get todayLabelFree => 'Off today';

  @override
  String get todayLabelDone => 'Done for today';

  @override
  String todayFinishedAt(String time) {
    return 'Finished at $time';
  }

  @override
  String get todayLabelGap => 'Break';

  @override
  String todayBackAt(String time) {
    return 'Back at $time';
  }

  @override
  String todayBackIn(String duration) {
    return 'Back in $duration';
  }

  @override
  String get todayFreeTitle => 'Off';

  @override
  String todayUntil(String time) {
    return 'Until $time';
  }

  @override
  String todayStartsIn(String duration) {
    return 'Starts in $duration';
  }

  @override
  String todayEndsIn(String duration) {
    return 'Ends in $duration';
  }

  @override
  String todayNext(String name, String weekday, String time) {
    return 'Next: $name, $weekday $time';
  }

  @override
  String get todayNoNext => 'No shifts coming up';

  @override
  String todayAlso(String shift) {
    return '+ $shift';
  }

  @override
  String get offToday => 'Off today';

  @override
  String offTodayBack(String date) {
    return 'Off today; back $date';
  }

  @override
  String get offTomorrow => 'Off tomorrow';

  @override
  String offOn(String date) {
    return 'Next day off: $date';
  }

  @override
  String offWeekend(String range) {
    return 'Weekend off: $range';
  }

  @override
  String offStreak(int worked) {
    return '$worked days in a row';
  }

  @override
  String offStreakLeft(int worked, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left to go',
      one: '1 to go',
    );
    return '$worked days in a row; $_temp0';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String durationDays(int days) {
    return '$days d';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get durationWheelHours => 'h';

  @override
  String get durationWheelMinutes => 'min';

  @override
  String get calendarNoShift => 'No shift';

  @override
  String calendarShiftWithTimes(String name, String times) {
    return '$name $times';
  }

  @override
  String get calendarWeekdayMon => 'M';

  @override
  String get calendarWeekdayTue => 'T';

  @override
  String get calendarWeekdayWed => 'W';

  @override
  String get calendarWeekdayThu => 'T';

  @override
  String get calendarWeekdayFri => 'F';

  @override
  String get calendarWeekdaySat => 'S';

  @override
  String get calendarWeekdaySun => 'S';

  @override
  String get daySemanticsToday => 'today';

  @override
  String get daySemanticsNoShift => 'no shift';

  @override
  String daySemanticsShift(String name, String start, String end) {
    return '$name from $start to $end';
  }

  @override
  String daySemanticsShiftSplit(
    String name,
    String start,
    String end,
    String start2,
    String end2,
  ) {
    return '$name from $start to $end and from $start2 to $end2';
  }

  @override
  String daySemanticsAnd(String first, String second) {
    return '$first and $second';
  }

  @override
  String daySemanticsHoliday(String name) {
    return 'public holiday: $name';
  }

  @override
  String get daySemanticsNote => 'with a note';

  @override
  String daySwapWith(String name) {
    return 'Swap with $name';
  }

  @override
  String daySemanticsSwap(String name) {
    return 'swap with $name';
  }

  @override
  String daySemanticsOvertime(String duration) {
    return 'overtime: $duration';
  }

  @override
  String daySemanticsEarlyLeave(String duration) {
    return 'left early: $duration';
  }

  @override
  String dayCellMoreShifts(int count) {
    return '+$count';
  }

  @override
  String daySheetHoliday(String name) {
    return 'Public holiday: $name';
  }

  @override
  String get daySheetNote => 'Note';

  @override
  String get daySheetEmpty => 'No shift on this day.';

  @override
  String get dayPaneClose => 'Close day';

  @override
  String get upcomingTitle => 'Upcoming days';

  @override
  String dayDetailSourcePattern(String name) {
    return 'From your rotation “$name”';
  }

  @override
  String get dayDetailSourceOverride => 'Changed by hand';

  @override
  String get dayDetailAdd => 'Add shift';

  @override
  String get dayDetailDouble => 'Add a second shift';

  @override
  String get dayDetailReset => 'Back to the rotation';

  @override
  String dayDetailPatternGives(String shifts) {
    return 'According to your rotation: $shifts';
  }

  @override
  String dayRotationEnded(String name, String date) {
    return 'Your rotation “$name” ended on $date';
  }

  @override
  String get dayRotationMenu => 'Rotation';

  @override
  String get dayRotationRestart => 'Start the rotation here';

  @override
  String get dayRotationEndHere => 'Last day of this rotation';

  @override
  String get dayRotationResume => 'Start your rotation here';

  @override
  String get dayRotationRestartTitle => 'Start the rotation here?';

  @override
  String dayRotationRestartBody(String name, String date, String shifts) {
    return 'Your rotation “$name” will start again on $date: that day becomes the first day of the cycle ($shifts).';
  }

  @override
  String dayRotationRestartBodyStep(
    String name,
    String date,
    int day,
    String shifts,
  ) {
    return 'Your rotation “$name” will start again on $date: that day becomes day $day of the cycle ($shifts).';
  }

  @override
  String get dayRotationEndKeepsOthers =>
      'The other rotations keep their dates.';

  @override
  String dayRotationRestartOthersUntil(String date) {
    return 'This rotation will take priority up to and including $date. The other rotations will still apply on dates outside that interval.';
  }

  @override
  String get dayRotationRestartOthers =>
      'The rotations you had set for after that day will be removed.';

  @override
  String get dayRotationKeeps =>
      'The days before and your changes by hand are not touched.';

  @override
  String get dayRotationStartConfirm => 'Start here';

  @override
  String dayRotationStartDone(String date) {
    return 'The rotation starts on $date';
  }

  @override
  String get dayRotationEndTitle => 'End the rotation on this day?';

  @override
  String dayRotationEndBody(String name, String date) {
    return 'Your rotation “$name” will end on $date.';
  }

  @override
  String dayRotationEndThenNone(String date) {
    return 'On $date, no rotation will be assigned.';
  }

  @override
  String dayRotationEndThenOther(String date, String name) {
    return 'On $date your rotation “$name” will apply.';
  }

  @override
  String get dayRotationResumeTitle => 'Start your rotation here?';

  @override
  String dayRotationResumeBody(String name, String date) {
    return 'Your rotation “$name” will apply again from $date, with no end date.';
  }

  @override
  String dayRotationResumeBodyUntil(String name, String date, String until) {
    return 'Your rotation “$name” will apply again from $date to $until, the day before the next rotation starts.';
  }

  @override
  String get dayDetailNoteHint => 'Write a note for this day';

  @override
  String get dayDetailUserHoliday => 'Custom holiday';

  @override
  String get dayDetailUserHolidayDefault => 'Custom holiday';

  @override
  String get dayDetailUserHolidayNameHint => 'Holiday name';

  @override
  String get dayDetailDuplicate => 'Copy to another day';

  @override
  String get dayDetailDuplicateHelp => 'Copy to this day';

  @override
  String dayDetailDuplicated(String date) {
    return 'Copied to $date';
  }

  @override
  String get dayDetailClear => 'Clear day';

  @override
  String get dayDetailCleared => 'Day cleared';

  @override
  String get dayDetailMoveUp => 'Move up';

  @override
  String get dayDetailMoveDown => 'Move down';

  @override
  String dayDetailRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get dayDetailUndo => 'Undo the last change to this day';

  @override
  String dayDetailShiftMenu(String name) {
    return 'Options for $name';
  }

  @override
  String get dayDetailChange => 'Change';

  @override
  String dayDetailChangeTitle(String name) {
    return 'Change $name to…';
  }

  @override
  String get dayDetailChangeHint =>
      'To swap a shift for another, tap its menu.';

  @override
  String get dayDetailMore => 'More options';

  @override
  String get dayMoreExtras => 'Overtime';

  @override
  String get dayMoreReminder => 'Alert';

  @override
  String get dayMoreAlarm => 'Alarm';

  @override
  String get dayMoreDuplicate => 'Duplicate';

  @override
  String get dayMoreClear => 'Clear';

  @override
  String get dayExtrasTitle => 'Overtime / Left early';

  @override
  String get dayExtrasOvertime => 'Overtime';

  @override
  String get dayExtrasEarlyLeave => 'Left early';

  @override
  String get dayExtrasNone => 'None';

  @override
  String get dayExtrasHelper =>
      'Added to or taken from the month’s hours and the estimate. Set it to 0 to remove it.';

  @override
  String dayExtrasMore(String label) {
    return 'More $label';
  }

  @override
  String dayExtrasLess(String label) {
    return 'Less $label';
  }

  @override
  String dayExtrasValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get shiftTypesTitle => 'My shifts';

  @override
  String get shiftTypesEditEntry => 'Edit shifts';

  @override
  String get shiftTypesEmptyTitle => 'You have no shifts';

  @override
  String get shiftTypesEmptyMessage =>
      'Create the first one so you can paint it on the calendar.';

  @override
  String get shiftTypesNew => 'New shift';

  @override
  String get shiftTypesNewTitle => 'New shift';

  @override
  String get shiftTypesEditTitle => 'Edit shift';

  @override
  String get shiftTypesNotFound => 'We can’t find this shift';

  @override
  String get shiftTypesNotFoundMessage =>
      'You may have archived it. Go back to the list of shifts.';

  @override
  String get shiftTypesArchive => 'Archive';

  @override
  String shiftTypesArchiveTitle(String name) {
    return 'Archive “$name”?';
  }

  @override
  String get shiftTypesArchiveBody =>
      'It won’t show up when you paint anymore. Days that already use it will keep showing it.';

  @override
  String get shiftTypesArchiveConfirm => 'Archive';

  @override
  String get shiftTypesDragHandle => 'Drag to reorder';

  @override
  String shiftTypesArchivedSection(int count) {
    return 'Archived ($count)';
  }

  @override
  String get shiftTypesArchivedHelp =>
      'They no longer show up when you paint. Restore them to put them back in the palette.';

  @override
  String get shiftTypesRestore => 'Restore';

  @override
  String shiftTypesRestoreSemantic(String name) {
    return 'Restore “$name”';
  }

  @override
  String shiftTypesRestored(String name) {
    return '“$name” restored';
  }

  @override
  String get patternDiscardTitle => 'Discard the sequence?';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get discardChangesBody => 'Unsaved changes will be lost.';

  @override
  String get discardChangesConfirm => 'Discard';

  @override
  String get discardChangesKeep => 'Keep editing';

  @override
  String get shiftTypesDiscardTitle => 'Discard your changes?';

  @override
  String get shiftTypesDiscardBody =>
      'What you changed in this shift won’t be saved.';

  @override
  String get shiftTypesDiscardKeep => 'Keep editing';

  @override
  String get shiftTypesDiscardConfirm => 'Discard';

  @override
  String get shiftTypesScopeTitle => 'Which days does the change affect?';

  @override
  String get shiftTypesScopeBody =>
      'You changed the hours or the pay of this shift, and you already have it on past days.';

  @override
  String get shiftTypesScopeAll => 'Fix it on every day';

  @override
  String get shiftTypesScopeAllHint =>
      'It was a mistake: past days change their hours and pay too.';

  @override
  String shiftTypesScopeAllHintSince(String date) {
    return 'It was a mistake: days from $date change, when you last changed this shift. Earlier days stay as they are.';
  }

  @override
  String get shiftTypesScopeFromToday => 'Only from today';

  @override
  String get shiftTypesScopeFromTodayHint =>
      'Your working hours or your rate changed: past days stay as they were.';

  @override
  String get shiftTypesNoTimes => 'No times';

  @override
  String shiftTypesRatePerHour(String rate) {
    return '$rate/h';
  }

  @override
  String shiftTypesFixedPlusPerShift(String amount) {
    return '+$amount per shift';
  }

  @override
  String get shiftTypesCategoryWork => 'Work';

  @override
  String get shiftTypesCategoryRest => 'Rest';

  @override
  String get shiftTypesCategoryAbsence => 'Absence';

  @override
  String get shiftTypesNameLabel => 'Name';

  @override
  String get shiftTypesCodeLabel => 'Code';

  @override
  String get shiftTypesCodeHelper =>
      '1 to 3 characters. It’s what you see in each box of the month.';

  @override
  String get shiftTypesColorLabel => 'Color';

  @override
  String shiftTypesColorOption(int number, int total) {
    return 'Color $number of $total';
  }

  @override
  String shiftTypesColorOptionNamed(String name, int number, int total) {
    return '$name, $number of $total';
  }

  @override
  String get shiftColorNameOrange => 'Orange';

  @override
  String get shiftColorNameCoral => 'Coral';

  @override
  String get shiftColorNameIndigo => 'Indigo';

  @override
  String get shiftColorNameLightGrey => 'Light gray';

  @override
  String get shiftColorNameRed => 'Red';

  @override
  String get shiftColorNameLilac => 'Lilac';

  @override
  String get shiftColorNameGreen => 'Green';

  @override
  String get shiftColorNameTeal => 'Teal';

  @override
  String get shiftColorNameRaspberry => 'Raspberry';

  @override
  String get shiftColorNamePink => 'Pink';

  @override
  String get shiftColorNameTangerine => 'Tangerine';

  @override
  String get shiftColorNameYellow => 'Yellow';

  @override
  String get shiftColorNameLime => 'Lime';

  @override
  String get shiftColorNameForest => 'Forest green';

  @override
  String get shiftColorNameMint => 'Mint';

  @override
  String get shiftColorNameCyan => 'Cyan';

  @override
  String get shiftColorNameSkyBlue => 'Sky blue';

  @override
  String get shiftColorNameBlue => 'Blue';

  @override
  String get shiftColorNameCobalt => 'Cobalt';

  @override
  String get shiftColorNameViolet => 'Violet';

  @override
  String get shiftColorNamePurple => 'Purple';

  @override
  String get shiftColorNameBrown => 'Brown';

  @override
  String get shiftColorNameGrey => 'Gray';

  @override
  String get shiftColorNameGraphite => 'Graphite';

  @override
  String get shiftTypesColorCurrent => 'Current color';

  @override
  String get shiftTypesIconLabel => 'Icon';

  @override
  String get shiftTypesIconHelper =>
      'Optional. It shows next to the code when there’s room; the code and the color are always there.';

  @override
  String get shiftTypesIconNone => 'No icon';

  @override
  String get shiftTypesIconChoose => 'Choose icon';

  @override
  String shiftTypesIconCurrent(String name) {
    return 'Icon: $name';
  }

  @override
  String get shiftIconNameSun => 'Sun';

  @override
  String get shiftIconNameMoon => 'Moon';

  @override
  String get shiftIconNameSunrise => 'Sunrise';

  @override
  String get shiftIconNameHospital => 'Hospital';

  @override
  String get shiftIconNameAmbulance => 'Ambulance';

  @override
  String get shiftIconNamePolice => 'Police';

  @override
  String get shiftIconNameFire => 'Firefighters';

  @override
  String get shiftIconNameFactory => 'Factory';

  @override
  String get shiftIconNameTruck => 'Truck';

  @override
  String get shiftIconNamePlane => 'Plane';

  @override
  String get shiftIconNameSchool => 'School';

  @override
  String get shiftIconNameHome => 'Home';

  @override
  String get shiftIconNameBeach => 'Beach';

  @override
  String get shiftIconNameBed => 'Bed';

  @override
  String get shiftIconNameStar => 'Star';

  @override
  String get shiftIconNameHeart => 'Heart';

  @override
  String get shiftIconNameCoffee => 'Coffee';

  @override
  String get shiftIconNameBook => 'Book';

  @override
  String get shiftIconNameMoney => 'Money';

  @override
  String get shiftIconNameAlert => 'Alert';

  @override
  String get shiftIconNamePhone => 'Phone';

  @override
  String get shiftIconNameCar => 'Car';

  @override
  String get shiftIconNameTrain => 'Train';

  @override
  String get shiftIconNameBus => 'Bus';

  @override
  String get shiftIconNameShop => 'Shop';

  @override
  String get shiftIconNameTool => 'Tools';

  @override
  String get shiftIconNameBaby => 'Baby';

  @override
  String get shiftIconNameSport => 'Sport';

  @override
  String get shiftIconNameParty => 'Party';

  @override
  String get shiftIconNameMedical => 'Medical';

  @override
  String get shiftTypesColorMore => 'More colors…';

  @override
  String get shiftTypesColorPickerTitle => 'Pick your color';

  @override
  String get shiftTypesColorPickerHelp =>
      'See how the box looks in light and dark mode. The text adjusts itself so it’s easy to read.';

  @override
  String get shiftTypesColorHue => 'Hue';

  @override
  String get shiftTypesColorSaturation => 'Saturation';

  @override
  String get shiftTypesColorLightness => 'Lightness';

  @override
  String shiftTypesColorHueSpoken(int degrees) {
    return '$degrees degrees';
  }

  @override
  String shiftTypesColorPercentSpoken(int percent) {
    return '$percent percent';
  }

  @override
  String get shiftTypesColorHexLabel => 'Hex code';

  @override
  String get shiftTypesColorHexError =>
      'Type 6 digits or letters from A to F, for example #1C7ED6.';

  @override
  String get shiftTypesColorUse => 'Use this color';

  @override
  String get shiftTypesCategoryLabel => 'Category';

  @override
  String get shiftTypesTimesLabel => 'Times';

  @override
  String shiftTypesStarts(String time) {
    return 'Starts $time';
  }

  @override
  String shiftTypesEnds(String time) {
    return 'Ends $time';
  }

  @override
  String get shiftTypesPickStart => 'Start time';

  @override
  String get shiftTypesPickEnd => 'End time';

  @override
  String shiftTypesDuration(String duration) {
    return 'Lasts $duration';
  }

  @override
  String shiftTypesEndsNextDay(String duration) {
    return 'Ends the next day · lasts $duration';
  }

  @override
  String get shiftTypesTwentyFourHours =>
      'Lasts 24 h: ends the next day at the same time';

  @override
  String get shiftTypesSplitLabel => 'Split shift';

  @override
  String get shiftTypesSplitHelper =>
      'Two parts on the same day, with an unpaid break in between that doesn’t count as worked.';

  @override
  String get shiftTypesSplitTemplate => 'Use “Split 09–13 / 17–21”';

  @override
  String get shiftTypesSplitSecondTitle => 'Second part';

  @override
  String get shiftTypesPickSecondStart => 'Part 2 start';

  @override
  String get shiftTypesPickSecondEnd => 'Part 2 end';

  @override
  String shiftTypesSplitSummary(String first, String second, String total) {
    return 'You work $first and $second: $total in total';
  }

  @override
  String get shiftTypesErrorSplitIncomplete =>
      'Set when the second part starts and ends, or turn off the split shift.';

  @override
  String get shiftTypesErrorSplitStart =>
      'The start time of the second part isn’t valid.';

  @override
  String get shiftTypesErrorSplitDuration =>
      'The second part has to last between 1 minute and 24 h.';

  @override
  String get shiftTypesErrorSplitNotAfter =>
      'The second part can’t start right when the first one ends: that would be a single part. Leave a break between them.';

  @override
  String get shiftTypesErrorSplitTooLong =>
      'The two parts and the break between them don’t fit in 24 h. Check that the second one starts after the first one ends.';

  @override
  String get shiftTypesBreakLabel => 'Unpaid break';

  @override
  String get shiftTypesBreakUnit => 'min';

  @override
  String get shiftTypesBreakHint => '0 min';

  @override
  String get shiftTypesRateHint => 'No rate';

  @override
  String get shiftTypesBreakHelper =>
      'Minutes of the shift that aren’t paid. Leave it empty if all of it is paid.';

  @override
  String shiftTypesPaidHelper(String duration) {
    return '$duration paid';
  }

  @override
  String get shiftTypesNightLabel => 'Night shift';

  @override
  String get shiftTypesNightHelper =>
      'Automatic counts the hours between 22:00 and 06:00 as night hours.';

  @override
  String get shiftTypesNightAuto => 'Automatic';

  @override
  String get shiftTypesNightAlways => 'Always night';

  @override
  String get shiftTypesNightNever => 'Never night';

  @override
  String get shiftTypesFixedPlusLabel => 'Shift allowance (optional)';

  @override
  String get shiftTypesFixedPlusHelper => 'Added once for each shift worked.';

  @override
  String get shiftTypesFixedPlusHint => 'No allowance';

  @override
  String get shiftTypesRateLabel => 'Hourly rate (optional)';

  @override
  String get shiftTypesRateHelper =>
      'To work out how much you earn in the monthly summary.';

  @override
  String shiftTypesRateUnit(String symbol) {
    return '$symbol/h';
  }

  @override
  String get shiftTypesPreviewLabel => 'How it will look in the month';

  @override
  String get shiftTypesPreviewLight => 'Light';

  @override
  String get shiftTypesPreviewDark => 'Dark';

  @override
  String shiftTypesPreviewContrast(String ratio) {
    return 'Contrast $ratio:1';
  }

  @override
  String get shiftTypesErrorCodeEmpty => 'Type a code of 1 to 3 characters';

  @override
  String get shiftTypesErrorCodeTooLong =>
      'The code takes up to 3 characters, with no emojis or spaces';

  @override
  String shiftTypesErrorCodeTaken(String name) {
    return '“$name” already uses this code';
  }

  @override
  String get shiftTypesErrorNameEmpty => 'Give the shift a name';

  @override
  String get shiftTypesErrorBreak =>
      'The break has to be shorter than the shift';

  @override
  String get shiftTypesErrorRate => 'Type a valid amount, for example 12.50';

  @override
  String get paintFab => 'Paint';

  @override
  String get paintHeader => 'Painting';

  @override
  String paintHeaderShift(String name, String times) {
    return '$name · $times';
  }

  @override
  String get paintDone => 'Done';

  @override
  String get paintDouble => 'Double';

  @override
  String get paintEraser => 'Erase';

  @override
  String get paintToolsLabel => 'Painting tools';

  @override
  String get paintModeReplace => 'Change the shift';

  @override
  String get paintModeAdd => 'Add another shift';

  @override
  String get paintModeAddSpoken => 'Add another shift (double)';

  @override
  String paintHeaderMode(String header, String mode) {
    return '$header · $mode';
  }

  @override
  String get paintPreviewTitle => 'When you tap a day';

  @override
  String get paintPreviewTitleDouble => 'When you tap a day (double)';

  @override
  String get paintPreviewReplace => 'Replaces what is there';

  @override
  String get paintPreviewAdd => 'Goes next to what is there';

  @override
  String get paintPreviewErase => 'Leaves the day empty';

  @override
  String get paintPreviewEmpty => 'empty';

  @override
  String paintPreviewSpoken(
    String title,
    String before,
    String after,
    String effect,
  ) {
    return '$title: $before becomes $after. $effect';
  }

  @override
  String paintPreviewSpokenTimes(
    String title,
    String before,
    String after,
    String times,
    String effect,
  ) {
    return '$title: $before becomes $after, $times. $effect';
  }

  @override
  String paintToolSpoken(String name, String times) {
    return '$name, $times';
  }

  @override
  String get selectionHeader => 'Selection';

  @override
  String get selectionHint =>
      'Tap days, or touch and hold and drag to pick several';

  @override
  String selectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'No days',
    );
    return '$_temp0';
  }

  @override
  String get selectionBarLabel => 'Actions for the selected days';

  @override
  String get selectionSetShift => 'Set shift…';

  @override
  String get selectionDouble => 'Double with…';

  @override
  String get selectionClear => 'Clear';

  @override
  String get selectionReset => 'Back to the rotation';

  @override
  String get selectionCopy => 'Copy';

  @override
  String get selectionCut => 'Cut';

  @override
  String get selectionPaste => 'Paste';

  @override
  String get selectionRepeat => 'Repeat…';

  @override
  String get selectionNote => 'Note…';

  @override
  String get selectionCancel => 'Cancel';

  @override
  String get selectionCellSelected => 'selected';

  @override
  String get selectionSetShiftTitle => 'Set shift';

  @override
  String get selectionSetShiftHelp =>
      'Replaces the shifts of the selected days.';

  @override
  String get selectionDoubleTitle => 'Add a second shift';

  @override
  String get selectionDoubleHelp =>
      'Adds the shift to whatever the selected days already have.';

  @override
  String get selectionNoteTitle => 'Note for the selected days';

  @override
  String get selectionNoteHint => 'The same note on every day';

  @override
  String get selectionNoteSave => 'Save note';

  @override
  String get selectionNoteRemove => 'Remove notes';

  @override
  String get selectionPasteTitle => 'Paste days';

  @override
  String selectionPasteSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days are pasted',
      one: '1 day is pasted',
    );
    return '$_temp0 starting $date.';
  }

  @override
  String selectionPasteReach(String from, String to) {
    return 'It will be pasted from $from to $to.';
  }

  @override
  String get selectionPasteReplaces =>
      'The shifts on those days are replaced. You can undo it.';

  @override
  String get selectionIncludeNotes => 'Include notes';

  @override
  String get selectionIncludeNotesHelp =>
      'The notes of the copied days replace the ones on the target days.';

  @override
  String get selectionCutNotesMove => 'When you cut, notes move with the days.';

  @override
  String get selectionPasteConfirm => 'Paste';

  @override
  String get selectionRepeatTitle => 'Repeat the selected days';

  @override
  String selectionRepeatTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String get selectionRepeatLess => 'One time less';

  @override
  String get selectionRepeatMore => 'One time more';

  @override
  String selectionRepeatPreview(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Changes $count more days, until $date.',
      one: 'Changes 1 more day, until $date.',
    );
    return '$_temp0';
  }

  @override
  String get selectionRepeatConfirm => 'Repeat';

  @override
  String selectionChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days changed',
      one: '1 day changed',
    );
    return '$_temp0';
  }

  @override
  String get selectionNothingChanged => 'Those days were already like that';

  @override
  String selectionCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days copied',
      one: '1 day copied',
    );
    return '$_temp0. Pick the start day and tap Paste.';
  }

  @override
  String selectionCutDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days cut',
      one: '1 day cut',
    );
    return '$_temp0. Pick the start day and tap Paste.';
  }

  @override
  String selectionPasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days pasted',
      one: '1 day pasted',
    );
    return '$_temp0';
  }

  @override
  String selectionRepeated(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '$times times',
      one: 'once',
    );
    return 'Repeated $_temp0';
  }

  @override
  String get selectionRunsTitle => 'My rotations';

  @override
  String get selectionRunsSubtitle => 'End or remove a pattern in one go';

  @override
  String get selectionRunsEmptyTitle => 'No rotations';

  @override
  String get selectionRunsEmptyMessage =>
      'Apply a pattern and your first rotation will show up here.';

  @override
  String selectionRunsRange(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String selectionRunsOpenEnded(String from) {
    return 'From $from, no end date';
  }

  @override
  String selectionRunsStep(int day) {
    return 'Starts on day $day of the cycle';
  }

  @override
  String get selectionRunsActive => 'Running';

  @override
  String get selectionRunsFuture => 'Hasn’t started yet';

  @override
  String get selectionRunsEnded => 'Ended';

  @override
  String get selectionRunsEnd => 'End here';

  @override
  String get selectionRunsEndHelp => 'First day without the rotation';

  @override
  String selectionRunsEndDone(String date) {
    return 'The rotation ends on $date';
  }

  @override
  String get selectionRunsDelete => 'Delete';

  @override
  String selectionRunsDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get selectionRunsDeleteBody =>
      'It’s removed from the whole calendar. Days you changed by hand and notes stay as they are. You can undo it.';

  @override
  String get selectionRunsDeleted => 'Rotation deleted';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaOpenTooltip => 'Notes agenda';

  @override
  String get agendaSearchHint => 'Search notes and shifts';

  @override
  String get agendaSearchHintShort => 'Search';

  @override
  String get agendaModeNotes => 'Notes';

  @override
  String get agendaModeShifts => 'Shifts';

  @override
  String get agendaSearchScope =>
      'Searches all your notes and custom holidays, and your shifts from a year ago to a year from now. Dates work too: 15/10 or 15 Oct.';

  @override
  String get agendaSearchClear => 'Clear search';

  @override
  String get agendaEmptyTitle => 'No upcoming notes';

  @override
  String get agendaEmptyMessage =>
      'Notes and custom holidays for the coming days will show up here.';

  @override
  String get agendaNoResultsTitle => 'Nothing found';

  @override
  String agendaNoResultsMessage(String query) {
    return 'No notes or shifts match “$query”.';
  }

  @override
  String agendaHoliday(String name) {
    return 'Public holiday: $name';
  }

  @override
  String agendaTruncated(int count) {
    return 'Showing the first $count results. Type a bit more to narrow it down.';
  }

  @override
  String agendaResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String agendaSemanticsNote(String note) {
    return 'note: $note';
  }

  @override
  String get patternButton => 'Pattern';

  @override
  String get patternTitle => 'Apply pattern';

  @override
  String patternStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get patternStepChoose => 'Choose a pattern';

  @override
  String get patternStepStart => 'When do you start?';

  @override
  String get patternStepEnd => 'Until when?';

  @override
  String get patternNext => 'Next';

  @override
  String get patternBack => 'Back';

  @override
  String get patternApply => 'Apply';

  @override
  String get patternApplied => 'Pattern applied';

  @override
  String get patternApplyFailed => 'Couldn’t apply the pattern';

  @override
  String patternFromDay(String date) {
    return 'From $date';
  }

  @override
  String get patternGroupHealth => 'Healthcare';

  @override
  String get patternGroupPolice => 'Police and Guardia Civil';

  @override
  String get patternGroupFirefighters => 'Firefighters';

  @override
  String get patternGroupIndustry => 'Industry';

  @override
  String get patternGroupSecurity => 'Security';

  @override
  String get patternGroupOther => 'Other';

  @override
  String get patternGroupMine => 'My patterns';

  @override
  String patternGroupTypical(String shift) {
    return 'Starting with $shift';
  }

  @override
  String patternGroupIncluding(String shift) {
    return 'Including $shift';
  }

  @override
  String patternCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get patternCreateOwn => 'Create my own';

  @override
  String get patternCreateOwnHint => 'Build your sequence day by day';

  @override
  String get patternBuilderBack => 'Choose a pattern from the list';

  @override
  String get patternBuilderName => 'Pattern name';

  @override
  String get patternBuilderDefaultName => 'My pattern';

  @override
  String get patternBuilderSequence => 'Your sequence';

  @override
  String get patternBuilderEmpty => 'Tap the shifts below to add days.';

  @override
  String get patternBuilderSameDay => 'Several shifts in one day';

  @override
  String get patternBuilderSameDayHint =>
      'On: each shift you tap is added to the last day of the sequence instead of making a new day.';

  @override
  String get patternBuilderRemoveLast => 'Remove the last one';

  @override
  String get patternBuilderClearCycle => 'Clear the cycle';

  @override
  String patternBuilderAdd(String name) {
    return 'Add $name';
  }

  @override
  String get patternStartLabel => 'Start day';

  @override
  String get dateSheetStartHint => 'The day your current cycle started';

  @override
  String get dateSheetLastMonday => 'Last Monday';

  @override
  String get dateSheetChooseMonth => 'Choose month';

  @override
  String get dateSheetShowDays => 'Show days';

  @override
  String get dateSheetPreviousYear => 'Previous year';

  @override
  String get dateSheetNextYear => 'Next year';

  @override
  String patternSuggestedStart(String weekday) {
    return 'This pattern usually starts on a $weekday.';
  }

  @override
  String get patternWeekdayMonday => 'Monday';

  @override
  String get patternWeekdayTuesday => 'Tuesday';

  @override
  String get patternWeekdayWednesday => 'Wednesday';

  @override
  String get patternWeekdayThursday => 'Thursday';

  @override
  String get patternWeekdayFriday => 'Friday';

  @override
  String get patternWeekdaySaturday => 'Saturday';

  @override
  String get patternWeekdaySunday => 'Sunday';

  @override
  String get patternOffsetTitle =>
      'Which day of the cycle are you on that day?';

  @override
  String patternOffsetHelp(String date) {
    return 'Tap the day of the pattern you’re on on $date.';
  }

  @override
  String get patternStartShiftTitle => 'Which shift are you on that day?';

  @override
  String patternStartShiftHelp(String date) {
    return 'On $date. Pick the shift; if it repeats in the cycle, you’ll choose which one next.';
  }

  @override
  String patternStartOccurrenceTitle(String shift) {
    return '$shift repeats: which day is yours?';
  }

  @override
  String get patternStartOccurrenceHelp =>
      'Count from the first of the days in a row.';

  @override
  String get patternShowCycle => 'Show the full cycle';

  @override
  String get patternHideCycle => 'Hide the full cycle';

  @override
  String patternOccurrenceInRun(int position, int count) {
    return 'Day $position of $count';
  }

  @override
  String patternOccurrenceInRunAfter(int position, int count, String previous) {
    return 'Day $position of $count, after $previous';
  }

  @override
  String patternOccurrenceAfter(String previous) {
    return 'After $previous';
  }

  @override
  String patternOccurrenceRun(int run, String label) {
    return 'Run $run · $label';
  }

  @override
  String patternOffsetThatDay(String shifts) {
    return 'That day you’re on: $shifts';
  }

  @override
  String patternChipDay(int day, String shifts) {
    return 'Day $day: $shifts';
  }

  @override
  String get patternEndNever => 'No end';

  @override
  String get patternEndNeverHint => 'It repeats until you change it.';

  @override
  String get patternEndUntil => 'Until a date';

  @override
  String get patternEndUntilHint =>
      'After that date, what you had before comes back.';

  @override
  String get patternUntilLabel => 'Last day';

  @override
  String get patternOverridesTitle => 'Days you’ve already changed by hand';

  @override
  String get patternOverridesKeep => 'Keep the days I’ve changed by hand';

  @override
  String get patternOverridesKeepHint =>
      'Your changes stay; the pattern fills in the rest.';

  @override
  String get patternOverridesReplace => 'Replace them with the pattern';

  @override
  String get patternOverridesReplaceHint =>
      'Your manual changes on those dates are deleted. Notes stay.';

  @override
  String get patternPreviewTitle => 'How it will look';

  @override
  String get patternPreviewNone => 'Choose a pattern to see how it looks.';

  @override
  String patternPreviewPostNight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Automatic post-night: $count days after a night.',
      one: 'Automatic post-night: 1 day after a night.',
    );
    return '$_temp0';
  }

  @override
  String get patternPickBanner => 'Tap the day the pattern starts';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingChooseTitle => 'How do you want to start your schedule?';

  @override
  String get onboardingChooseHelp =>
      'Pick one. In under a minute your month will be ready, and you can change it whenever you like.';

  @override
  String get onboardingPathImport => 'Import my shifts';

  @override
  String get onboardingPathImportHint =>
      'From your phone calendar, an .ics or CSV file, or an LRHSoft backup.';

  @override
  String get onboardingPathRotation => 'Use a rotation';

  @override
  String get onboardingPathRotationHint =>
      'Pick your cycle (mornings, afternoons, nights, post-night…) or create your own and it fills itself in, month after month.';

  @override
  String get onboardingPathRotationTag => 'If your shifts repeat';

  @override
  String get onboardingPathPaint => 'Paint by hand';

  @override
  String get onboardingPathPaintHint =>
      'Pick a shift and drag across the days. For when every month is different.';

  @override
  String get onboardingChooseLater =>
      'Next we’ll ask your country to mark the public holidays. You can skip it.';

  @override
  String get onboardingRestore => 'Restore a backup';

  @override
  String get onboardingOptional => 'Optional';

  @override
  String onboardingProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingProfessionTitle => 'What do you do?';

  @override
  String get onboardingProfessionHelp =>
      'Only to set the usual hours of your job. You can change it whenever you like.';

  @override
  String get onboardingProfessionNursing =>
      'Nursing, nursing assistants and porters';

  @override
  String get onboardingProfessionNursingHint =>
      'M 08–15, A 15–22, N 22–08 and post-night';

  @override
  String get onboardingProfessionMedicine => 'Medicine (24-hour shifts)';

  @override
  String get onboardingProfessionMedicineHint =>
      'Morning, 24-hour shift and post-call';

  @override
  String get onboardingProfessionPolice => 'Police and Guardia Civil';

  @override
  String get onboardingProfessionPoliceHint => 'M 07–15, A 15–23 and N 23–07';

  @override
  String get onboardingProfessionFirefighters => 'Firefighters';

  @override
  String get onboardingProfessionFirefightersHint =>
      '24-hour shifts and long rest periods';

  @override
  String get onboardingProfessionIndustry => 'Industry';

  @override
  String get onboardingProfessionIndustryHint =>
      'Rotating shifts: M 06–14, A 14–22 and N 22–06';

  @override
  String get onboardingProfessionSecurity => 'Private security';

  @override
  String get onboardingProfessionSecurityHint => '12-hour day and night shifts';

  @override
  String get onboardingProfessionHospitality => 'Hospitality and retail';

  @override
  String get onboardingProfessionHospitalityHint => 'M 08–16 and A 16–00';

  @override
  String get onboardingProfessionOther => 'Other';

  @override
  String get onboardingProfessionOtherHint => 'You start with the usual shifts';

  @override
  String get onboardingProfessionNursingAbroad => 'Nursing and healthcare';

  @override
  String get onboardingProfessionNursingAbroadHint =>
      'M 08–15, A 15–22 and N 22–08';

  @override
  String get onboardingProfessionPoliceAbroad => 'Police';

  @override
  String get onboardingProfessionSecurityAbroad => 'Security';

  @override
  String get onboardingProfessionHospitalityAbroad => 'Hospitality';

  @override
  String get onboardingProfessionIndustryAbroadHint =>
      'Rotating shifts: M 06–14, A 14–22 and N 22–06';

  @override
  String get onboardingProfessionCommerce => 'Retail';

  @override
  String get onboardingProfessionCommerceHint => 'M 09–15 and A 15–21';

  @override
  String get onboardingProfessionTransport => 'Transport';

  @override
  String get onboardingProfessionTransportHint =>
      'M 06–14, A 14–22 and N 22–06';

  @override
  String get onboardingPlaceTitle => 'Where do you work?';

  @override
  String get onboardingPlaceHelp =>
      'So we can mark the public holidays of your region and your town on the calendar.';

  @override
  String get onboardingPlaceHelpAbroad =>
      'So we can mark your country’s public holidays on the calendar.';

  @override
  String get onboardingCountryLabel => 'Country';

  @override
  String get onboardingCountrySheetTitle => 'Your country';

  @override
  String get onboardingRegionLabel => 'Region';

  @override
  String get onboardingRegionPick => 'Choose region';

  @override
  String get onboardingRegionSheetTitle => 'Your region';

  @override
  String get onboardingMunicipalityLabel => 'Town (optional)';

  @override
  String get onboardingMunicipalityPick => 'Search town';

  @override
  String get onboardingMunicipalityNeedsRegion => 'Choose the region first';

  @override
  String get onboardingMunicipalitySheetTitle => 'Your town';

  @override
  String get onboardingMunicipalitySearch => 'Type the name';

  @override
  String get onboardingMunicipalityNone => 'No town has that name';

  @override
  String get onboardingMunicipalityClear => 'Remove town';

  @override
  String get onboardingLocalHolidaysMissing =>
      'You can add your town’s local holidays yourself in two taps.';

  @override
  String onboardingLocalHolidaysMissingYear(String year) {
    return 'Your town’s local holidays for $year aren’t out yet: add them yourself in two taps or wait for an update.';
  }

  @override
  String onboardingCountryNoData(String country) {
    return 'We don’t have the public holidays of $country yet. You can add your own in Settings › Public holidays.';
  }

  @override
  String get onboardingCountryNone =>
      'No public holidays. You can add your own in Settings › Public holidays.';

  @override
  String onboardingCountryIncluded(String country) {
    return 'We’ll mark the official public holidays of $country on your calendar. You can add your own in Settings › Public holidays.';
  }

  @override
  String get onboardingRotationTitle => 'What’s your rotation like?';

  @override
  String get onboardingRotationHelp =>
      'To continue, choose a rotation or create a cycle. Then choose when it starts.';

  @override
  String get onboardingRotationTypical => 'Usual in your job';

  @override
  String get onboardingRotationOthers => 'Other rotations';

  @override
  String get onboardingRotationAll => 'Rotations';

  @override
  String get onboardingOwnCycle => 'Create my own cycle';

  @override
  String get onboardingOwnCycleHint => 'Build your cycle day by day';

  @override
  String get onboardingOwnCycleAnother => 'Create another cycle';

  @override
  String get onboardingOwnCycleNotHere =>
      'Can’t find your rotation? Create your own cycle';

  @override
  String get onboardingOwnCycleAdjust => 'Adjust';

  @override
  String get onboardingOwnCycleTitle => 'Your cycle';

  @override
  String get onboardingOwnCycleUse => 'Use this cycle';

  @override
  String get onboardingOwnCycleHours =>
      'You can change the hours later in Settings › My shifts.';

  @override
  String get onboardingOwnCycleName => 'My cycle';

  @override
  String get onboardingByHand => 'I’ll paint it by hand';

  @override
  String get onboardingByHandHint =>
      'No rotation: you paint the days on the calendar yourself.';

  @override
  String get onboardingStartTitle => 'When do you start?';

  @override
  String get onboardingStartHelp =>
      'Say which day it counts from and where in the cycle you are on that day.';

  @override
  String get onboardingImportTitle => 'Coming from another app?';

  @override
  String get onboardingImportBody =>
      'If you kept your shifts in LRHSoft (Shifter), Supershift or another app, bring them over from its backup, your phone’s calendar or a file. You can also do it later, in Settings.';

  @override
  String get onboardingReadyTitle => 'All set';

  @override
  String get onboardingReadyBody =>
      'Your calendar is ready. You can change all of this whenever you like in Settings.';

  @override
  String onboardingReadyProfession(String name) {
    return 'Job: $name';
  }

  @override
  String onboardingReadyPlace(String place) {
    return 'Public holidays: $place';
  }

  @override
  String onboardingReadyRotation(String name, String date) {
    return 'Rotation: $name, from $date';
  }

  @override
  String onboardingReadyOffset(int day, String shifts) {
    return 'You start on day $day of the cycle ($shifts)';
  }

  @override
  String get onboardingReadyByHand => 'Rotation: you paint it by hand';

  @override
  String get onboardingReadyNoOfficialHolidays =>
      'Public holidays: only the ones you add';

  @override
  String get onboardingReadyNothing =>
      'You didn’t choose anything, so you start with a blank calendar.';

  @override
  String get onboardingReadySaveFailed =>
      'Not everything could be saved. Check your shifts and public holidays in Settings.';

  @override
  String get onboardingOpenCalendar => 'See my calendar';

  @override
  String get onboardingTipTitle => 'Paint your month in no time';

  @override
  String get onboardingTipBody =>
      'Tap Paint, choose a shift and drag across the days. With the Pattern button you repeat a whole rotation in one go.';

  @override
  String get onboardingTipDismiss => 'Got it';

  @override
  String get onboardingTipClose => 'Close the tip';

  @override
  String get paintScrollUp => 'Scroll month up';

  @override
  String get paintScrollDown => 'Scroll month down';

  @override
  String get monthTipPaint => 'Pick a shift and drag.';

  @override
  String get postNightAutoTitle => 'Automatic post-night';

  @override
  String get postNightAutoHelp =>
      'After a night, the next day becomes Post-night if it was empty or off.';

  @override
  String get yearTitle => 'Year view';

  @override
  String get yearOpenTooltip => 'See the year';

  @override
  String get yearPrevious => 'Previous year';

  @override
  String get yearNext => 'Next year';

  @override
  String get yearShare => 'Share as image';

  @override
  String yearShareSubject(int year) {
    return 'My shifts in $year';
  }

  @override
  String get yearShareFailed => 'Couldn’t share the image';

  @override
  String yearImageTitle(int year) {
    return 'My shifts $year';
  }

  @override
  String get yearMonthEmpty => 'no shifts';

  @override
  String get yearLegendTitle => 'Shifts of the year';

  @override
  String get yearLegendEmpty => 'This year has no shifts.';

  @override
  String yearLegendDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get yearLegendHoliday => 'Public holiday';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get summaryOpenTooltip => 'Monthly summary';

  @override
  String get summaryModeMonth => 'Month';

  @override
  String get summaryModeYear => 'Year';

  @override
  String get summaryModeRange => 'Dates…';

  @override
  String get summaryRangeFrom => 'From';

  @override
  String get summaryRangeTo => 'To';

  @override
  String get summaryRangePrevious => 'Previous period';

  @override
  String get summaryRangeNext => 'Next period';

  @override
  String summaryRangeDays(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in total',
      one: '1 day in total',
    );
    return '$_temp0. You can choose up to $max.';
  }

  @override
  String summaryRangeClamped(int max) {
    return 'The maximum is $max days: we’ve moved the end date earlier.';
  }

  @override
  String summaryRangePreviousName(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'the previous $days days',
      one: 'the previous day',
    );
    return '$_temp0';
  }

  @override
  String get summaryRangeEmptyTitle => 'No shifts on these dates';

  @override
  String get summaryRangeEmptyBody =>
      'Choose other dates or paint shifts on the calendar.';

  @override
  String get summaryRangeNoteMidnight =>
      'The hours of a shift that crosses midnight count on the day it starts, even if it’s the last day of the dates.';

  @override
  String get summaryEmptyTitle => 'No shifts this month';

  @override
  String get summaryEmptyBody =>
      'Paint shifts on the calendar and you’ll see the hours and the estimate here.';

  @override
  String get summaryHoursWorked => 'Hours worked';

  @override
  String get summaryHoursPlanned => 'Planned hours';

  @override
  String summaryWorkedToDate(String hours) {
    return '$hours worked up to yesterday';
  }

  @override
  String get summaryShiftsWorked => 'Shifts worked';

  @override
  String summaryShiftsPlannedRest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count planned',
      one: 'and 1 planned',
    );
    return '$_temp0';
  }

  @override
  String get summaryTypesPeriodTotal => 'Period total, planned included';

  @override
  String get summaryNightHours => 'Night hours';

  @override
  String get summaryRestDays => 'Days off';

  @override
  String get summaryAbsences => 'Absences';

  @override
  String get summaryHolidayHours => 'Hours on public holidays';

  @override
  String summaryHolidayDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts on public holidays',
      one: '1 shift on a public holiday',
    );
    return '$_temp0';
  }

  @override
  String get summaryOvertime => 'Overtime';

  @override
  String get summaryEarlyLeave => 'Early leaves';

  @override
  String summaryExtrasPay(String amount) {
    return '$amount in the estimate';
  }

  @override
  String get summaryExtrasNoRate =>
      'There’s overtime or early leave on days without a shift with an hourly rate: it isn’t in the estimate.';

  @override
  String get summaryNoteExtras =>
      'Overtime and early leave: what you log on each day. Overtime adds to and early leave takes from the hours worked (a day never goes below 0 h). Early leave cuts the end of the day’s last shift and overtime goes right after it, so night and holiday hours count them too. They’re valued at the hourly rate of the first shift with a rate that day.';

  @override
  String summaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String summaryShifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts',
      one: '1 shift',
    );
    return '$_temp0';
  }

  @override
  String summaryNightOf(String hours) {
    return '$hours at night';
  }

  @override
  String get summaryNoTimes => 'no times';

  @override
  String get summaryNoRate => 'no rate';

  @override
  String get summaryGroupWork => 'Work shifts';

  @override
  String get summaryGroupRest => 'Rest days';

  @override
  String get summaryEstimateTitle => 'Estimated earnings';

  @override
  String get summaryFixedPluses => 'Allowances';

  @override
  String summaryFixedPlusCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts',
      one: '1 shift',
    );
    return '$_temp0';
  }

  @override
  String get summaryNightPlus => 'Night premium';

  @override
  String get summaryHolidayPlus => 'Holiday premium';

  @override
  String get summaryEstimateNote => 'Estimate, before tax';

  @override
  String get summaryEstimateNone =>
      'Set an hourly rate or a fixed allowance in My shifts to see the estimate.';

  @override
  String summaryEstimateMissing(String types) {
    return 'Excludes hourly pay for $types: no rate.';
  }

  @override
  String get summaryRateAction => 'Set rates in My shifts';

  @override
  String summaryDelta(String delta, String month) {
    return '$delta compared with $month';
  }

  @override
  String summaryDeltaSame(String month) {
    return 'Same hours as in $month';
  }

  @override
  String summaryDeltaNone(String month) {
    return 'No shifts in $month to compare';
  }

  @override
  String get summaryNotesTitle => 'How it’s counted';

  @override
  String get summaryNoteMidnight =>
      'The hours of a shift that crosses midnight count on the day and in the month it starts.';

  @override
  String get summaryNoteNight =>
      'Night hours: from 22:00 to 06:00, unless you set something else in the shift.';

  @override
  String get summaryNoteDst =>
      'These are clock hours: on the night the clocks change, it isn’t adjusted to 7 or 9 hours.';

  @override
  String get summaryNoteNoTimes =>
      'Shifts without times count as a shift, but add no hours.';

  @override
  String get summaryNoteHoliday =>
      'Hours on public holidays: those that fall on a public holiday of your region and town, even if the shift crosses midnight.';

  @override
  String get summaryNoteHolidayHidden =>
      'Hours on public holidays: this line only appears when there are hours on a public holiday of your region and town; if there are none, it is not shown.';

  @override
  String get summaryNoteTense =>
      'Worked: the days before today. Planned: from today on, according to your schedule.';

  @override
  String get summaryNoteGoal =>
      'Goal: a month counts a twelfth of the yearly goal; a year, the monthly goal times 12; a date range, the share of its days. The difference adds up worked and planned hours.';

  @override
  String summaryNoteClosingDay(int day) {
    return 'Pay month: with the closing day on day $day, each month runs from the day after day $day of the month before to day $day (or to the last day, if the month is shorter). Hours, money, the goal and the overtime cap are counted this way.';
  }

  @override
  String get summaryGoalTitle => 'Hours goal';

  @override
  String get summaryGoalAdd => 'Set an hours goal';

  @override
  String get summaryGoalEdit => 'Change goal';

  @override
  String get summaryGoalTarget => 'Goal';

  @override
  String get summaryGoalDone => 'Worked';

  @override
  String get summaryGoalPlanned => 'Planned';

  @override
  String summaryGoalShort(String hours) {
    return '$hours to go';
  }

  @override
  String summaryGoalShortPlanned(String hours) {
    return 'With what’s planned, $hours to go';
  }

  @override
  String summaryGoalOver(String hours) {
    return '$hours over';
  }

  @override
  String summaryGoalOverPlanned(String hours) {
    return 'With what’s planned, $hours over';
  }

  @override
  String get summaryGoalMet => 'Right on the goal';

  @override
  String get summaryGoalMetPlanned => 'With what’s planned, right on the goal';

  @override
  String get summaryGoalPerMonth => 'Monthly goal';

  @override
  String get summaryGoalPerYear => 'Yearly goal';

  @override
  String summaryGoalFromYear(String goal) {
    return '$goal a year, divided by 12';
  }

  @override
  String summaryGoalFromMonth(String goal) {
    return '$goal a month, times 12';
  }

  @override
  String summaryGoalRangeFromYear(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$goal a year, the share of $_temp0';
  }

  @override
  String summaryGoalRangeFromMonth(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$goal a month times 12, the share of $_temp0';
  }

  @override
  String get summaryGoalChoiceYear => 'Per year';

  @override
  String get summaryGoalChoiceMonth => 'Per month';

  @override
  String get summaryGoalHoursYear => 'Hours per year';

  @override
  String get summaryGoalHoursMonth => 'Hours per month';

  @override
  String get summaryGoalHelpYear =>
      'For example, 1,642 h, a common yearly working time in Spain. Check your collective agreement. Each month counts a twelfth.';

  @override
  String get summaryGoalHelpMonth =>
      'For example, 140 h. A year counts it 12 times.';

  @override
  String get summaryGoalUnit => 'h';

  @override
  String summaryGoalInvalid(int max) {
    return 'Enter between 1 and $max hours.';
  }

  @override
  String get summaryGoalRemove => 'Remove goal';

  @override
  String get summaryGoalSaveFailed => 'Couldn’t save the goal.';

  @override
  String get summaryHowTitle => 'How am I doing?';

  @override
  String get summaryHowWorked => 'worked';

  @override
  String get summaryHowWorkedToDate => 'worked up to yesterday';

  @override
  String get summaryHowPlanned => 'planned';

  @override
  String summaryHowPlannedRest(String hours, String date) {
    return 'and $hours planned until $date';
  }

  @override
  String summaryHowBarLabel(String worked, String planned) {
    return '$worked worked, $planned planned';
  }

  @override
  String get summaryBreakdownTitle => 'Breakdown';

  @override
  String get summaryAbsencesNone => 'None';

  @override
  String get summaryEstimateNoPrices => 'No prices';

  @override
  String get summaryYearEmpty => 'This year has no shifts.';

  @override
  String get summaryYearHint => 'Tap a month to see its details.';

  @override
  String get summaryYearHintPlanned =>
      'The «+» separates what is worked (up to yesterday) from what is planned (from today on). Night hours and the estimate count the whole month.';

  @override
  String get summaryYearHeaderMonth => 'Month';

  @override
  String get summaryYearHeaderShifts => 'Shifts';

  @override
  String get summaryYearHeaderHours => 'Hours';

  @override
  String get summaryYearHeaderNight => 'Night';

  @override
  String get summaryYearHeaderEstimate => 'Estimate';

  @override
  String get summaryYearTotal => 'Total';

  @override
  String summaryYearEstimated(String amount) {
    return '$amount estimated';
  }

  @override
  String get summaryYearMonthEmpty => 'No shifts';

  @override
  String get summaryYearRowTitle => 'Hours and estimate';

  @override
  String get summaryYearRowBody => 'Shifts, hours and amounts for each month';

  @override
  String summaryYearMonthSemantics(String month, String shifts, String hours) {
    return '$month: $shifts, $hours';
  }

  @override
  String get shareMonthTooltip => 'Share the month as an image';

  @override
  String shareMonthSubject(String month) {
    return 'My shifts in $month';
  }

  @override
  String get shareMonthFailed => 'Couldn’t share the image';

  @override
  String get shareMonthLegendTitle => 'Shifts of the month';

  @override
  String get shareMonthLegendEmpty => 'This month has no shifts.';

  @override
  String get reportShareTooltip => 'Report as PDF or CSV';

  @override
  String get reportSheetTitle => 'Shift report';

  @override
  String get reportSheetIntro =>
      'A clean PDF to print or send, or a spreadsheet with your shifts.';

  @override
  String get reportFormatPdf => 'PDF to print or send';

  @override
  String get reportFormatCsv => 'CSV for Excel or Sheets';

  @override
  String get reportIncludeTitle => 'What to include';

  @override
  String get reportIncludeNotes => 'Notes of the days';

  @override
  String get reportIncludeEarnings => 'Estimated earnings';

  @override
  String get reportAbsencesTitle => 'Absences';

  @override
  String get reportAbsencesHidden => 'Don’t show them';

  @override
  String get reportAbsencesGeneric => 'Only as “Absence”';

  @override
  String get reportAbsencesDetailed => 'With their name and note';

  @override
  String get reportAbsencesHint =>
      'A medical leave is never shown with its name or note unless you pick “With their name and note”.';

  @override
  String get reportCreate => 'Create and share';

  @override
  String get reportFailed => 'The report could not be created';

  @override
  String reportSubject(String period) {
    return 'Shifts: $period';
  }

  @override
  String get reportUntitled => 'My shifts';

  @override
  String get reportLegendTitle => 'Key';

  @override
  String get reportTotalsTitle => 'Totals';

  @override
  String get reportNotesTitle => 'Notes';

  @override
  String get reportHolidaysTitle => 'Public holidays';

  @override
  String get reportHolidayMark => 'Public holiday';

  @override
  String get reportAbsenceName => 'Absence';

  @override
  String get reportAbsenceCode => 'ABS';

  @override
  String get reportHoursTotal => 'Hours';

  @override
  String get reportHoursDone => 'Worked up to yesterday';

  @override
  String get reportHoursPlannedFrom => 'Planned from today';

  @override
  String get reportFooter => 'Created with Turnly';

  @override
  String reportPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get reportColDate => 'Date';

  @override
  String get reportColDay => 'Day';

  @override
  String get reportColShifts => 'Shift';

  @override
  String get reportColCode => 'Code';

  @override
  String get reportColStart => 'Start';

  @override
  String get reportColEnd => 'End';

  @override
  String get reportColHours => 'Hours';

  @override
  String get reportColNote => 'Note';

  @override
  String get saveFailed => 'Couldn’t save the change';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsOpenTooltip => 'Open settings';

  @override
  String get settingsSectionSchedule => 'My calendar';

  @override
  String get settingsShiftsTitle => 'My shifts';

  @override
  String get settingsShiftsSubtitle => 'Colors, codes and times';

  @override
  String get settingsCalendarsTitle => 'Calendars';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeSystemLight => 'System (light)';

  @override
  String get settingsThemeSystemDark => 'System (dark)';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get appearanceAccentTitle => 'Accent color';

  @override
  String get appearanceAccentIndigo => 'Indigo';

  @override
  String get appearanceAccentBlue => 'Blue';

  @override
  String get appearanceAccentPetrol => 'Teal';

  @override
  String get appearanceAccentRaspberry => 'Raspberry';

  @override
  String get appearanceAccentGraphite => 'Graphite';

  @override
  String get appearanceAccentViolet => 'Violet';

  @override
  String get appearanceAccentPlum => 'Plum';

  @override
  String get appearanceAccentEmerald => 'Emerald';

  @override
  String get appearanceAccentOlive => 'Olive';

  @override
  String get appearanceAccentTerracotta => 'Terracotta';

  @override
  String get appearanceAccentDefault => 'Default';

  @override
  String get appearanceAccentNote =>
      'Changes links, switches, selection and tabs. Your shift colors stay the same.';

  @override
  String get appearancePureBlackTitle => 'Pure black background';

  @override
  String get appearancePureBlackSubtitle =>
      'Pure black behind the screens in the dark theme, made for OLED phones.';

  @override
  String get appearanceCellSizeTitle => 'Shift size in the month';

  @override
  String get appearanceCellSizeNormal => 'Normal';

  @override
  String get appearanceCellSizeLarge => 'Large';

  @override
  String get appearanceCellSizeExtraLarge => 'Extra large';

  @override
  String get appearanceCellSizeNote =>
      'The code and time of each day in the month. If they do not fit a cell, they shrink to fit.';

  @override
  String get appearanceCellSizeSampleCode => 'N';

  @override
  String get settingsWeekStartTitle => 'First day of the week';

  @override
  String get settingsWeekStartMonday => 'Monday';

  @override
  String get settingsWeekStartSunday => 'Sunday';

  @override
  String get settingsWeekNumbersTitle => 'Show week numbers';

  @override
  String get settingsWeekNumbersSubtitle => 'A column on the left of the month';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String settingsLanguageSystem(String language) {
    return 'System ($language)';
  }

  @override
  String get languageNameEs => 'Español';

  @override
  String get languageNameCa => 'Català';

  @override
  String get languageNameGl => 'Galego';

  @override
  String get languageNameEu => 'Euskara';

  @override
  String get languageNameEn => 'English';

  @override
  String get settingsTimeFormatTitle => 'Time format';

  @override
  String settingsTimeFormatAuto(String format) {
    return 'Automatic ($format)';
  }

  @override
  String get settingsTimeFormat24 => '24-hour (22:00)';

  @override
  String get settingsTimeFormat12 => '12-hour (10:00 PM)';

  @override
  String get settingsTimeFormatShort24 => '24-hour';

  @override
  String get settingsTimeFormatShort12 => '12-hour';

  @override
  String get settingsCurrencyTitle => 'Currency';

  @override
  String get settingsCurrencyNote =>
      'Changing the currency does not convert amounts. Check your hourly rates and allowances.';

  @override
  String get settingsCurrencySearchHint => 'Search a currency or code';

  @override
  String get settingsCurrencyCommon => 'Common';

  @override
  String get settingsCurrencyAll => 'All';

  @override
  String get settingsCurrencyNone => 'No currency matches';

  @override
  String get settingsSaveFailed => 'Couldn’t save the setting. Try again.';

  @override
  String get settingsSectionMore => 'Alerts and widget';

  @override
  String get settingsSectionBackup => 'Backups and new phone';

  @override
  String get settingsHolidaysTitle => 'Public holidays';

  @override
  String get settingsAlarmsTitle => 'Alarms';

  @override
  String settingsAlarmsUntil(String date) {
    return 'Alerts until $date';
  }

  @override
  String get settingsBackupTitle => 'Backup';

  @override
  String settingsBackupLast(String when) {
    return 'Last: $when, verified';
  }

  @override
  String get settingsPrivacyTitle => 'Privacy policy';

  @override
  String get settingsPrivacySubtitle => 'Opens in your browser';

  @override
  String get settingsPrivacyOpenFailed =>
      'Couldn’t open the privacy policy. Try again.';

  @override
  String get faqAlarmsQIos =>
      'How do I set up alarms, and what’s the notification permission?';

  @override
  String get faqAlarmsAIos =>
      'In Settings › Alarms, turn on “Alert before each shift”, choose how long before and, if you like, an alert the day before at a set time. In a day’s details you can remove its alarm with “No alarm this day”.\n\nWithout notification permission, Turnly can’t alert you. If the window to allow them doesn’t appear, turn them on in the system settings.';

  @override
  String get faqWidgetAIos =>
      'In Settings › Add widget you’ll see the sizes (small: today and tomorrow; medium: the next 7 days; large: the whole month) and how to place it. Touch and hold the home screen, tap the + at the top and look for Turnly.\n\nThe widget stores your upcoming days. The system decides when to update it and may delay the change of day. If it runs out of data, open Turnly to bring it up to date.';

  @override
  String get faqBackupAIos =>
      'To change devices, open Settings › Backup on your old phone and tap «Save a backup outside Turnly». Take the .turnly file to the new phone, install Turnly and tap «Import file». Review the preview before confirming «Replace what I have». The same file works to move to another iPhone or iPad, and also to or from another phone. You can save it to iCloud Drive from the share sheet.';

  @override
  String get calExportPermissionDeniedBodyIos =>
      'Turn it on in the system settings (Turnly › Calendars) and come back here.';

  @override
  String get backupUiWarningIos =>
      'These backups are kept on this device. If you uninstall the app without another copy, it’s lost. Export a file and save it to iCloud Drive or send it by WhatsApp or email.';

  @override
  String get backupUiExportSubtitleIos =>
      'To save it to iCloud Drive or send it by WhatsApp or email';

  @override
  String get settingsSectionHelp => 'Help';

  @override
  String get settingsHelpTitle => 'Help and contact';

  @override
  String get settingsHelpSubtitle => 'Write to us if something isn’t working';

  @override
  String get settingsHelpBody =>
      'Questions, or something isn’t working? Tell us what’s happening and which version you use.';

  @override
  String get settingsHelpSubtitleSoon => 'We’re setting up the support email';

  @override
  String get settingsHelpBodySoon =>
      'We don’t have a support email yet. In the meantime, check the FAQ and, if something isn’t working, keep the version you use at hand.';

  @override
  String get settingsHelpNoEmail =>
      'The support email will arrive with the store version.';

  @override
  String get settingsHelpCopyEmail => 'Copy email';

  @override
  String get settingsHelpCopyVersion => 'Copy version';

  @override
  String get settingsFaqTitle => 'FAQ';

  @override
  String get settingsFaqSubtitle =>
      'Painting, rotations, alarms, widget and more';

  @override
  String get faqIntro =>
      'Quick answers about how Turnly works. Everything is on this device: no account or connection needed.';

  @override
  String get faqNotFound => 'Can’t find what you’re looking for?';

  @override
  String get faqContact => 'Help and contact';

  @override
  String get faqPaintQ => 'How do I paint the month?';

  @override
  String get faqPaintA =>
      'Tap “Paint” on the calendar, choose a shift at the bottom and tap the days or swipe across them. To empty a day, use “Erase”. Every stroke can be undone and redone with the arrows on the bar. Tap “Done” when you finish.\n\nIf you tap a day while you’re not painting, its details open: there you change the shift, add a note or go back to the pattern. If you touch and hold a day you start selecting several at once: you can set their shift, copy, cut and paste them, or repeat a week.';

  @override
  String get faqPatternQ => 'How do I create and apply a pattern?';

  @override
  String get faqSwapQ => 'How do I record a shift swap?';

  @override
  String get faqSwapA =>
      'In Settings › Swap book, tap «Add swap» and record who you are giving or exchanging a shift with and who owes it. You can leave the return date pending. If you choose the shifts, «Change my schedule too» applies the change when you save. Later you can mark it settled or use «Remove from the schedule» to restore the previous shifts on days that still match the swap.';

  @override
  String get faqAbsenceQ => 'How do I track leave balances?';

  @override
  String get faqAbsenceA =>
      'In Settings › Vacation and leave, add a balance for vacation or personal leave and enter the days allowed. Choose the absence types that count and paint them on your schedule. If you turn on «Count working days only», weekends and holidays in your calendar do not use up your balance. You can adjust the balance and carry days over from the previous year.';

  @override
  String get faqHoursBankQ => 'How do the hours bank and closing day work?';

  @override
  String get faqHoursBankA =>
      'Set your hours goal in the summary to see the hours bank: each month it adds your scheduled hours that count toward the goal, minus your monthly goal. The December balance carries over to January. In Settings › Hours and money › Closing day, choose the last day of your payroll month; leave it blank to use the calendar month.';

  @override
  String get faqPayTemplateQ => 'How do I use an allowance template?';

  @override
  String get faqPayTemplateA =>
      'In Settings › Hours and money › Allowance template, choose your sector and the shift types to apply it to. Check the amounts in your agreement. For each allowance you will see the value already shared by the applicable shift types, or zero if they have no common value. Applying the template fills in the chosen shifts’ allowances for the summary estimate.';

  @override
  String get faqSilenceQ => 'Can I silence my phone during shifts?';

  @override
  String get faqSilenceA =>
      'On Android, go to Settings › Alarms, turn on «Silence the phone on my shifts», allow Do Not Disturb access and choose what can get through. In Settings › My shifts, open a work shift with times and turn on «Turn on Do Not Disturb during this shift». Turnly schedules silence for those times and restores the previous mode afterward if you have not changed it. Without the «Alarms & reminders» permission, Android may delay the change.';

  @override
  String get faqDeviceEventsQ =>
      'How do I see phone calendar appointments alongside my shifts?';

  @override
  String get faqDeviceEventsA =>
      'In Settings › Phone events, allow calendar access and choose the calendars you want to see. In the month view, a dot marks days with appointments. Tap a day to see its appointments alongside your shifts. Turnly only reads them and does not change the events.';

  @override
  String get faqReportQ => 'How do I create a PDF report?';

  @override
  String get faqReportA =>
      'In the summary, tap «Report as PDF or CSV». In the report, choose «Month» or mark the range in «Dates…». Select «PDF to print or send» and which data to include. Tap «Create and share» to generate the file.';

  @override
  String get faqSilenceAIos =>
      'On iPhone and iPad, Turnly cannot turn on Do Not Disturb during a shift. You can set up a Focus mode in the device settings. Check its options there to choose when to turn it on.';

  @override
  String get faqPatternA =>
      'In paint mode, tap “Pattern” and choose a rotation. In “Create my own”, add shift blocks and change how many days each lasts; “Repeat” copies from a block through the last one. The builder supports up to 371 days. Under Industry, “Weeks per shift” lets you choose the order, weeks on each shift and whether weekends are off.\n\nChoose your start date and tap the cycle day you are on in the strip. Whole months below show a complete cycle. In the last step, choose when it ends and whether to keep or replace manual changes; the preview updates.\n\n“Edit” opens a copy of any pattern: “Save as new pattern” preserves the original and its rotations. You can remove a custom pattern if no rotation uses it. To end or remove a rotation, go to Settings › My rotations.';

  @override
  String get faqDoubleQ => 'How do I work a double shift?';

  @override
  String get faqDoubleA =>
      'A double is working two shifts on the same day. Tap the day and, in its details, use “Add a second shift”. If you’re painting, choose the “Add another shift” mode and tap the days. With several days selected, “Double with…” adds the shift to all of them.\n\nA day can have as many shifts as you need, and each one adds its own hours.';

  @override
  String get faqPostNightQ => 'What’s the automatic post-night?';

  @override
  String get faqPostNightA =>
      'It’s the rest on the day after a night. If you turn it on in Settings › Automatic post-night, when you paint or apply a night, the next day becomes Post-night if it was empty or off. Days that already had another shift aren’t touched. It’s off by default.';

  @override
  String get faqNotesQ => 'How do I use notes and the agenda?';

  @override
  String get faqNotesA =>
      'Tap a day and write in the note field; days with notes are marked on the calendar. Open the agenda at the top of the calendar: “Notes” lists your notes and custom holidays; “Shifts” shows upcoming shifts.\n\nSearch by text, regardless of case or accents, or by date: for example, 15/10 or Oct 15. Search covers all your notes and custom holidays, and shifts from one year ago to one year ahead.';

  @override
  String get faqAlarmsQ =>
      'How do I set up alarms, and what’s the exact alarms permission?';

  @override
  String get faqAlarmsA =>
      'In Settings › Alarms, turn on “Alert before each shift”, choose how long before and, if you like, an alert the day before at a set time. In a day’s details you can remove its alarm with “No alarm this day”.\n\nOn Android you need notifications and the “Alarms & reminders” permission in the system settings: without it, Android may delay the alert by a few minutes. The alarms screen tells you what’s missing and takes you to the settings. If your phone saves battery aggressively, set Turnly to unrestricted so it doesn’t stop the alerts.';

  @override
  String get faqHolidaysQ => 'How do I add a local holiday?';

  @override
  String get faqHolidaysA =>
      'In Settings › Holidays, choose your region and town to see the holidays that apply to you. If a local holiday is missing, tap that day on the calendar and turn on “Custom holiday”: give it a name and it counts as a holiday from then on.\n\nYou can also bring in holidays from your phone calendar in Settings › Holidays. Choose calendars and dates and review the preview: only all-day events are read, holidays you already have are skipped, and you can undo. Calendar events are never changed.';

  @override
  String get faqWidgetQ =>
      'How do I add the widget, and why does it change by itself?';

  @override
  String get faqWidgetA =>
      'In Settings › Add widget you’ll see the sizes (small: today and tomorrow; medium: the next 7 days; large: the whole month) and how to place it. On Android, touch and hold an empty area of the home screen, choose Widgets and look for Turnly.\n\nThe widget always shows today: it moves to the next day at midnight even if you don’t open the app, because it keeps your upcoming days stored. If you go a long time without opening Turnly, it runs out of data and asks you to open the app to catch up.';

  @override
  String get faqBackupQ => 'How do I back up and change devices?';

  @override
  String get faqBackupA =>
      'To change devices, open Settings › Backup on your old phone and tap «Save a backup outside Turnly». Take the .turnly file to the new phone, install Turnly and tap «Import file». Review the preview before confirming «Replace what I have». The same file works between two Android phones, two iPhones, and across the two systems. If you already have a recent backup in the automatic backup folder in Drive, you can import that file.';

  @override
  String get faqImportQ =>
      'Can I import my shifts or export them to the calendar?';

  @override
  String get faqImportA =>
      'Yes. In Settings › Import shifts, you can bring in an LRHSoft «.Shifter» backup, shifts from your phone calendar, an .ics file or a CSV. In LRHSoft, create a backup in Menu › Backup › Local backup, then choose the file from Documents › ShifterBackups. Check the dates, shift types and preview before importing.\n\n“Export to phone calendar” copies your shifts once to a phone calendar. Exporting again does not duplicate them: only events created by Turnly are changed.';

  @override
  String get faqCalendarsQ => 'Can I keep several calendars and compare them?';

  @override
  String get faqCalendarsA =>
      'Yes. In Settings › Calendars you create one for your partner, a second job or a child: each one has its own rotations and days, and the shift types are shared. With two or more, the calendar name above the month lets you switch between them. The widget and the alarms follow the calendar marked “Widget and alarms”.\n\nTo see when you’re both off, tap “Compare calendars” on that same sheet: you choose two and see their shifts together and the days off you share in the month.';

  @override
  String get faqSummaryQ => 'How are hours and earnings calculated?';

  @override
  String get faqSummaryA =>
      'The summary icon on the calendar shows the shifts, hours, night hours and public holiday hours of the month, a whole year or the dates you choose in “Dates…” (up to 366 days). A shift counts on the day it starts, even if it crosses midnight.\n\nTo see amounts, set each shift type’s hourly rate and, if you have one, fixed allowance in Settings › My shifts. The estimate includes those fixed allowances, before tax, in the currency you pick in Settings › Appearance. It also adds the night and public holiday premiums per hour you set on each shift; the withholding only changes the net. In Settings › Hours and money you have allowance templates by sector, the closing day of your pay month and an overtime cap.\n\n“Shift allowance” is added once for each worked shift of that type, including split shifts; it does not depend on the hours. Rest days and absences do not add it.';

  @override
  String get settingsVersionCopied => 'Version copied';

  @override
  String get settingsEmailCopied => 'Email copied';

  @override
  String get settingsRateTitle => 'Rate Turnly';

  @override
  String get settingsRateSubtitle => 'A review helps others find it';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String settingsAboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsAboutVersionDev => 'Development version';

  @override
  String get settingsAboutTagline =>
      'Turnly works offline and without an account: your shifts stay on your phone.';

  @override
  String get settingsAboutLicenses => 'Open source licenses';

  @override
  String calendarWeekNumberSemantics(int number) {
    return 'Week $number';
  }

  @override
  String get importSectionTitle => 'Import and export';

  @override
  String get importRowTitle => 'Import shifts';

  @override
  String get importRowSubtitle => 'LRHSoft backup, phone calendar, .ics or CSV';

  @override
  String get calExportRowTitle => 'Export shifts';

  @override
  String get calExportRowSubtitle => 'To the phone calendar, no duplicates';

  @override
  String get importTitle => 'Import shifts';

  @override
  String importStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get importNext => 'Next';

  @override
  String get importReading => 'Reading…';

  @override
  String get importSourceTitle => 'Where are your shifts coming from?';

  @override
  String get importSourceHelp =>
      'Turnly reads the events right here, on your phone, and doesn’t send them anywhere. You decide what gets imported.';

  @override
  String get importSourceDevice => 'Phone calendar';

  @override
  String get importSourceDeviceHelp =>
      'Google, iCloud, Outlook… whatever you have in your calendar app.';

  @override
  String get importSourceIcs => '.ics file';

  @override
  String get importSourceIcsHelp =>
      'An exported calendar, with one shift per event.';

  @override
  String get importSourceCsv => 'CSV file';

  @override
  String get importSourceCsvHelp =>
      'A sheet with a date and a shift on each row.';

  @override
  String get importSourceLrhsoft => 'LRHSoft backup (Work Shift Calendar)';

  @override
  String get importSourceLrhsoftHelp =>
      'The .Shifter file from your local backup';

  @override
  String get importFileLrhsoft => 'LRHSoft backup';

  @override
  String get importHowToTitle => 'Coming from LRHSoft or Supershift?';

  @override
  String get importHowToBody =>
      'LRHSoft or Shifter: in the app, Menu › Calendar backup › Local backup. Then choose that .Shifter file here: it is in your phone’s storage, under Documents › ShifterBackups.\nSupershift: export your shifts to your phone’s calendar and choose “Phone calendar”.';

  @override
  String get calExportPermissionTitle => 'Calendar permission needed';

  @override
  String get calExportPermissionReadBody =>
      'To import, Turnly needs to read the events in your calendars. It only does so now, while you import, and doesn’t keep anything outside your phone.';

  @override
  String get calExportPermissionWriteBody =>
      'To add your shifts, Turnly needs access to your calendars. It only adds or changes its own events, and only when you export or while “Keep up to date” is on. If the calendar you choose syncs with an account (Google, iCloud...), that account will also get the shifts.';

  @override
  String get calExportPermissionAgainBody =>
      'You haven’t granted permission. Without it we can’t use your calendars, but you can allow it now. If you decline again, you’ll have to turn it on in the system settings.';

  @override
  String get calExportPermissionAllow => 'Allow access';

  @override
  String get calExportPermissionDeniedTitle => 'Calendar access is turned off';

  @override
  String get calExportPermissionDeniedBody =>
      'Turn it on in the system settings (Permissions › Calendar) and come back here.';

  @override
  String get calExportPermissionSettings => 'Open settings';

  @override
  String get calExportPermissionRecheck => 'Check again';

  @override
  String get calExportPermissionRestrictedTitle =>
      'This phone doesn’t allow using the calendar';

  @override
  String get calExportPermissionRestrictedBody =>
      'It may be parental controls or a work profile. If you’re importing, try an .ics file.';

  @override
  String get calExportPermissionWriteOnlyBody =>
      'The system only gave permission to add events. Turnly needs full access to read calendars or to replace the events of an earlier export.';

  @override
  String get importCalendarsTitle => 'Choose the calendars';

  @override
  String get importCalendarsHelp =>
      'Mark where your shifts come from. The others aren’t touched.';

  @override
  String get importCalendarsEmpty => 'There are no calendars on this phone.';

  @override
  String get importCalendarsNoAccount => 'No account';

  @override
  String get importCalendarsReadOnly => 'Read-only';

  @override
  String importCalendarSemantics(String name, String account) {
    return '$name, $account';
  }

  @override
  String get importRangeTitle => 'Which dates?';

  @override
  String get importRangeHelp => 'Only events on these days are looked at.';

  @override
  String get importRangeFrom => 'From';

  @override
  String get importRangeTo => 'To';

  @override
  String get importRangeDefault => 'Last 12 months and next 6';

  @override
  String get importRangeInvalid =>
      'The end date can’t be before the start date.';

  @override
  String get importRangeClamped =>
      'The maximum is 5 years: the start has been cut.';

  @override
  String importRangeFile(String name) {
    return 'File: $name';
  }

  @override
  String importRangeFileEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The file has $count events.',
      one: 'The file has 1 event.',
    );
    return '$_temp0';
  }

  @override
  String importRangeFileSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events don’t have a valid date and won’t be read.',
      one: '1 event doesn’t have a valid date and won’t be read.',
    );
    return '$_temp0';
  }

  @override
  String importRangeFileRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count events have a repeat we don’t understand and count only once.',
      one: '1 event has a repeat we don’t understand and counts only once.',
    );
    return '$_temp0';
  }

  @override
  String get importColumnsTitle => 'What’s in each column?';

  @override
  String get importColumnsHelp =>
      'Look at the first rows and confirm which one is the date and which one the shift.';

  @override
  String get importColumnsHeader => 'The first row has the headings';

  @override
  String get importColumnDate => 'Date';

  @override
  String get importColumnTitle => 'Shift or code';

  @override
  String get importColumnStart => 'Start time (optional)';

  @override
  String get importColumnEnd => 'End time (optional)';

  @override
  String get importColumnNone => 'None';

  @override
  String importColumnNumber(int number) {
    return 'Column $number';
  }

  @override
  String importColumnNamed(int number, String name) {
    return '$number: $name';
  }

  @override
  String get importColumnsScrollHint =>
      'Swipe sideways to see all the columns.';

  @override
  String get importColumnsPreview => 'First rows';

  @override
  String get importMappingTitle => 'Which shift does each title match?';

  @override
  String get importMappingHelp =>
      'We group the events by title and hours. Choose one of your shifts, create a new one or ignore them.';

  @override
  String importMappingSummary(int days, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups titles',
      one: '1 title',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String importMappingTruncated(String limit) {
    return 'There are more than $limit events: only the first ones have been read. Shorten the dates to see the rest.';
  }

  @override
  String importMappingSkippedRows(int count, int line) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rows were skipped because they have no valid date or shift (for example, line $line).',
      one:
          '1 row was skipped because it has no valid date or shift (for example, line $line).',
    );
    return '$_temp0';
  }

  @override
  String get importMappingNothing => 'Choose at least one title to import.';

  @override
  String importGroupDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get importGroupAllDay => 'All day';

  @override
  String get importGroupOtherHours => 'Same title, different hours';

  @override
  String importGroupTypeHours(String name, String hours) {
    return 'These days will use the hours of your “$name” shift ($hours).';
  }

  @override
  String importGroupSomeDays(String name) {
    return 'On some of these days your “$name” shift has other hours: the shift’s hours will be used.';
  }

  @override
  String importGroupHoursDropped(String name) {
    return 'Your “$name” shift has no hours: these days will be saved without a time.';
  }

  @override
  String importGroupExamples(String dates) {
    return 'e.g. $dates';
  }

  @override
  String get importGroupUntitled => 'Untitled';

  @override
  String get importMapIgnore => 'Ignore';

  @override
  String get importMapCreate => 'Create new type';

  @override
  String get importMapChoose => 'Choose shift';

  @override
  String get importMapSuggested => 'Suggested';

  @override
  String importMapNew(String name) {
    return 'New: $name';
  }

  @override
  String importMapPickTitle(String title) {
    return 'Which shift is “$title”?';
  }

  @override
  String importMapSemantics(String title, String choice) {
    return '$title: $choice';
  }

  @override
  String get importNewTypeTitle => 'New shift type';

  @override
  String get importNewTypeUse => 'Use this type';

  @override
  String get importPreviewTitle => 'How it will look';

  @override
  String get importPreviewHelp =>
      'Check the months. Nothing is saved until you tap Import.';

  @override
  String importPreviewTarget(String name) {
    return 'Importing into “$name”.';
  }

  @override
  String importPreviewDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days will be written.',
      one: '1 day will be written.',
    );
    return '$_temp0';
  }

  @override
  String importPreviewUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days were already the same.',
      one: '1 day was already the same.',
    );
    return '$_temp0';
  }

  @override
  String importPreviewNewTypes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new shift types will be created.',
      one: '1 new shift type will be created.',
    );
    return '$_temp0';
  }

  @override
  String get importPreviewEmpty => 'With these choices, no day changes.';

  @override
  String importPreviewMoreMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'And $count more months not shown.',
      one: 'And 1 more month not shown.',
    );
    return '$_temp0';
  }

  @override
  String importConflictsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days already have a shift',
      one: '1 day already has a shift',
    );
    return '$_temp0';
  }

  @override
  String get importConflictsHelp => 'What should we do with them?';

  @override
  String get importConflictReplace => 'Replace';

  @override
  String get importConflictKeep => 'Keep mine';

  @override
  String importConflictsExamples(String dates) {
    return 'For example: $dates';
  }

  @override
  String importApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count days',
      one: 'Import 1 day',
    );
    return '$_temp0';
  }

  @override
  String importApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days imported.',
      one: '1 day imported.',
    );
    return '$_temp0';
  }

  @override
  String importAppliedWithTypes(int days, int types) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days imported',
      one: '1 day imported',
    );
    String _temp1 = intl.Intl.pluralLogic(
      types,
      locale: localeName,
      other: '$types new shift types',
      one: '1 new shift type',
    );
    return '$_temp0 and $_temp1.';
  }

  @override
  String get importUndoDone => 'The import has been undone.';

  @override
  String importUndoKeptTypes(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The types “$names” stay: something uses them.',
      one: 'The type “$names” stays: something uses it.',
    );
    return '$_temp0';
  }

  @override
  String get importApplyFailed => 'Couldn’t import. Try again.';

  @override
  String get importProblemPermissionDenied =>
      'Without the permission we can’t read your calendars.';

  @override
  String get importProblemPermissionRestricted =>
      'This phone doesn’t let Turnly use the calendar. Try a file.';

  @override
  String get importProblemCalendarUnavailable =>
      'This phone has no calendars available.';

  @override
  String get importProblemReadFailed => 'Couldn’t read the events. Try again.';

  @override
  String get importProblemFileTooLarge =>
      'The file is larger than 5 MB. When you export it, choose fewer dates.';

  @override
  String get importProblemFileUnreadable =>
      'We couldn’t open that file. We accept .csv, .ics and the .Shifter backup from LRHSoft.';

  @override
  String get importProblemNotCalendar =>
      'That file doesn’t look like an .ics calendar.';

  @override
  String get importProblemNotCsv =>
      'We couldn’t find a date column in that CSV.';

  @override
  String get importProblemNoEvents => 'There are no events on those dates.';

  @override
  String get importProblemTooComplex =>
      'That file is too large or complex and takes too long. When you export it, choose fewer dates.';

  @override
  String get importProblemUnknown =>
      'Something went wrong reading the file. Try another one.';

  @override
  String get importProblemNotLrhsoft =>
      'That file doesn’t look like an LRHSoft backup (.Shifter). Try making another local backup.';

  @override
  String importRangeLrhsoftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The backup has $count days.',
      one: 'The backup has 1 day.',
    );
    return '$_temp0';
  }

  @override
  String importMappingInvalidRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invalid rows ignored.',
      one: '1 invalid row ignored.',
    );
    return '$_temp0';
  }

  @override
  String get importLrhsoftNotImported =>
      'Alarms, drawings, photos and overtime aren’t brought over.';

  @override
  String importNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String importApplyNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count notes',
      one: 'Import 1 note',
    );
    return '$_temp0';
  }

  @override
  String importAppliedNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes imported.',
      one: '1 note imported.',
    );
    return '$_temp0';
  }

  @override
  String importPreviewNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes will be added.',
      one: '1 note will be added.',
    );
    return '$_temp0';
  }

  @override
  String get calExportTitle => 'Export shifts';

  @override
  String get calExportHelp =>
      'Adds your shifts as events to a calendar on your phone, once. If you do it again, Turnly replaces its earlier events on those dates instead of duplicating them.';

  @override
  String calExportSource(String name) {
    return 'Exporting the shifts of “$name”.';
  }

  @override
  String get calExportCalendarLabel => 'Calendar';

  @override
  String get calExportNewCalendar => 'Create the “Turnly” calendar';

  @override
  String get calExportNewCalendarHelp =>
      'That way you can hide it or delete it entirely whenever you like.';

  @override
  String get calExportRangeLabel => 'Dates';

  @override
  String get calExportFrom => 'From';

  @override
  String get calExportTo => 'To';

  @override
  String get calExportIncludeRest => 'Include days off';

  @override
  String get calExportIncludeRestHelp =>
      'Off and Post-night are added too, as all-day events.';

  @override
  String get calExportIncludeAbsences => 'Include absences';

  @override
  String get calExportIncludeAbsencesHelp =>
      'Vacation, sick leave and other absences. They’d be added to that calendar and to the account it syncs with.';

  @override
  String calExportSynced(String account) {
    return 'This calendar syncs with $account: your shifts will show up there.';
  }

  @override
  String get calExportSyncedUnnamed =>
      'This calendar syncs with an account: your shifts will show up there.';

  @override
  String calExportPlanAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events will be added.',
      one: '1 event will be added.',
    );
    return '$_temp0';
  }

  @override
  String calExportPlanReplace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events from an earlier export will be replaced.',
      one: '1 event from an earlier export will be replaced.',
    );
    return '$_temp0';
  }

  @override
  String calExportPlanRemove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events from an earlier export will be removed.',
      one: '1 event from an earlier export will be removed.',
    );
    return '$_temp0';
  }

  @override
  String calExportPlanSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events are already up to date.',
      one: '1 event is already up to date.',
    );
    return '$_temp0';
  }

  @override
  String get calExportPlanNothing =>
      'Everything is up to date: nothing to change.';

  @override
  String get calExportPlanNone => 'There are no shifts on those dates.';

  @override
  String get calExportButton => 'Export';

  @override
  String calExportRunning(int done, int total) {
    return 'Exporting… $done of $total';
  }

  @override
  String get calExportDoneTitle => 'Export done';

  @override
  String get calExportDoneCalendar => 'The “Turnly” calendar has been created.';

  @override
  String calExportDoneCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events added',
      one: '1 event added',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count earlier events replaced',
      one: '1 earlier event replaced',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events removed',
      one: '1 event removed',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events were already up to date',
      one: '1 event was already up to date',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count events couldn’t be written. Export again to complete them.',
      one: '1 event couldn’t be written. Export again to complete it.',
    );
    return '$_temp0';
  }

  @override
  String get calExportProblemPermission =>
      'Without the permission we can’t write to your calendar.';

  @override
  String get calExportProblemUnavailable =>
      'This phone has no calendars available.';

  @override
  String get calExportProblemFailed => 'Couldn’t export. Try again.';

  @override
  String get calExportRangeClamped =>
      'The maximum is one year: the end has been cut.';

  @override
  String get calSyncTitle => 'Keep up to date';

  @override
  String get calSyncHelp =>
      'Turnly updates those events on its own, whenever your schedule changes and when you open the app: from a week ago to the next three months. It only touches the events it created. If you turn it off, the ones already there stay.';

  @override
  String calSyncLast(String when) {
    return 'Last updated: $when';
  }

  @override
  String calSyncFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count events couldn’t be updated. They will be tried again at the next update.',
      one: '1 event couldn’t be updated. It will be tried again at the next update.',
    );
    return '$_temp0';
  }

  @override
  String get calSyncLocked =>
      'To pick another calendar, turn off “Keep up to date” first.';

  @override
  String calSyncSource(String name) {
    return 'The calendar being kept up to date is “$name”. What you choose here does not change it.';
  }

  @override
  String get calSyncRunning => 'Updating the calendar…';

  @override
  String get calSyncNoticePermission =>
      '“Keep up to date” has been turned off: Turnly no longer has permission to use your calendar.';

  @override
  String get calSyncNoticeCalendarGone =>
      '“Keep up to date” has been turned off: the phone calendar is gone or has been renamed.';

  @override
  String get calSyncNoticeSourceGone =>
      '“Keep up to date” has been turned off: the Turnly calendar that was being exported no longer exists.';

  @override
  String get calSyncNoticeDismiss => 'Got it';

  @override
  String get calExportIcsTitle => 'Save as an .ics file';

  @override
  String get calExportIcsHelp =>
      'A file Google Calendar, Outlook and Apple Calendar open, to send or save wherever you like. No permission needed.';

  @override
  String calExportIcsRange(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get calExportIcsButton => 'Save .ics file';

  @override
  String get calExportIcsRunning => 'Preparing the file…';

  @override
  String get calExportIcsFailed => 'The file couldn’t be created. Try again.';

  @override
  String get shareLinkRowTitle => 'Share by link';

  @override
  String get shareLinkRowSubtitle =>
      'Your family sees your shifts in their calendar';

  @override
  String get shareLinkRowPublished => 'Link published';

  @override
  String get shareLinkTitle => 'Share by link';

  @override
  String get shareLinkIntro =>
      'Publish a read-only link: anyone who has it sees your shifts in their calendar (Google, Apple, Outlook) without installing anything. It updates by itself when you change your schedule.';

  @override
  String get shareLinkUnavailableTitle => 'Not available yet';

  @override
  String get shareLinkUnavailableBody =>
      'This version can’t publish links yet. Meanwhile, you can save your shifts as an .ics file in Export shifts.';

  @override
  String get shareLinkCalendarLabel => 'Calendar';

  @override
  String get shareLinkOptionsLabel => 'What is shared';

  @override
  String get shareLinkIncludeRest => 'Include days off';

  @override
  String get shareLinkIncludeRestHelp =>
      'Off and Post-night, as all-day events.';

  @override
  String get shareLinkIncludeAbsences => 'Show absences as “Absence”';

  @override
  String get shareLinkIncludeAbsencesHelp =>
      'Without the reason: nobody can tell sick leave from vacation or a personal day.';

  @override
  String get shareLinkPrivacyTitle => 'What goes out and what doesn’t';

  @override
  String get shareLinkPrivacyBody =>
      'The name, code and times of each shift go out, and the calendar’s name. Your notes, sick leave and the reason for any absence never do. Anyone with the link can see your shifts: only give it to people you choose, and revoke it whenever you want.';

  @override
  String get shareLinkPublishButton => 'Publish link';

  @override
  String get shareLinkPublishConfirmTitle => 'Publish your shifts?';

  @override
  String get shareLinkPublishConfirmBody =>
      'Your shifts will be uploaded to the Turnly server so the link works. It’s the only thing the app sends off your phone. They’re deleted when you revoke the link or after six months without updates.';

  @override
  String get shareLinkPublishConfirm => 'Publish';

  @override
  String get shareLinkQrLabel => 'QR code with the link to your shifts';

  @override
  String get shareLinkLinkLabel => 'Link';

  @override
  String get shareLinkCopy => 'Copy';

  @override
  String get shareLinkCopied => 'Link copied';

  @override
  String get shareLinkShare => 'Share';

  @override
  String shareLinkShareText(String url) {
    return 'My shifts in Turnly. Add them to your calendar with this link: $url';
  }

  @override
  String shareLinkLastPublished(String date) {
    return 'Last published: $date';
  }

  @override
  String get shareLinkPublishing => 'Publishing…';

  @override
  String get shareLinkWaiting => 'It will update in a moment.';

  @override
  String get shareLinkNotPublished => 'It couldn’t be published yet.';

  @override
  String get shareLinkRefresh => 'Update now';

  @override
  String shareLinkSharedCalendar(String name) {
    return 'Sharing the shifts of “$name”.';
  }

  @override
  String get shareLinkCalendarMissing =>
      'The calendar you were sharing is gone. Choose another one to keep the link up to date.';

  @override
  String get shareLinkHowTitle => 'How to subscribe';

  @override
  String get shareLinkHowBody =>
      'In Google Calendar: Other calendars › From URL, and paste the link. On iPhone: open the link, or go to Settings › Calendar › Accounts › Add Account › Other › Add Subscribed Calendar. Each calendar decides how often it checks for changes: it can take a few hours.';

  @override
  String get shareLinkRevoke => 'Revoke link';

  @override
  String get shareLinkRevokeConfirmTitle => 'Revoke the link?';

  @override
  String get shareLinkRevokeConfirmBody =>
      'It’s deleted from the server and stops working for everyone. If you publish again, a new link is created.';

  @override
  String get shareLinkRevokeConfirm => 'Revoke';

  @override
  String get shareLinkRevoking => 'Revoking…';

  @override
  String get shareLinkRevokePending =>
      'Revoking is pending: it will retry by itself in a moment. Nothing is published meanwhile.';

  @override
  String get shareLinkProblemNetwork =>
      'No connection to the server. It will try again later.';

  @override
  String get shareLinkProblemRateLimited =>
      'Too many updates in a row. It will try again in a moment.';

  @override
  String get shareLinkProblemTooLarge =>
      'The schedule is too large to publish.';

  @override
  String get shareLinkProblemRejected =>
      'The server didn’t accept the link. Revoke it and publish a new one.';

  @override
  String get shareLinkProblemRevoked =>
      'This link was revoked and no longer works. Publish a new one if you want to share your shifts again.';

  @override
  String get shareLinkProblemServer => 'It couldn’t be completed. Try again.';

  @override
  String get shareLinkAbsence => 'Absence';

  @override
  String get onboardingImportButton => 'Import now';

  @override
  String get onboardingImportLrhsoftButton => 'Import LRHSoft backup';

  @override
  String get backupUiRowSubtitle => 'Automatic, export and import';

  @override
  String get backupUiStatusNoneTitle => 'There’s no backup yet';

  @override
  String get backupUiStatusNoneBody =>
      'Make one now: it takes a second. Until you have one, if you lose this device or uninstall the app, your schedule is lost.';

  @override
  String get backupUiStatusLast => 'Last backup';

  @override
  String get backupUiStatusWhere => 'On this device';

  @override
  String get backupUiStatusVerified => 'Verified: it can be restored in full';

  @override
  String get backupUiStatusRunning => 'Saving the backup…';

  @override
  String get backupUiStatusPending =>
      'There are new changes: the backup will run in a few seconds.';

  @override
  String backupUiStatusPendingAt(String time) {
    return 'There are new changes: the next backup will be made around $time. If you don’t want to wait, tap “Back up now”.';
  }

  @override
  String get backupUiStatusPendingLater =>
      'There are new changes: the next backup will be made in a few minutes. If you don’t want to wait, tap “Back up now”.';

  @override
  String get backupUiStatusFailedTitle => 'The last automatic backup failed';

  @override
  String backupUiStatusFailedWithGood(String when, String good) {
    return 'We tried $when and it couldn’t be saved. Your last good backup is from $good.';
  }

  @override
  String backupUiStatusFailedNoGood(String when) {
    return 'We tried $when and it couldn’t be saved. You don’t have a good backup yet.';
  }

  @override
  String get backupUiFailDiskFull => 'The device has no free space.';

  @override
  String get backupUiFailGeneric => 'The backup file couldn’t be written.';

  @override
  String get backupUiRetry => 'Try again';

  @override
  String get backupUiSystemOn => 'Android system backup: on';

  @override
  String get backupUiSystemOff =>
      'Android system backup: off. Turn it on in the Android settings to have another copy.';

  @override
  String get backupUiSystemUnknown =>
      'Android system backup: we can’t check it from the app. Make sure it’s on in the Android settings.';

  @override
  String get backupUiWarning =>
      'These backups are kept on this device. If you uninstall the app without another copy, it’s lost. Export a file and save it to Drive or send it by WhatsApp or email.';

  @override
  String get backupUiBackupNow => 'Back up now';

  @override
  String get backupUiBackupDone => 'Backup done';

  @override
  String get backupUiBackupFailed =>
      'Couldn’t make the backup. Your data is as it was.';

  @override
  String backupWarnRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The backup we made beforehand doesn’t include $count attachments: their files were missing or couldn’t be read.',
      one: 'The backup we made beforehand doesn’t include 1 attachment: its file was missing or couldn’t be read.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnCopySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Backup done, but without $count attachments: their files are missing or can’t be read.',
      one: 'Backup done, but without 1 attachment: its file is missing or can’t be read.',
    );
    return '$_temp0';
  }

  @override
  String get backupUiAutoTitle => 'Automatic backups';

  @override
  String get backupUiAutoOn =>
      'After you change something, without you noticing. We keep the last 7 and one per day for 30 days.';

  @override
  String get backupUiAutoOff =>
      'Off: a backup is only made when you ask for it.';

  @override
  String get autoBackupFolderTitle => 'Automatic backup to a folder';

  @override
  String get autoBackupFolderIntro =>
      'One backup a day in the folder you choose. If you pick one in Drive, Dropbox or OneDrive, you keep it even if you lose your device; not all of them show up in the picker. We keep the last 10.';

  @override
  String get autoBackupFolderPrivacy =>
      'The backup holds your whole schedule, absences and sick leave included, and is saved wherever that folder lives (for example, your cloud). No Turnly account needed.';

  @override
  String get autoBackupFolderChoose => 'Choose folder';

  @override
  String get autoBackupFolderChooseSubtitle => 'Opens the system folder picker';

  @override
  String get autoBackupFolderFolder => 'Folder';

  @override
  String get autoBackupFolderUnnamed => 'Chosen folder';

  @override
  String get autoBackupFolderChange => 'Tap to choose another';

  @override
  String autoBackupFolderLast(String when) {
    return 'Last backup in the folder: $when';
  }

  @override
  String get autoBackupFolderNone => 'There’s no backup in the folder yet.';

  @override
  String get autoBackupFolderSchedule =>
      'Backs up once a day and, while the app is open, after your changes (at most every 6 hours).';

  @override
  String get autoBackupFolderCopyNow => 'Back up to the folder now';

  @override
  String get autoBackupFolderCopyDone => 'Backup saved to the folder';

  @override
  String get autoBackupFolderVerify => 'Test the folder backup';

  @override
  String get autoBackupFolderVerifySubtitle =>
      'Checks that the latest backup in the folder can be fully recovered';

  @override
  String get autoBackupFolderStop => 'Stop backing up to this folder';

  @override
  String get autoBackupFolderStopSubtitle =>
      'Backups already in the folder are not deleted';

  @override
  String get autoBackupFolderStopped => 'No more backups to that folder';

  @override
  String get autoBackupFolderFailedTitle => 'The folder backup isn’t working';

  @override
  String autoBackupFolderFailedWhen(String when) {
    return 'Last attempt: $when.';
  }

  @override
  String get autoBackupFolderErrRevoked =>
      'Turnly no longer has permission to use that folder. Choose it again.';

  @override
  String get autoBackupFolderErrMissing =>
      'We can’t find the folder: it may have been deleted or moved. Choose another.';

  @override
  String get autoBackupFolderErrUnwritable =>
      'That folder doesn’t allow saving files. Choose another.';

  @override
  String get autoBackupFolderErrNoSpace =>
      'There’s no space where the folder lives (your device or your cloud). Free up space and try again.';

  @override
  String get autoBackupFolderErrTooLarge => 'The backup is too large to save.';

  @override
  String get autoBackupFolderErrFailed =>
      'The backup couldn’t be saved to the folder. We’ll try again.';

  @override
  String get autoBackupFolderErrDamaged =>
      'We couldn’t read the folder backup settings. Choose the folder again.';

  @override
  String get autoBackupFolderChooseAgain => 'Choose the folder again';

  @override
  String get autoBackupFolderPickFailed =>
      'That folder couldn’t be used. Try another.';

  @override
  String get backupUiSectionFile => 'File';

  @override
  String get backupUiSectionCheck => 'Check';

  @override
  String get backupUiSectionCopies => 'Backups on this device';

  @override
  String get backupUiExport => 'Export file';

  @override
  String get backupUiSaveOutside => 'Save a backup outside Turnly';

  @override
  String get backupUiSaveOutsideHelp =>
      'In your cloud, on another device or by email. If you lose your phone or get a new one, get it back with “Import file”.';

  @override
  String get backupUiExportSubtitle =>
      'To save it to Drive or send it by WhatsApp or email';

  @override
  String get backupUiExportFailed => 'Couldn’t export the file.';

  @override
  String get backupUiSave => 'Save to device';

  @override
  String get backupUiSaveSubtitle => 'Choose a folder, for example Downloads';

  @override
  String get backupUiSaveDone => 'File saved';

  @override
  String get backupUiSaveFailed =>
      'The file couldn’t be saved. Try another folder or use “Export file”.';

  @override
  String get backupUiImport => 'Import file';

  @override
  String get backupUiImportSubtitle => 'Recover a Turnly file';

  @override
  String get backupUiVerify => 'Test restore';

  @override
  String get backupUiVerifySubtitle =>
      'Checks that your latest backup can be fully recovered';

  @override
  String get backupUiVerifyRunning => 'Checking the backup…';

  @override
  String get backupUiVerifyNone =>
      'There’s no backup to test yet. Make one first.';

  @override
  String backupUiVerifyOk(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'The backup is complete: $days days checked',
      one: 'The backup is complete: 1 day checked',
    );
    return '$_temp0';
  }

  @override
  String get backupUiVerifySame => 'It’s identical to what you have now.';

  @override
  String backupUiVerifyOlder(String day) {
    return 'It’s older than what you have now (the first day that differs is $day). That’s normal if you’ve made changes since.';
  }

  @override
  String get backupUiVerifyOlderNoDay =>
      'It’s older than what you have now. That’s normal if you’ve made changes since.';

  @override
  String backupUiVerifyMismatch(String day) {
    return 'The backup doesn’t rebuild the same. First day that differs: $day. Make a new backup and let us know.';
  }

  @override
  String get backupUiVerifyMismatchNoDay =>
      'The backup doesn’t rebuild the same: the saved data doesn’t match. Make a new backup and let us know.';

  @override
  String backupUiVerifyError(String reason) {
    return 'Couldn’t test the backup. $reason';
  }

  @override
  String get backupUiCopiesEmpty => 'Your backups will show up here.';

  @override
  String get backupUiCopyLocal => 'Device backup';

  @override
  String get backupUiCopySafety => 'Before restoring';

  @override
  String backupUiCopyMeta(String kind, String size) {
    return '$kind · $size';
  }

  @override
  String backupUiCopyMetaVersion(String kind, String version, String size) {
    return '$kind · $version · $size';
  }

  @override
  String get backupUiCopyRestore => 'Restore this one';

  @override
  String backupUiCopyRestoreLabel(String day, String time, String date) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today': 'Restore the backup from today at $time',
      'yesterday': 'Restore the backup from yesterday at $time',
      'other': 'Restore the backup from $date at $time',
    });
    return '$_temp0';
  }

  @override
  String backupUiWhenToday(String time) {
    return 'today at $time';
  }

  @override
  String backupUiWhenYesterday(String time) {
    return 'yesterday at $time';
  }

  @override
  String backupUiWhenDate(String date, String time) {
    return '$date at $time';
  }

  @override
  String get backupUiPreviewTitle => 'Restore backup';

  @override
  String get backupUiPreviewReading => 'Reading the file…';

  @override
  String get backupUiOriginFile => 'File you chose';

  @override
  String get backupUiOriginShared => 'File received from another app';

  @override
  String get backupUiOriginLocal => 'Backup on this device';

  @override
  String get backupUiOriginSafety => 'Backup from just before restoring';

  @override
  String get backupUiOriginCloud => 'iCloud backup';

  @override
  String backupUiPreviewSaved(String when) {
    return 'Saved $when';
  }

  @override
  String backupUiPreviewSender(String sender) {
    return 'Sent from $sender';
  }

  @override
  String get backupUiPreviewSenderHint =>
      'Your device says so. If you weren’t expecting this file, cancel.';

  @override
  String get backupUiPreviewTurnsOffTitle =>
      'This backup turns off settings you have on';

  @override
  String get backupUiPreviewTurnsOffAuto => 'Turns off automatic backups.';

  @override
  String get backupUiPreviewTurnsOffAlarms => 'Turns off shift alarms.';

  @override
  String get backupUiPreviewContains => 'What’s inside';

  @override
  String backupUiPreviewNow(String value) {
    return 'Now: $value';
  }

  @override
  String get backupUiPreviewCalendars => 'Calendars';

  @override
  String backupUiPreviewArchived(String name) {
    return '$name (archived)';
  }

  @override
  String get backupUiPreviewDays => 'Days with a shift or note set by hand';

  @override
  String get backupUiPreviewRuns => 'Rotations';

  @override
  String get backupUiPreviewTypes => 'Shift types';

  @override
  String get backupUiPreviewOvertime => 'Overtime blocks';

  @override
  String get backupUiPreviewRange => 'Dates';

  @override
  String backupUiPreviewRangeValue(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String backupUiPreviewRangeOpen(String from, String to) {
    return 'From $from to $to, and a rotation goes on after that';
  }

  @override
  String get backupUiPreviewRangeNone => 'No dates';

  @override
  String get backupUiPreviewReplace =>
      'This replaces what you have now; we save a backup first.';

  @override
  String get backupUiPreviewConfirm => 'Replace what I have';

  @override
  String get backupUiPreviewCancel => 'Cancel';

  @override
  String get backupUiRestoring => 'Restoring your schedule…';

  @override
  String get backupUiRestoringHint => 'Don’t close the app.';

  @override
  String get backupUiDoneTitle => 'Done, your schedule is restored';

  @override
  String get backupUiDoneBody =>
      'Before changing anything, we saved what you had. If it wasn’t what you expected, you can go back.';

  @override
  String get backupUiDoneView => 'See my calendar';

  @override
  String get backupUiDoneUndo => 'Put it back as it was';

  @override
  String get backupUiErrorNotOurs => 'This file isn’t a Turnly backup.';

  @override
  String get backupUiErrorNewer =>
      'This file is from a newer version of Turnly: update the app.';

  @override
  String get backupUiErrorCorrupt =>
      'The file is damaged or incomplete and can’t be used.';

  @override
  String get backupUiErrorTooLarge =>
      'This file is too large to be a Turnly backup.';

  @override
  String get backupUiErrorUnreadable => 'Couldn’t read the file.';

  @override
  String get backupUiErrorUntouched =>
      'We haven’t changed anything: your data is as it was.';

  @override
  String get backupUiErrorRestoreFailed =>
      'Couldn’t restore. Your data is as it was.';

  @override
  String get backupUiErrorRestoreReload =>
      'We restored your data, but the screen couldn’t be updated. Close Turnly and open it again.';

  @override
  String get backupUiBack => 'Back';

  @override
  String get widgetWeekdaysShort => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';

  @override
  String get widgetWeekdayHeaders => 'M,T,W,T,F,S,S';

  @override
  String get widgetMonthNames =>
      'January,February,March,April,May,June,July,August,September,October,November,December';

  @override
  String get widgetTomorrow => 'Tomorrow';

  @override
  String get widgetEmptyCircular => '–';

  @override
  String get widgetStaleTitle => 'Turnly';

  @override
  String get widgetStaleBody => 'Open Turnly to stay up to date';

  @override
  String get widgetAddTitle => 'Add widget';

  @override
  String get widgetAddSubtitle => 'Today’s shift on your home screen';

  @override
  String get widgetAddBody =>
      'The widget always shows today, even if you don’t open the app.';

  @override
  String get widgetAddSmall => 'Small: today and tomorrow';

  @override
  String get widgetAddMedium => 'Medium: the next 7 days';

  @override
  String get widgetAddLarge => 'Large: the whole month';

  @override
  String get widgetAddAgenda => 'Agenda: upcoming shifts';

  @override
  String get widgetAddTwoWeeks => 'Two weeks: current and next';

  @override
  String get widgetAddManualAndroid =>
      'Touch and hold an empty area of the home screen, choose Widgets and look for Turnly.';

  @override
  String get widgetAddManualIos =>
      'Touch and hold the home screen, tap the + at the top and look for Turnly.';

  @override
  String get widgetNameSmall => 'Small';

  @override
  String get widgetNameMedium => 'Medium';

  @override
  String get widgetNameLarge => 'Large';

  @override
  String get widgetNameAgenda => 'Agenda';

  @override
  String get widgetNameTwoWeeks => 'Two weeks';

  @override
  String get widgetDescSmall => 'Today and tomorrow';

  @override
  String get widgetDescMedium => 'The next 7 days';

  @override
  String get widgetDescLarge => 'The whole month';

  @override
  String get widgetDescAgenda => 'Upcoming shifts';

  @override
  String get widgetDescTwoWeeks => 'Current and next';

  @override
  String widgetAddNamed(String name) {
    return 'Add $name';
  }

  @override
  String get compareTitle => 'Compare calendars';

  @override
  String get compareOpen => 'Compare calendars';

  @override
  String get compareOpenSubtitle => 'See when you’re both off';

  @override
  String get compareSwap => 'Swap';

  @override
  String get compareIntro =>
      'Choose two to six calendars and see their shifts together. Days when all of them are off are marked.';

  @override
  String get comparePickTitle => 'Choose the calendars';

  @override
  String get compareNeedTwoTitle => 'You need two calendars';

  @override
  String get compareNeedTwoBody =>
      'Create another calendar (your partner, a second job) to see when you’re both off.';

  @override
  String compareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared days off this month',
      one: '1 shared day off this month',
      zero: 'No shared days off this month',
    );
    return '$_temp0';
  }

  @override
  String get compareFreeListTitle => 'Shared days off';

  @override
  String get compareLegendFree => 'All off';

  @override
  String get compareNote =>
      'A day counts as off when nobody works and all of them have an off day or an absence entered (vacation, sick leave…). A day with no shifts entered does not count as off: it is marked as empty. Each shift counts on the day it starts.';

  @override
  String get compareNoShiftMark => '–';

  @override
  String get compareBothFree => 'all off';

  @override
  String compareCellCalendar(String calendar, String shifts) {
    return '$calendar: $shifts';
  }

  @override
  String get compareLegendUnrecorded => 'Nothing entered in one';

  @override
  String compareUnrecordedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days with nothing entered in one of them',
      one: '1 day with nothing entered in one of them',
    );
    return '$_temp0';
  }

  @override
  String get compareUnrecorded => 'nothing entered in one';

  @override
  String get compareLoadFailed => 'Couldn’t read the calendars.';

  @override
  String get calendarsTitle => 'Calendars';

  @override
  String get calendarsIntro =>
      'Each calendar has its own schedule: yours, your partner’s, a second job. Shift types are the same in all of them.';

  @override
  String get calendarsActiveBadge => 'Active';

  @override
  String get calendarsPrimaryBadge => 'Widget and alarms';

  @override
  String get calendarsAdd => 'New calendar';

  @override
  String get calendarsNewTitle => 'New calendar';

  @override
  String get calendarsEditTitle => 'Edit calendar';

  @override
  String get calendarsNameLabel => 'Name';

  @override
  String get calendarsNameHint => 'Partner, second job…';

  @override
  String get calendarsColorLabel => 'Color';

  @override
  String calendarsColorOption(int index) {
    return 'Color $index';
  }

  @override
  String get calendarsCreate => 'Create';

  @override
  String get calendarsMakePrimary => 'Use for widget and alarms';

  @override
  String get calendarsPrimaryHelp =>
      'The widget and the alarms follow this calendar even when you’re looking at another one.';

  @override
  String get calendarsArchive => 'Archive';

  @override
  String calendarsArchiveTitle(String name) {
    return 'Archive “$name”?';
  }

  @override
  String get calendarsArchiveBody =>
      'It won’t show up in the list anymore, but you can restore it from “Archived”. Its shifts stay saved on your phone.';

  @override
  String calendarsArchivePrimaryNote(String name) {
    return 'The widget and the alarms will switch to “$name”.';
  }

  @override
  String calendarsArchivedSection(int count) {
    return 'Archived ($count)';
  }

  @override
  String get calendarsRestore => 'Restore';

  @override
  String calendarsRestoreSemantic(String name) {
    return 'Restore “$name”';
  }

  @override
  String calendarsRestored(String name) {
    return '“$name” restored';
  }

  @override
  String get calendarsDelete => 'Delete';

  @override
  String calendarsDeleteSemantic(String name) {
    return 'Delete “$name” for good';
  }

  @override
  String calendarsDeleteTitle(String name) {
    return 'Delete “$name” for good?';
  }

  @override
  String get calendarsDeleteBody =>
      'Its shifts, notes, tasks and swaps will be deleted from this phone. This can’t be undone. First we’ll save a backup in case you need it.';

  @override
  String get calendarsDeleteConfirm => 'Delete for good';

  @override
  String calendarsDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String get calendarsDeleteNotArchivedError =>
      'Only archived calendars can be deleted.';

  @override
  String get calendarsDeleteBackupFailed =>
      'Couldn’t save the backup that comes first, so nothing was deleted. Check your phone’s storage and try again.';

  @override
  String get calendarsLastError =>
      'You can’t archive the last calendar: there always has to be one.';

  @override
  String get calendarsNameRequired => 'Give the calendar a name.';

  @override
  String get calendarsNotFoundError => 'That calendar no longer exists.';

  @override
  String get calendarsSaveFailed => 'Couldn’t save the calendar. Try again.';

  @override
  String calendarsSwitcherLabel(String name) {
    return 'Calendar $name. Switch calendar';
  }

  @override
  String get calendarsSwitcherTitle => 'Switch calendar';

  @override
  String get calendarsSwitchFailed => 'Couldn’t switch calendar.';

  @override
  String get calendarsManage => 'Manage calendars';

  @override
  String get holidayImportAction =>
      'Bring public holidays from your phone’s calendar';

  @override
  String get holidayImportTitle => 'Public holidays';

  @override
  String get holidayImportHelp =>
      'All-day events only. Everything stays on your phone; your calendar stays as it is.';

  @override
  String get holidayImportRangeHelp => 'Starts with this year and next year.';

  @override
  String get holidayImportSkipped => 'Already exists · skipped';

  @override
  String get holidayImportReady => 'Will be added';

  @override
  String holidayImportIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count timed events are skipped.',
      one: '1 timed event is skipped.',
    );
    return '$_temp0';
  }

  @override
  String holidayImportCapped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events exceed 31 days: they are shortened.',
      one: '1 event exceeds 31 days: it is shortened.',
    );
    return '$_temp0';
  }

  @override
  String holidayImportAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count public holidays',
      one: 'Add 1 public holiday',
    );
    return '$_temp0';
  }

  @override
  String holidayImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count public holidays added',
      one: '1 public holiday added',
    );
    return '$_temp0';
  }

  @override
  String get holidayImportEmpty => 'No new public holidays.';

  @override
  String get holidayImportPreviewHelp =>
      'Dates that already have a public holiday are skipped.';

  @override
  String get holidaysSettingsRegionTitle => 'Region';

  @override
  String get holidaysSettingsRegionUnset => 'Not chosen';

  @override
  String get holidaysSettingsRegionClear => 'No region';

  @override
  String get holidaysSettingsCountryTitle => 'Country';

  @override
  String get holidaysSettingsCountryOther =>
      'Other country: no public holidays';

  @override
  String get holidaysSettingsCountryNone => 'No public holidays';

  @override
  String get holidaysSettingsMunicipalityTitle => 'Town';

  @override
  String get holidaysSettingsMunicipalityNone => 'None';

  @override
  String get holidaysSettingsMunicipalitySearch => 'Search town';

  @override
  String holidaysSettingsMunicipalityNoMatch(String query) {
    return 'No town matches “$query”';
  }

  @override
  String get holidaysSettingsMunicipalityLoadFailed =>
      'Couldn’t load the list of towns.';

  @override
  String get holidaysSettingsStatusNoRegion =>
      'Without a region, only national public holidays show. Choose yours to see the regional ones.';

  @override
  String get holidaysSettingsStatusNoMunicipality =>
      'Choose your town to see its local holidays, or add them yourself below.';

  @override
  String holidaysSettingsStatusCountryNoData(String country) {
    return 'We don’t have the public holidays of $country yet: add your own below';
  }

  @override
  String get holidaysSettingsStatusNoOfficial =>
      'No public holidays: only the ones you add below show';

  @override
  String holidaysSettingsStatusLocalIncluded(String municipality) {
    return 'Local holidays of $municipality: included';
  }

  @override
  String holidaysSettingsStatusYearPending(String year) {
    return 'The official public holidays for $year will come with an update';
  }

  @override
  String get holidaysSettingsStatusLocalMissing =>
      'We don’t have your town’s yet: add them yourself below';

  @override
  String holidaysSettingsStatusLocalMissingYear(
    String municipality,
    String year,
  ) {
    return 'We don’t have $municipality’s for $year yet: add them yourself below';
  }

  @override
  String get holidaysSubdivisionKindState => 'State';

  @override
  String get holidaysSubdivisionKindFederalState => 'Federal state';

  @override
  String get holidaysSubdivisionKindProvince => 'Province';

  @override
  String get holidaysSubdivisionKindRegion => 'Region';

  @override
  String get holidaysSubdivisionKindNation => 'Nation';

  @override
  String get holidaysSubdivisionKindCanton => 'Canton';

  @override
  String get holidaysSubdivisionKindCity => 'City';

  @override
  String get holidaysSubdivisionKindCityOrRegion => 'City or region';

  @override
  String get holidaysSubdivisionKindDepartment => 'Department';

  @override
  String get holidaysSubdivisionSearch => 'Search';

  @override
  String get holidaysSettingsStatusNoSubdivision =>
      'Without a choice, only nationwide public holidays show. Choose yours to see the local ones too.';

  @override
  String get holidaysSettingsAdd => 'Add local holiday';

  @override
  String get holidaysSettingsAddName => 'Name';

  @override
  String get holidaysSettingsAddDefaultName => 'Local holiday';

  @override
  String holidaysSettingsEmptyYear(String year) {
    return 'We don’t have the public holidays for $year yet.';
  }

  @override
  String get holidaysSettingsScopeNational => 'National';

  @override
  String get holidaysSettingsScopeLocal => 'Local';

  @override
  String get holidaysSettingsScopeUser => 'Yours';

  @override
  String holidaysSettingsNoteReplaces(String name) {
    return 'Replaces $name';
  }

  @override
  String holidaysSettingsNoteCovered(String name) {
    return 'In your calendar, “$name” covers it';
  }

  @override
  String holidaysSettingsSubstitutedTitle(String region) {
    return 'Not public holidays in $region';
  }

  @override
  String get holidaysSettingsSubstitutedBody =>
      'A region can swap these national public holidays for its own.';

  @override
  String get holidaysSettingsRemove => 'Remove public holiday';

  @override
  String holidaysSettingsRemoved(String name) {
    return 'Public holiday removed: $name';
  }

  @override
  String holidaysSettingsRowSemantics(String date, String name, String scope) {
    return '$date. $name. $scope';
  }

  @override
  String alarmTitle(String name, String start) {
    return '$name shift at $start';
  }

  @override
  String alarmBody(String name, String start, String end) {
    return '$name: from $start to $end';
  }

  @override
  String get alarmChannelName => 'Shift alarms';

  @override
  String get alarmChannelDescription => 'Alerts you before each shift starts.';

  @override
  String alarmsNotifDayBeforeTitle(String name, String start) {
    return 'Tomorrow: $name shift at $start';
  }

  @override
  String get alarmsNotifSnooze => 'Snooze 10 min';

  @override
  String get alarmsNotifAwake => 'I’m awake';

  @override
  String get alarmsNotifTestTitle => 'Test alert';

  @override
  String get alarmsNotifTestBody =>
      'This is how Turnly will alert you before your shift.';

  @override
  String get alarmsRowOn => 'On';

  @override
  String get alarmsRowOff => 'Off';

  @override
  String get alarmsMasterTitle => 'Alert before each shift';

  @override
  String get alarmsMasterHelp =>
      'An alert on your phone, offline and without an account.';

  @override
  String get alarmsPermOkTitle => 'All set';

  @override
  String get alarmsPermOkBody =>
      'Notifications and exact-time alarms are allowed.';

  @override
  String get alarmsPermOkBodyIos => 'Notifications are allowed.';

  @override
  String get alarmsPermNotifTitle => 'Notifications are off';

  @override
  String get alarmsPermNotifBody =>
      'Without notification permission, Turnly can’t alert you. If the window to allow them doesn’t appear, turn them on in the system settings.';

  @override
  String get alarmsPermNotifAllow => 'Allow';

  @override
  String get alarmsPermNotifBlockedBody =>
      'Android no longer asks you about notifications. Turn them on in the system settings and Turnly will be able to alert you.';

  @override
  String get alarmsPermNotifBlockedBodyIos =>
      'iOS no longer asks you about notifications. Turn them on in Settings › Turnly › Notifications and Turnly will be able to alert you.';

  @override
  String get alarmsPermNotifOpenSettings => 'Open settings';

  @override
  String get alarmsPermExactTitle => 'Alarms & reminders';

  @override
  String get alarmsPermExactBody =>
      'Alarms may arrive a few minutes late. For them to ring at the exact time, allow “Alarms & reminders” in the system settings.';

  @override
  String get alarmsPermExactOpen => 'Open settings';

  @override
  String get alarmsSectionTypes => 'Shift types';

  @override
  String get alarmsTypesEmpty =>
      'None of your shifts has times. Set a time in My shifts so Turnly can alert you.';

  @override
  String get alarmsBeforeTitle => 'Before the shift';

  @override
  String get alarmsBeforeAtStart => 'When it starts';

  @override
  String get alarmsBeforeSheetTitle => 'How long before the shift';

  @override
  String get alarmsBeforeCustom => 'Custom';

  @override
  String get alarmsBeforeCustomTitle => 'Custom lead time';

  @override
  String get alarmsBeforeCustomHelp =>
      'Hours and minutes before the shift starts.';

  @override
  String get alarmsBeforeCustomApply => 'Save';

  @override
  String get alarmsSecondSegmentTitle => 'Also alert before the second part';

  @override
  String get alarmsSecondSegmentHelper =>
      'A second alert, with the same lead time, before going back to work.';

  @override
  String get alarmsDayBeforeTitle => 'Alert the day before';

  @override
  String alarmsDayBeforeAt(String time) {
    return 'At $time';
  }

  @override
  String alarmsTypePauseLine(String timing) {
    return 'Break: $timing';
  }

  @override
  String get alarmsDayBeforeTimeTitle => 'Alert time';

  @override
  String get alarmsLabelTitle => 'Alert text';

  @override
  String get alarmsLabelDefault => 'The usual one';

  @override
  String get alarmsLabelHint => 'For example: Time for work';

  @override
  String get alarmsLabelApply => 'Save';

  @override
  String get alarmsLabelReset => 'Use the usual one';

  @override
  String get alarmsTestButton => 'Test alert';

  @override
  String get alarmsTestScheduled => 'We’ll alert you in 10 seconds.';

  @override
  String get alarmsTestDenied =>
      'Without notification permission we can’t test the alert.';

  @override
  String alarmsNextLine(String when, String shift) {
    return 'Next alert: $when · $shift';
  }

  @override
  String alarmsNextLineDayBefore(String when, String shift) {
    return 'Next alert: $when · $shift, the day before';
  }

  @override
  String alarmsNextWhen(String weekday, int day, String month, String time) {
    return '$weekday, $month $day, $time';
  }

  @override
  String get alarmsNextNone => 'No alerts coming up in the next few days.';

  @override
  String get alarmsNextOff => 'Alarms are off.';

  @override
  String alarmsScheduledUntil(String date) {
    return 'Alerts scheduled until $date';
  }

  @override
  String get alarmsSyncFailedTitle => 'Alerts not up to date';

  @override
  String get alarmsSyncFailedBody =>
      'We couldn’t schedule every alert on this device. One may be missing, or an old one may still ring.';

  @override
  String get alarmsRenewalTitle => 'Shift alerts';

  @override
  String alarmsRenewalBody(String date) {
    return 'Your shift alerts are scheduled until $date. Open Turnly to schedule the next ones.';
  }

  @override
  String get alarmsSkipDay => 'No alarm this day';

  @override
  String get alarmsReminderTitle => 'Reminder';

  @override
  String get alarmsReminderEmptyBody => 'You have a reminder for today';

  @override
  String get alarmsReminderChannelName => 'Note reminders';

  @override
  String get alarmsReminderChannelDescription =>
      'Alerts you at the time you choose in a day’s note.';

  @override
  String get alarmsPauseTitle => 'Time for a break';

  @override
  String get alarmsPauseChannelName => 'Break alerts';

  @override
  String get alarmsPauseChannelDescription =>
      'Alerts you halfway through your shift to take a break.';

  @override
  String get dayReminderAdd => 'Remind me';

  @override
  String dayReminderAt(String time) {
    return 'Alert at $time';
  }

  @override
  String get dayReminderChange => 'Change the alert time';

  @override
  String get dayReminderRemove => 'Remove alert';

  @override
  String get dayReminderRemoved => 'Alert removed';

  @override
  String get dayReminderPickHelp => 'Alert time';

  @override
  String get dayReminderPast => 'That time has passed: it won’t ring.';

  @override
  String get dayReminderNoPermission =>
      'Notifications are off, so the alert won’t ring. Turn them on in your phone’s settings.';

  @override
  String get dayReminderOnlyPrimary =>
      'Only alerts from the main calendar ring.';

  @override
  String agendaSemanticsReminder(String time) {
    return 'alert at $time';
  }

  @override
  String get dndSection => 'Do Not Disturb during shifts';

  @override
  String get dndMasterTitle => 'Silence the phone on my shifts';

  @override
  String get dndMasterHelp =>
      'Turns on Do Not Disturb when the shift starts and off when it ends.';

  @override
  String get dndFilterTitle => 'What gets through';

  @override
  String get dndFilterSheetTitle => 'What gets through during the shift';

  @override
  String get dndFilterAll => 'Everything';

  @override
  String get dndFilterPriority => 'Priority only';

  @override
  String get dndFilterAlarms => 'Alarms only';

  @override
  String get dndFilterNone => 'Total silence';

  @override
  String get dndPermOkTitle => 'All set';

  @override
  String get dndPermOkBody =>
      'Turnly can turn on Do Not Disturb during your shifts. It’s scheduled as a system alarm: the clock may show the start or the end of the shift as the next alarm.';

  @override
  String get dndPermTitle => 'Do Not Disturb access needed';

  @override
  String get dndPermBody =>
      'To silence the phone during shifts, allow Turnly to access Do Not Disturb in system settings.';

  @override
  String get dndPermOpen => 'Open settings';

  @override
  String get dndShiftSection => 'Do Not Disturb';

  @override
  String get dndShiftSwitch => 'Turn on Do Not Disturb during this shift';

  @override
  String get dndShiftHelper =>
      'The phone is silenced while you work this shift.';

  @override
  String get shiftTypesAlarmSection => 'Alarm';

  @override
  String get shiftTypesSoundLabel => 'Sound';

  @override
  String get shiftTypesSoundHelper =>
      'Rings at alarm volume, once you turn on this shift’s alarm in Settings.';

  @override
  String get shiftTypesSoundDefault => 'Default';

  @override
  String get shiftTypesSoundCustom => 'Phone sound';

  @override
  String get shiftTypesSoundMissing => 'Not available: the default rings';

  @override
  String get shiftTypesSoundReset => 'Use the default';

  @override
  String get shiftTypesPauseSection => 'Break alert';

  @override
  String get shiftTypesPauseSwitch => 'Remind me to take a break';

  @override
  String shiftTypesPauseHelperLong(String duration) {
    return 'This shift lasts $duration: a break halfway through usually helps.';
  }

  @override
  String get shiftTypesPauseHelperShort =>
      'An alert halfway through the shift to remind you to stop.';

  @override
  String get shiftTypesPauseWhen => 'When';

  @override
  String get shiftTypesPauseMid => 'Halfway through the shift';

  @override
  String shiftTypesPauseAfter(String duration) {
    return '$duration after it starts';
  }

  @override
  String get shiftTypesPauseSheetTitle => 'When to alert you';

  @override
  String get shiftTypesPauseCustomTitle => 'Time after the start';

  @override
  String get shiftTypesPauseCustomHelp =>
      'Hours and minutes after the shift starts.';

  @override
  String get shiftTypesPauseSplitNote =>
      'On a split shift, the alert goes in the longer part.';

  @override
  String get shiftTypesPauseOutside =>
      'That time is longer than the shift: it won’t ring.';

  @override
  String get shiftTypesPauseAlarmsOff =>
      'Alarms are turned off. Turn them on in Settings › Alarms for the alert to ring.';

  @override
  String get catalogShiftMorningName => 'Morning';

  @override
  String get catalogShiftMorningCode => 'M';

  @override
  String get catalogShiftAfternoonName => 'Afternoon';

  @override
  String get catalogShiftAfternoonCode => 'A';

  @override
  String get catalogShiftNightName => 'Night';

  @override
  String get catalogShiftNightCode => 'N';

  @override
  String get catalogShiftRestName => 'Off';

  @override
  String get catalogShiftRestCode => 'O';

  @override
  String get catalogShiftGuard24Name => '24-hour shift';

  @override
  String get catalogShiftGuard24Code => '24';

  @override
  String get catalogShiftPostNightName => 'Post-night';

  @override
  String get catalogShiftPostNightCode => 'PN';

  @override
  String get catalogShiftVacationName => 'Vacation';

  @override
  String get catalogShiftVacationCode => 'V';

  @override
  String get catalogShiftPersonalDayName => 'Personal day';

  @override
  String get catalogShiftPersonalDayCode => 'PD';

  @override
  String get catalogShiftDay12Name => 'Day 12 h';

  @override
  String get catalogShiftDay12Code => 'D';

  @override
  String get catalogShiftNight12Name => 'Night 12 h';

  @override
  String get catalogShiftNight12Code => 'N12';

  @override
  String get catalogShiftSplitName => 'Split';

  @override
  String get catalogShiftSplitCode => 'S';

  @override
  String get catalogPatternCorreturnosName => 'Rotating shifts';

  @override
  String get catalogPatternCorreturnosDescription =>
      '5 mornings, 2 off, 5 afternoons, 2 off, 5 nights, 2 off';

  @override
  String get catalogPattern24x72Name => '24 x 72';

  @override
  String get catalogPattern24x72Description =>
      '24-hour shift and 72 hours off (also 1-3)';

  @override
  String get catalogPattern12hName => '12 hours';

  @override
  String get catalogPattern12hDescription =>
      'Day 12 h, night 12 h, post-night and off';

  @override
  String get catalogPattern6x4Name => '6 x 4';

  @override
  String get catalogPattern6x4Description => '6 mornings and 4 off';

  @override
  String get catalogPattern4x4Name => '4 x 4';

  @override
  String get catalogPattern4x4Description =>
      '4 12-hour days and 4 off, no nights (4x4 or four on, four off)';

  @override
  String get catalogPattern5x2Name => '5 x 2';

  @override
  String get catalogPattern5x2Description =>
      '5 mornings and 2 off (Monday to Friday)';

  @override
  String get catalogPattern223Name => '2-2-3';

  @override
  String get catalogPattern223Description =>
      'Two 12-hour days, two off, three 12-hour days, two off, two 12-hour days and three off (also 2-2-3-2-2-3). Also known as Pitman or Panama.';

  @override
  String get catalogPatternContinentalName => 'Continental';

  @override
  String get catalogPatternContinentalDescription =>
      '28-day continuous rotation with 4 crews: blocks of 2 and 3 mornings, afternoons and nights, and 7 off';

  @override
  String get catalogPatternDupontName => 'DuPont';

  @override
  String get catalogPatternDupontDescription =>
      '28-day cycle of 12-hour shifts: 4 nights, 3 off, 3 days, 1 off, 3 nights, 3 off, 4 days and 7 off';

  @override
  String get catalogPatternPn2226Name => 'Spanish National Police 2-2-2-6';

  @override
  String get catalogPatternPn2226Description =>
      '2 mornings, 2 afternoons, 2 nights, post-night and 5 off (the National Police 6x6)';

  @override
  String get catalogPatternGuard14Name => '24-hour shift 1-4';

  @override
  String get catalogPatternGuard14Description =>
      '24-hour shift and 4 days off (1 shift, 4 off)';

  @override
  String get catalogPattern4x4NightsName => '4 on, 4 off with nights';

  @override
  String get catalogPattern4x4NightsDescription =>
      '4 12-hour days, 4 off, 4 12-hour nights and 4 off';

  @override
  String get catalogPatternGuard2448Name => '24/48 guard';

  @override
  String get catalogPatternGuard2448Description =>
      '24-hour shift and 48 hours off (24/48)';

  @override
  String get catalogPattern6x6Name => '6 on, 6 off';

  @override
  String get catalogPattern6x6Description =>
      '6 work days and 6 off (6x6). Choose your work shift.';

  @override
  String get catalogPattern7x7Name => '7 on, 7 off';

  @override
  String get catalogPattern7x7Description =>
      '7 work days and 7 off (7x7). Choose your work shift.';

  @override
  String get catalogPattern14x14Name => '14 on, 14 off';

  @override
  String get catalogPattern14x14Description =>
      '14 work days and 14 off (14x14). Choose your work shift.';

  @override
  String get holidayNameNewYear => 'New Year’s Day';

  @override
  String get holidayNameEpiphany => 'Epiphany';

  @override
  String get holidayNameMaundyThursday => 'Maundy Thursday';

  @override
  String get holidayNameGoodFriday => 'Good Friday';

  @override
  String get holidayNameEasterMonday => 'Easter Monday';

  @override
  String get holidayNameLabourDay => 'Labour Day';

  @override
  String get holidayNameAssumption => 'Assumption Day';

  @override
  String get holidayNameNationalDay => 'National Day of Spain';

  @override
  String get holidayNameAllSaints => 'All Saints’ Day';

  @override
  String get holidayNameConstitution => 'Constitution Day';

  @override
  String get holidayNameImmaculate => 'Immaculate Conception';

  @override
  String get holidayNameChristmas => 'Christmas Day';

  @override
  String get holidayNameStStephen => 'St Stephen’s Day';

  @override
  String get holidayNameStJoseph => 'St Joseph’s Day';

  @override
  String get holidayNameStJames => 'St James’ Day';

  @override
  String get holidayNameGaliciaDay => 'Galicia Day';

  @override
  String get holidayNameStJamesGalicia => 'St James’ Day / Galicia Day';

  @override
  String get holidayNameCataloniaDay => 'Catalonia National Day';

  @override
  String get holidayNameBasqueDay => 'Basque Country Day';

  @override
  String get holidayNameStJohn => 'St John’s Day';

  @override
  String get holidayNameAndalusiaDay => 'Andalusia Day';

  @override
  String get holidayNameDayAfterAllSaints => 'Day after All Saints’ Day';

  @override
  String get holidayNameMondayAfterConstitution =>
      'Monday after Constitution Day';

  @override
  String get holidayNameAragonDay => 'St George’s Day / Aragon Day';

  @override
  String get holidayNameAsturiasDay => 'Asturias Day';

  @override
  String get holidayNameCantabriaInstitutionsDay =>
      'Cantabria Institutions Day';

  @override
  String get holidayNameBienAparecida => 'La Bien Aparecida';

  @override
  String get holidayNameEidAdha => 'Feast of the Sacrifice (Eid al-Adha)';

  @override
  String get holidayNameEidFitr => 'Eid al-Fitr';

  @override
  String get holidayNameOurLadyAfrica => 'Our Lady of Africa';

  @override
  String get holidayNameCeutaDay => 'Ceuta Day';

  @override
  String get holidayNameCastileLeonDay => 'Castile and León Day';

  @override
  String get holidayNameCorpusChristi => 'Corpus Christi';

  @override
  String get holidayNameCanaryDay => 'Canary Islands Day';

  @override
  String get holidayNameExtremaduraDay => 'Extremadura Day';

  @override
  String get holidayNameMurciaDay => 'Region of Murcia Day';

  @override
  String get holidayNameMadridDay => 'Community of Madrid Day';

  @override
  String get holidayNameRiojaDay => 'La Rioja Day';

  @override
  String get holidayNameValencianDay => 'Valencian Community Day';

  @override
  String get holidayNameBalearicDay => 'Balearic Islands Day';

  @override
  String get holidayNameMondayAfterBalearicDay =>
      'Monday after Balearic Islands Day';

  @override
  String get holidayNameCastillaMancha => 'Castilla-La Mancha Day';

  @override
  String get holidayNameAugustReplacement => 'Replacement for 15 August';

  @override
  String get holidayNameMondayAfterAssumption => 'Monday after Assumption Day';

  @override
  String get holidayNameAssumptionMoved => 'Assumption Day (moved)';

  @override
  String get holidayNameGalicianLettersDay => 'Galician Literature Day';

  @override
  String get holidayNameFirstBasqueGovernment =>
      'Anniversary of the first Basque Government';

  @override
  String get holidayNameIslandPino => 'Island holiday (Our Lady of Pino)';

  @override
  String get holidayNameIslandPena => 'Island holiday (Our Lady of La Peña)';

  @override
  String get holidayNameIslandVolcanoes =>
      'Island holiday (Our Lady of the Volcanoes)';

  @override
  String get holidayNameIslandCandelaria =>
      'Island holiday (Virgin of Candelaria)';

  @override
  String get holidayNameIslandGuadalupe =>
      'Island holiday (Our Lady of Guadalupe)';

  @override
  String get holidayNameIslandNieves =>
      'Island holiday (Our Lady of the Snows)';

  @override
  String get holidayNameIslandReyes => 'Island holiday (Our Lady of the Kings)';

  @override
  String holidayNameLocalFeast(String place) {
    return 'Local holiday ($place)';
  }

  @override
  String get catalogCalendarMainName => 'My roster';

  @override
  String get historyUndone => 'Change undone';

  @override
  String get historyRedone => 'Change redone';

  @override
  String get historyNothingToUndo => 'Nothing to undo';

  @override
  String get historyNothingToRedo => 'Nothing to redo';

  @override
  String get monthPresentationGrid => 'Grid';

  @override
  String get monthPresentationList => 'List';

  @override
  String get monthSelectDays => 'Select days';

  @override
  String get monthNavMonth => 'Month';

  @override
  String get monthNavRotation => 'Rotation';

  @override
  String get monthNavAgenda => 'Agenda';

  @override
  String get monthNavSummary => 'Summary';

  @override
  String monthStripHoursGoal(String worked, String goal) {
    return '$worked / $goal';
  }

  @override
  String monthStripFacts(String first, String second) {
    return '$first · $second';
  }

  @override
  String monthStripShort(String hours) {
    return '$hours to go';
  }

  @override
  String monthStripOver(String hours) {
    return '$hours over';
  }

  @override
  String monthStripNextOff(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Next day off: $date, in $days days',
      one: 'Next day off: $date, in 1 day',
    );
    return '$_temp0';
  }

  @override
  String monthStripFirstOff(String date) {
    return 'First day off: $date';
  }

  @override
  String monthStripLabel(String facts) {
    return 'Month summary: $facts';
  }

  @override
  String get todayCardCollapse => 'Fold today’s card';

  @override
  String get todayCardExpand => 'Unfold today’s card';

  @override
  String get monthSelectDay => 'Tap to select this day';

  @override
  String get monthListRecommended =>
      'List recommended for full times and large text.';

  @override
  String get monthListSelected => 'List view';

  @override
  String get monthGridSelected => 'Grid view';

  @override
  String get absenceRowTitle => 'Vacation and leave';

  @override
  String get absenceRowSubtitle => 'Days allowed, used and left';

  @override
  String get absenceTitle => 'Vacation and leave';

  @override
  String get absenceYearPrevious => 'Previous year';

  @override
  String get absenceYearNext => 'Next year';

  @override
  String absenceDays(num days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get absenceEmptyTitle => 'No balances yet';

  @override
  String get absenceEmptyBody =>
      'Create a balance (vacation, personal days…) and the app counts the days from your schedule.';

  @override
  String get absenceAdd => 'Add balance';

  @override
  String get absenceContinueSeries => 'Continue a series';

  @override
  String get absenceContinueSeriesHelper =>
      'If you continue the series of a previous year, its name, its types and its cap are copied, and what was left is carried over. You only fill in the days allowed.';

  @override
  String get absenceCopyNextYear => 'Copy to next year';

  @override
  String absenceCopiedNextYear(int year) {
    return 'Balance copied to $year.';
  }

  @override
  String absenceLeftCaption(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days left',
      one: 'day left',
    );
    return '$_temp0';
  }

  @override
  String absenceLeftSemantics(String name, String days) {
    return '$name: $days left';
  }

  @override
  String get absenceAllowed => 'Allowed';

  @override
  String get absenceWorkingDaysNote => 'In working days';

  @override
  String get absenceCarried => 'Carried over';

  @override
  String get absenceAdjustment => 'Adjustments';

  @override
  String get absenceEnjoyed => 'Taken';

  @override
  String get absencePlanned => 'Planned';

  @override
  String absenceCarriedUntil(String date) {
    return 'Expire on $date';
  }

  @override
  String get absenceCarriedNoExpiry => 'No expiry';

  @override
  String absenceCarriedExpired(String date) {
    return 'Expired on $date';
  }

  @override
  String absenceWarnExpiring(String days, String date) {
    return 'You have $days left from last year that expire on $date.';
  }

  @override
  String absenceWarnPlanned(String planned, String left) {
    return 'You’ve planned more than you have: $planned planned, $left available.';
  }

  @override
  String get absenceNewTitle => 'New balance';

  @override
  String get absenceEditTitle => 'Edit balance';

  @override
  String absenceEditTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String get absenceFieldName => 'Name';

  @override
  String get absenceFieldNameHint => 'Vacation';

  @override
  String get absenceFieldAllowed => 'Days allowed';

  @override
  String get absenceFieldAllowedHelper =>
      'Days you’re entitled to this year, not counting carried-over ones.';

  @override
  String get absenceFieldAdjustment => 'Manual adjustment';

  @override
  String get absenceFieldAdjustmentHelper =>
      'Add or subtract days by hand: ones you used before starting the app, or an extra day you were given. Negative numbers allowed.';

  @override
  String get absenceDaysSuffix => 'days';

  @override
  String get absenceFieldCarry => 'Carry over what is left from last year';

  @override
  String get absenceFieldWorkingDays => 'Count working days only';

  @override
  String get absenceFieldWorkingDaysHelper =>
      'Monday to Friday, without the public holidays of your calendar: a day painted on a weekend or a public holiday does not use the balance.';

  @override
  String get absenceFieldCarryCap => 'Maximum carried over';

  @override
  String get absenceFieldCarryCapHelper =>
      'Leave it empty if everything carries over.';

  @override
  String get absenceFieldExpiry => 'Expire on';

  @override
  String get absenceFieldExpiryNone => 'No expiry';

  @override
  String get absenceFieldExpiryClear => 'Remove expiry';

  @override
  String get absenceFieldTypes => 'Shift types that count';

  @override
  String get absenceFieldTypesHelper =>
      'Each day painted with one of these types uses a day of this balance.';

  @override
  String get absenceFieldTypesNone =>
      'You have no absence shift types. Create one in My shifts with the Absence category.';

  @override
  String absenceInvalidName(int max) {
    return 'Give it a name ($max letters at most).';
  }

  @override
  String get absenceInvalidAllowed =>
      'Enter a valid number of days, for example 22.';

  @override
  String get absenceInvalidAdjustment =>
      'Enter days in steps of a quarter, for example -1 or 0.5.';

  @override
  String get absenceInvalidCap => 'Enter a valid maximum, for example 5.';

  @override
  String get absenceRemove => 'Remove balance';

  @override
  String get absenceRemoveTitle => 'Remove this balance?';

  @override
  String absenceRemoveBody(String name, int year) {
    return 'Deletes the “$name” balance for $year. Your shifts won’t change.';
  }

  @override
  String get absenceRemoveConfirm => 'Remove';

  @override
  String get absenceSaveFailed => 'Couldn’t save the balance. Try again.';

  @override
  String absenceSummaryLeft(String days, String name) {
    return 'You have $days of $name left';
  }

  @override
  String get absenceSummaryOpen => 'Open vacation and leave';

  @override
  String get moneyNightPlusLabel => 'Night premium per hour';

  @override
  String get moneyNightPlusHelper => 'Added for every night hour worked.';

  @override
  String get moneyHolidayPlusLabel => 'Holiday premium per hour';

  @override
  String get moneyHolidayPlusHelper =>
      'Added for every hour worked on a public holiday.';

  @override
  String get moneyLocationLabel => 'Location';

  @override
  String get moneyLocationHint => 'Hospital, floor 3';

  @override
  String get moneyLocationHelper =>
      'Shown in reports (PDF and CSV) next to the shift name.';

  @override
  String get moneyExtraTitle => 'Extra amount';

  @override
  String get moneyExtraHelper =>
      'Expenses, mileage, a bonus… Use a negative amount for a deduction. It’s added to the day’s estimate.';

  @override
  String get moneyExtraHint => 'No amount';

  @override
  String get moneyExtraInvalid =>
      'Enter a valid amount, for example 25 or -10.50';

  @override
  String get moneyExtraClear => 'Remove the extra amount';

  @override
  String get moneySectionTitle => 'Hours and money';

  @override
  String get moneyWithholdingTitle => 'Withholding (%)';

  @override
  String get moneyWithholdingSubtitle => 'To estimate your net pay';

  @override
  String moneyWithholdingValue(int percent) {
    return '$percent%';
  }

  @override
  String get moneyWithholdingNone => 'No withholding';

  @override
  String get moneyWithholdingHelper =>
      'The percentage withheld from your payslip (tax and social security). We use it to estimate your net pay; it does not replace your payslip.';

  @override
  String get moneyWithholdingField => 'Withholding percentage';

  @override
  String get moneyWithholdingInvalid =>
      'Enter a whole number between 0 and 100.';

  @override
  String get closingDayTitle => 'Closing day';

  @override
  String get closingDaySubtitle => 'The last day of your pay month';

  @override
  String get closingDayNone => 'End of month';

  @override
  String closingDayValue(int day) {
    return 'Day $day';
  }

  @override
  String get closingDayField => 'Closing day';

  @override
  String get closingDayHelper =>
      'If you are paid from the 21st to the 20th, type 20: the November summary will run from 21 October to 20 November. Leave it empty to count the calendar month.';

  @override
  String get closingDayInvalid =>
      'Type a day from 1 to 30, or leave it empty for the calendar month.';

  @override
  String get overtimeCapTitle => 'Overtime cap';

  @override
  String get overtimeCapSubtitle => 'Warns you in the summary as you get close';

  @override
  String get overtimeCapNone => 'No cap';

  @override
  String overtimeCapValueYear(int hours) {
    return '$hours h a year';
  }

  @override
  String overtimeCapValueMonth(int hours) {
    return '$hours h a month';
  }

  @override
  String get overtimeCapIntro =>
      'Counts the overtime you note on each day. Spain’s Workers’ Statute sets a maximum of 80 hours a year; your collective agreement may set another.';

  @override
  String get overtimeCapPerYear => 'Per year';

  @override
  String get overtimeCapPerMonth => 'Per month';

  @override
  String get overtimeCapField => 'Maximum overtime';

  @override
  String get overtimeCapHoursSuffix => 'h';

  @override
  String overtimeCapInvalid(int max) {
    return 'Type a whole number of hours between 1 and $max.';
  }

  @override
  String get overtimeCapRemove => 'Remove the cap';

  @override
  String get overtimeCapUsedYear => 'Overtime this year';

  @override
  String get overtimeCapUsedMonth => 'Overtime this month';

  @override
  String overtimeCapOf(String used, String cap) {
    return '$used of $cap';
  }

  @override
  String overtimeCapLeft(String left) {
    return '$left left';
  }

  @override
  String overtimeCapNear(String left) {
    return 'You are close to the cap: $left left.';
  }

  @override
  String get overtimeCapReached => 'You have reached the overtime cap.';

  @override
  String overtimeCapOver(String excess) {
    return 'You are over the overtime cap by $excess.';
  }

  @override
  String get payTemplateTitle => 'Allowance template';

  @override
  String get payTemplateSubtitle =>
      'Public healthcare, firefighters or security guards';

  @override
  String get payTemplateIntro =>
      'Fill in the allowances of your work shifts in one go. The template brings no amounts, because they change with every agreement and every year: they start at 0 and you type the ones on your payslip.';

  @override
  String get payTemplatePublicHealth => 'Public healthcare';

  @override
  String get payTemplateFirefighters => 'Firefighters';

  @override
  String get payTemplatePrivateSecurity => 'Security guards';

  @override
  String get payTemplateGuardPlus => 'Long-shift allowance';

  @override
  String payTemplateGuardHelper(int hours) {
    return 'Added once per long shift: shifts of $hours h or more.';
  }

  @override
  String get payTemplateHolidayHelper =>
      'Added for each hour worked on a public holiday. If a long shift runs into a public holiday, only its hours on that day count.';

  @override
  String get payTemplateAnnualHours => 'Annual working hours (optional)';

  @override
  String get payTemplateAnnualHoursHelper =>
      'Saved as your yearly hours goal. Leave it empty to keep your goal as it is.';

  @override
  String payTemplateAnnualHoursSource(int hours) {
    return 'Spain’s national agreement for security companies sets $hours h of actual work a year. Saved as your yearly hours goal; change or delete it if yours is different.';
  }

  @override
  String get payTemplateAnnualHoursNone => 'No change';

  @override
  String payTemplateAnnualHoursInvalid(int max) {
    return 'Type a whole number of hours between 1 and $max.';
  }

  @override
  String get payTemplateTypes => 'Shift types it applies to';

  @override
  String get payTemplateTypesNone =>
      'You have no work shift types with times for this template. Create them in My shifts.';

  @override
  String get payTemplateApply => 'Apply';

  @override
  String payTemplateApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Template applied to $count shift types.',
      one: 'Template applied to 1 shift type.',
      zero: 'Template applied: no shift type changes.',
    );
    return '$_temp0';
  }

  @override
  String get moneyGross => 'Estimated gross';

  @override
  String get moneyNet => 'Estimated net';

  @override
  String moneyNetNote(int percent) {
    return 'With $percent% withheld';
  }

  @override
  String get moneyNetSetup => 'Set your withholding to see net pay';

  @override
  String get moneyEarnedTitle => 'Earned so far';

  @override
  String get moneyEarnedNote =>
      'Past days plus what you’ve worked today so far.';

  @override
  String get moneyModeQuarter => 'Quarter';

  @override
  String moneyQuarterLabel(int quarter, int year) {
    return 'Q$quarter $year';
  }

  @override
  String get moneyQuarterPrevious => 'Previous quarter';

  @override
  String get moneyQuarterNext => 'Next quarter';

  @override
  String get moneyBagTitle => 'Hours bank';

  @override
  String moneyBagFavour(String hours) {
    return '$hours ahead';
  }

  @override
  String moneyBagOwed(String hours) {
    return '$hours behind';
  }

  @override
  String get moneyBagEven => 'Even';

  @override
  String moneyBagNote(String month) {
    return 'Hours worked minus your target, added up month by month through $month. December’s balance carries into January.';
  }

  @override
  String get moneyReportExtraColumn => 'Extra amount';

  @override
  String get moneyReportExtraTotal => 'Extra amounts';

  @override
  String get moneyPlusHint => 'No amount';

  @override
  String get swapRowTitle => 'Swap book';

  @override
  String get swapRowSubtitle => 'Shifts owed to you and shifts you owe';

  @override
  String get swapTitle => 'Swap book';

  @override
  String get swapBalancesTitle => 'Balance';

  @override
  String swapBalanceTheyOwe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Owes me $count shifts',
      one: 'Owes me 1 shift',
    );
    return '$_temp0';
  }

  @override
  String swapBalanceIOwe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I owe $count shifts',
      one: 'I owe 1 shift',
    );
    return '$_temp0';
  }

  @override
  String get swapBalanceEven => 'Nothing pending';

  @override
  String get swapChangesTitle => 'Swaps';

  @override
  String get swapEmptyTitle => 'No swaps yet';

  @override
  String get swapEmptyBody =>
      'Log a shift swap with a colleague and the app keeps track of who owes what.';

  @override
  String get swapAdd => 'Add swap';

  @override
  String get swapNewTitle => 'New swap';

  @override
  String get swapEditTitle => 'Edit swap';

  @override
  String get swapStagePending => 'Pending';

  @override
  String get swapStageReturned => 'Date set';

  @override
  String get swapStageSettled => 'Settled';

  @override
  String get swapDirectionTheyOwe => 'They owe me';

  @override
  String get swapDirectionIOwe => 'I owe them';

  @override
  String get swapFieldService => 'Shift details';

  @override
  String get swapFieldColleague => 'Colleague';

  @override
  String get swapFieldColleagueHint => 'For example: Marta';

  @override
  String get swapInvalidColleague => 'Enter who the swap is with.';

  @override
  String get swapInvalidNote => 'The note is too long. Shorten it.';

  @override
  String get swapFieldDirection => 'Who owes the shift';

  @override
  String get swapFieldDirectionHelper =>
      'Choose who ends up owing after the swap.';

  @override
  String get swapFieldDate => 'Day you give the shift';

  @override
  String get swapFieldReturnDate => 'Day you get a shift back';

  @override
  String get swapFieldReturnNone => 'Not returned yet';

  @override
  String get swapFieldReturnClear => 'Clear the date';

  @override
  String get swapFieldGivenTypes => 'The shift you give';

  @override
  String get swapFieldReceivedTypes => 'The shift you get';

  @override
  String get swapFieldTypesHelper =>
      'Pick the shifts in the swap so you can apply it to the schedule.';

  @override
  String get swapFieldNote => 'Note';

  @override
  String get swapNoteHint => 'For example: pays me back on Monday';

  @override
  String get swapRemove => 'Remove the swap';

  @override
  String get swapRemoveTitle => 'Remove this swap?';

  @override
  String swapRemoveBody(String name, String date) {
    return 'Deletes the swap with $name on $date. Your shifts won’t change.';
  }

  @override
  String get swapRemoveAppliedBody =>
      'What would you like to do with the shifts this swap changed?';

  @override
  String get swapRemoveAndRestore => 'Remove swap and restore your schedule';

  @override
  String get swapRemoveOnly => 'Remove swap only';

  @override
  String get swapSavedUnapplied =>
      'Saved. Your previous shifts have been restored';

  @override
  String get swapRemoveConfirm => 'Remove';

  @override
  String get swapSaveFailed => 'Couldn’t save the swap. Try again.';

  @override
  String get swapRemoved => 'Swap removed';

  @override
  String swapEditTooltip(String name) {
    return 'Edit the swap with $name';
  }

  @override
  String get swapMarkReturned => 'Mark as returned';

  @override
  String get swapMarkReturnedTitle => 'When do you get it back?';

  @override
  String get swapReturnDateSaved => 'Return date saved';

  @override
  String get swapMarkSettled => 'Mark as settled';

  @override
  String get swapMarkedSettled => 'Swap settled';

  @override
  String get swapReopen => 'Mark as pending';

  @override
  String get swapReopened => 'The swap is pending again';

  @override
  String get swapApplyToCalendar => 'Apply to the schedule';

  @override
  String get swapUndoFromCalendar => 'Remove from the schedule';

  @override
  String get swapApplied => 'Swap applied to the schedule';

  @override
  String get swapUnapplied => 'Swap removed from the schedule';

  @override
  String get swapNothingToApply => 'The days already match the swap';

  @override
  String get swapNotApplied => 'This swap is not applied to the schedule';

  @override
  String get swapApplyStateApplied => 'Applied';

  @override
  String get swapApplyStatePending => 'Not applied';

  @override
  String get swapApplyToggle => 'Change my schedule too';

  @override
  String get swapApplyToggleOn =>
      'Your days change when you save. You can undo it.';

  @override
  String get swapApplyToggleOff =>
      'Only the swap is noted: your schedule stays as it is.';

  @override
  String get swapApplyToggleNone =>
      'Pick the shifts in the swap so you can change your schedule.';

  @override
  String get swapApplyToggleDone => 'Your schedule already matches the swap.';

  @override
  String get swapSavedApplied => 'Saved and applied to your schedule';

  @override
  String get swapSavedNotApplied =>
      'Saved. Your schedule doesn’t change until you apply it';

  @override
  String get swapApplyAction => 'Apply';

  @override
  String get swapDaySection => 'Shift swap';

  @override
  String get swapDayAdd => 'Log a swap';

  @override
  String get swapDayEmpty => 'No swap logged on that day.';

  @override
  String get swapMenuTooltip => 'Swap options';

  @override
  String get swapGivesLabel => 'You give';

  @override
  String get swapReceivesLabel => 'You get';

  @override
  String get noteAttachmentsSection => 'Attachments';

  @override
  String get noteAttachmentsEmptyTitle => 'No photos or files yet';

  @override
  String get noteAttachmentsEmptyBody =>
      'You can add a photo, a file or a drawing to this day.';

  @override
  String get noteAttachmentsAdd => 'Add';

  @override
  String get noteAttachmentsAddPhoto => 'Take a photo';

  @override
  String get noteAttachmentsAddGallery => 'Choose from the gallery';

  @override
  String get noteAttachmentsAddFile => 'Choose a file';

  @override
  String get noteAttachmentsAddSketch => 'Draw';

  @override
  String get noteAttachmentKindPhoto => 'Photo';

  @override
  String get noteAttachmentKindFile => 'File';

  @override
  String get noteAttachmentKindSketch => 'Drawing';

  @override
  String noteAttachmentOpen(String name) {
    return 'Open $name';
  }

  @override
  String noteAttachmentRemove(String name) {
    return 'Remove $name';
  }

  @override
  String noteAttachmentRemoveHint(String name) {
    return 'Press and hold to remove $name';
  }

  @override
  String noteAttachmentRemoved(String name) {
    return '$name removed';
  }

  @override
  String get noteAttachmentsViewerTitle => 'Attachment';

  @override
  String get noteAttachmentTooLarge => 'That file is too big (50 MB at most).';

  @override
  String get noteAttachmentStoreFull => 'No room left for more attachments.';

  @override
  String get noteAttachmentUnreadable => 'Couldn’t read the file.';

  @override
  String get noteAttachmentCameraDenied =>
      'Without permission we can’t open the camera.';

  @override
  String get noteAttachmentGalleryDenied =>
      'Without permission we can’t open the gallery.';

  @override
  String get noteAttachmentFailed => 'Couldn’t save the attachment.';

  @override
  String get noteAttachmentRemoveFailed => 'Couldn’t remove the attachment.';

  @override
  String get noteTasksSection => 'Tasks';

  @override
  String get noteTasksEmpty => 'This day has no tasks.';

  @override
  String get noteTasksAdd => 'Add task';

  @override
  String get noteTasksHint => 'What needs doing';

  @override
  String get noteTasksInvalid => 'Enter what needs doing.';

  @override
  String get noteTasksUndo => 'Undo the last task change';

  @override
  String get noteTaskMenu => 'Task options';

  @override
  String get noteTaskMoveUp => 'Move up';

  @override
  String get noteTaskMoveDown => 'Move down';

  @override
  String get noteTaskRemove => 'Remove the task';

  @override
  String get sketchTitle => 'Drawing';

  @override
  String get sketchPen => 'Pen';

  @override
  String get sketchEraser => 'Eraser';

  @override
  String get sketchUndo => 'Undo the stroke';

  @override
  String get sketchRedo => 'Redo the stroke';

  @override
  String get sketchClear => 'Erase the drawing';

  @override
  String get sketchSave => 'Save';

  @override
  String get sketchColor => 'Stroke color';

  @override
  String get sketchColorInk => 'Ink';

  @override
  String get sketchColorAccent => 'Accent';

  @override
  String get sketchColorHighlight => 'Amber';

  @override
  String get sketchColorHoliday => 'Red';

  @override
  String get sketchColorSuccess => 'Green';

  @override
  String get sketchEmpty => 'Draw something before saving.';

  @override
  String get sketchFailed => 'Couldn’t save the drawing.';

  @override
  String get appearanceNoteInMonthTitle => 'Show the note in the month';

  @override
  String get appearanceNoteInMonthSubtitle =>
      'The first line of the note in the day’s box';

  @override
  String get appearancePaintSoundTitle => 'Paint sound';

  @override
  String get appearancePaintSoundSubtitle =>
      'A click when painting a day, except in silent mode';

  @override
  String get appearancePresetsTitle => 'Ready-made palettes';

  @override
  String get appearancePresetsNote =>
      'They recolor, in one go, the shifts that use the default colors. Shifts you colored yourself stay as they are.';

  @override
  String get appearancePresetsChoose => 'Choose';

  @override
  String get appearancePresetsApplied => 'Palette applied. You can undo it.';

  @override
  String get appearancePresetSunset => 'Sunset';

  @override
  String get appearancePresetSea => 'Sea';

  @override
  String get appearancePresetForest => 'Forest';

  @override
  String get appearancePresetCandy => 'Candy';

  @override
  String get appearancePresetNocturnal => 'Deep night';

  @override
  String get appearanceBackgroundTitle => 'Calendar background image';

  @override
  String get appearanceBackgroundChoose => 'Choose';

  @override
  String get appearanceBackgroundChange => 'Change';

  @override
  String get appearanceBackgroundPick => 'Choose from gallery';

  @override
  String get appearanceBackgroundRemove => 'Remove the image';

  @override
  String get appearanceBackgroundOnDevice =>
      'Stays on this phone: it isn’t included in the backup';

  @override
  String get appearanceBackgroundNote =>
      'Picked from your gallery and shown behind the month, dimmed so everything stays readable. Shift boxes don’t change.';

  @override
  String get appearanceBackgroundTooLarge =>
      'That image is too large. Try a smaller one.';

  @override
  String get appearanceBackgroundFailed => 'Couldn’t save the image.';

  @override
  String get widgetAddFourWeeks => 'Four weeks: a month';

  @override
  String get widgetNameFourWeeks => 'Four weeks';

  @override
  String get widgetDescFourWeeks => 'The month, week by week';

  @override
  String get compareSelectorTitle => 'Compared calendars';

  @override
  String get compareSelectorAction => 'Change';

  @override
  String get compareSheetHint => 'You can compare 2 to 6 calendars.';

  @override
  String get compareSheetDone => 'Done';

  @override
  String get compareSheetMinWarning =>
      'You need at least 2 calendars to compare.';

  @override
  String get compareSheetMaxWarning =>
      'You’re already comparing 6 calendars, the maximum.';

  @override
  String get compareWeekendTitle => 'Shared weekends off';

  @override
  String compareWeekendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared weekends off this month',
      one: '1 shared weekend off this month',
      zero: 'No shared weekends off this month',
    );
    return '$_temp0';
  }

  @override
  String compareWeekendDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shared weekend days off',
      one: '1 shared weekend day off',
    );
    return '$_temp0';
  }

  @override
  String compareWeekendSpoken(String saturday, String sunday) {
    return '$saturday and $sunday, off for everyone';
  }

  @override
  String get compareTableNames => 'Calendars';

  @override
  String get devEventsRowTitle => 'Phone events';

  @override
  String get devEventsRowSubtitle => 'Your calendar events next to your shifts';

  @override
  String get devEventsTitle => 'Phone events';

  @override
  String get devEventsHelp =>
      'Choose the phone calendars whose events you want to see next to your shifts. Turnly only reads them: it doesn’t write or change anything in them.';

  @override
  String get devEventsPermissionTitle => 'Calendar permission needed';

  @override
  String get devEventsPermissionBody =>
      'To read the events on your phone, Turnly needs permission to see your calendars. It isn’t asked for when you open the app: only if you allow it here.';

  @override
  String get devEventsPermissionDeniedTitle => 'Calendar access is turned off';

  @override
  String get devEventsPermissionDeniedBody =>
      'Turn it on in the system settings (Permissions › Calendar) and come back here.';

  @override
  String get devEventsPermissionDeniedBodyIos =>
      'Turn it on in the system settings (Turnly › Calendars) and come back here.';

  @override
  String get devEventsPermissionRestrictedTitle =>
      'This phone doesn’t allow using the calendar';

  @override
  String get devEventsPermissionRestrictedBody =>
      'It may be parental controls or a work profile. Without that permission the events can’t be shown.';

  @override
  String get devEventsPermissionDeclinedBody =>
      'You haven’t granted permission. Without it we can’t read your calendars, but you can allow it now.';

  @override
  String get devEventsPermissionAllow => 'Allow access';

  @override
  String get devEventsPermissionSettings => 'Open settings';

  @override
  String get devEventsPermissionRecheck => 'Check again';

  @override
  String get devEventsCalendarsTitle => 'Phone calendars';

  @override
  String devEventsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calendars chosen',
      one: '1 calendar chosen',
    );
    return '$_temp0';
  }

  @override
  String get devEventsEmptyTitle => 'No calendars';

  @override
  String get devEventsEmptyBody =>
      'This phone has no calendar Turnly can read.';

  @override
  String get devEventsReadFailedTitle => 'Your calendars couldn’t be read';

  @override
  String get devEventsReadFailedBody =>
      'Your phone calendar didn’t respond. Check again.';

  @override
  String get devEventsOffTitle => 'No events shown right now';

  @override
  String get devEventsOffBody =>
      'You haven’t chosen a calendar yet. Until you choose one, the month and the day show no events.';

  @override
  String get devEventsSaveFailed => 'The changes couldn’t be saved.';

  @override
  String get devEventsSectionTitle => 'Phone events';

  @override
  String get devEventsAllDay => 'All day';

  @override
  String devEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String devEventsEventSemantics(String time, String title) {
    return '$time, $title';
  }

  @override
  String devEventsEventWithCalendarSemantics(
    String time,
    String title,
    String calendar,
  ) {
    return '$time, $title, $calendar';
  }

  @override
  String get resetTitle => 'Delete everything and start over';

  @override
  String get resetListTitle => 'What gets deleted';

  @override
  String get resetCalendars =>
      'All calendars and their shifts, rotations and exceptions.';

  @override
  String get resetNotes =>
      'Notes, attachments (photos, drawings and files) and tasks.';

  @override
  String get resetAbsences => 'Vacation, leave and absences.';

  @override
  String get resetSwaps => 'The shift swap ledger.';

  @override
  String get resetAlarms => 'Alarms and scheduled notifications.';

  @override
  String get resetWidget => 'The widget’s content.';

  @override
  String get resetDnd => 'Do Not Disturb rules and scheduled windows.';

  @override
  String get resetCalendarEvents =>
      'The events Keep up to date wrote to your phone’s calendar.';

  @override
  String get resetPreferences => 'All settings.';

  @override
  String get resetKeepLanguage =>
      'Only the app language is kept. The backup stays on your phone and you can restore it during the first run.';

  @override
  String get resetBackupPreparing => 'Saving the backup…';

  @override
  String resetBackupSavedAt(String day, String time, String date) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today': 'Before deleting we saved a backup from today at $time.',
      'yesterday': 'Before deleting we saved a backup from yesterday at $time.',
      'other': 'Before deleting we saved a backup from $date at $time.',
    });
    return '$_temp0';
  }

  @override
  String get resetShare => 'Save the backup somewhere else';

  @override
  String get resetDelete => 'Delete everything';

  @override
  String get resetConfirmTitle => 'Delete everything?';

  @override
  String resetConfirmBody(String day, String time, String date) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today':
          'This cannot be undone, but you have the backup from today at $time.',
      'yesterday':
          'This cannot be undone, but you have the backup from yesterday at $time.',
      'other':
          'This cannot be undone, but you have the backup from $date at $time.',
    });
    return '$_temp0';
  }

  @override
  String get resetBackupFailed =>
      'Could not save and verify the backup. Nothing has been deleted. Check your phone’s storage and try again.';

  @override
  String get resetShareFailed =>
      'Could not share the backup. The local backup is still saved on your phone.';

  @override
  String get resetFailed =>
      'Could not complete the reset. Your backup is still saved on your phone. Try again.';

  @override
  String get resetHolidays => 'The public holidays you added by hand.';

  @override
  String get resetShareLink => 'The link you shared.';

  @override
  String get resetFolderBackup =>
      'The daily backup in your folder (existing files stay where they are).';

  @override
  String get resetDeleting => 'Deleting…';

  @override
  String get resetCleanupWarning => 'Some system data could not be cleaned up.';

  @override
  String get resetCalendarCleanupWarning =>
      'Some events could not be removed from the phone’s calendar.';

  @override
  String get backupUiCopyPreReset => 'Before starting over';

  @override
  String get backupUiOriginPreReset => 'Backup from just before starting over';

  @override
  String get overtimeSheetAdd => 'Add overtime';

  @override
  String get overtimeSheetEdit => 'Edit overtime';

  @override
  String get overtimeTypeLabel => 'Type';

  @override
  String get overtimeManageTypes => 'Manage types';

  @override
  String get overtimeAfterShift => 'Right after the shift';

  @override
  String get overtimeNextDay => 'Ends the next day';

  @override
  String get overtimeQuickLabel => 'Length';

  @override
  String overtimeQuickHours(int hours) {
    return '+$hours h';
  }

  @override
  String get overtimeBreakLabel => 'Unpaid break (optional)';

  @override
  String get overtimeBreakUnit => 'min';

  @override
  String get overtimeNoteLabel => 'Short note (optional)';

  @override
  String overtimePreviewPriced(String duration, String rate, String amount) {
    return '$duration × $rate = $amount';
  }

  @override
  String overtimePreviewUnpriced(String duration) {
    return '$duration, no rate';
  }

  @override
  String get overtimeBreakTooLong =>
      'The break has to be shorter than the block.';

  @override
  String overtimeDayTotal(String hours) {
    return 'Day total: $hours';
  }

  @override
  String overtimeDayTotalMoney(String hours, String amount) {
    return 'Day total: $hours · $amount';
  }

  @override
  String get overtimeBaseRateTitle => 'Base hourly rate';

  @override
  String get overtimeBaseRateHelp =>
      'Used by overtime paid “as the shift” on days without a priced shift.';

  @override
  String get overtimeBaseRateNone => 'No base rate';

  @override
  String get overtimeBaseRateField => 'Hourly rate';

  @override
  String get overtimeTypesTitle => 'Overtime types';

  @override
  String get overtimeTypesHelp =>
      'Each block of overtime has a type: how it is paid and whether it counts toward your hours goal.';

  @override
  String overtimeTypesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count types',
      one: '1 type',
    );
    return '$_temp0';
  }

  @override
  String get overtimeNewType => 'New type';

  @override
  String get overtimeEditType => 'Edit type';

  @override
  String overtimeTypeMoveUp(String name) {
    return 'Move $name up';
  }

  @override
  String overtimeTypeMoveDown(String name) {
    return 'Move $name down';
  }

  @override
  String get overtimeTypeArchive => 'Archive';

  @override
  String get overtimeTypeRestore => 'Restore';

  @override
  String overtimeTypesArchived(int count) {
    return 'Archived ($count)';
  }

  @override
  String get overtimeTypeCounts => 'Counts toward the goal';

  @override
  String get overtimeTypeNotCounts => 'Does not count toward the goal';

  @override
  String get overtimeRateLabel => 'How it is paid';

  @override
  String get overtimeRateShift => 'As the shift';

  @override
  String get overtimeRateMultiplier => 'Multiplier';

  @override
  String get overtimeRateFixed => 'Fixed hourly rate';

  @override
  String get overtimeRateNone => 'No rate';

  @override
  String overtimeRateMultiplierSummary(String factor) {
    return 'Shift ×$factor';
  }

  @override
  String overtimeRateFixedSummary(String amount) {
    return '$amount an hour';
  }

  @override
  String get overtimeRateShiftHelp =>
      'The hourly rate of the day’s shift; without a priced shift, the base rate.';

  @override
  String overtimeMultiplierShortcut(String factor) {
    return '×$factor';
  }

  @override
  String get overtimeMultiplierField => 'Other multiplier';

  @override
  String get overtimeFixedRateField => 'Hourly rate';

  @override
  String get overtimeCountsForGoal => 'Counts toward my hours goal';

  @override
  String get overtimeTypeNameLabel => 'Name';

  @override
  String get overtimeTypeColorLabel => 'Color';

  @override
  String get overtimeTypeInvalidName => 'Give it a name.';

  @override
  String get overtimeTypeInvalidMultiplier =>
      'Enter a multiplier between 0.01 and 100.';

  @override
  String get overtimeTypeInvalidRate => 'Enter an hourly rate.';

  @override
  String overtimeRateOutOfRange(String max) {
    return 'Enter an hourly rate between 0 and $max.';
  }

  @override
  String overtimeRateAtMax(String max) {
    return 'The highest rate is $max.';
  }

  @override
  String get overtimeTypeOvertime => 'Overtime';

  @override
  String get overtimeTypeOtherWork => 'Other job';

  @override
  String dayCellOvertime(String hours) {
    return '+$hours h';
  }

  @override
  String dayCellOvertimeClock(String time) {
    return '+$time';
  }

  @override
  String get overtimeOnNextDay => 'Next day';

  @override
  String overtimeTypeArchiveNamed(String name) {
    return 'Archive $name';
  }

  @override
  String get catalogPattern2x2Name => '2 on, 2 off';

  @override
  String get catalogPattern2x2Description =>
      '2 work days and 2 off (2x2). Choose your work shift.';

  @override
  String get catalogPattern3x1Name => '3 on, 1 off';

  @override
  String get catalogPattern3x1Description =>
      '3 work days and 1 off (3x1). Choose your work shift.';

  @override
  String patternStartConfirmation(String date) {
    return 'Your rotation starts on $date and repeats from that day.';
  }

  @override
  String get patternWorkShiftTitle => 'Which shift do you work on work days?';

  @override
  String get summaryLongestStreak => 'Longest streak';

  @override
  String summaryStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count consecutive days',
      one: '1 consecutive day',
    );
    return '$_temp0';
  }

  @override
  String get summaryStreakHelp =>
      'The streak counts only days with a work shift within the period. Days off, absences and empty days break it, even if they have overtime.';

  @override
  String widgetOvertime(String duration) {
    return '+$duration overtime';
  }

  @override
  String widgetOvertimeType(String duration, String type) {
    return '+$duration $type';
  }

  @override
  String widgetEarlyLeave(String duration) {
    return 'Left $duration early';
  }

  @override
  String widgetSevenDayHours(String duration) {
    return '7 days: $duration';
  }

  @override
  String patternCopyName(String name, int number) {
    return '$name ($number)';
  }

  @override
  String get patternCycleLimit => 'The cycle can have up to 371 days.';

  @override
  String get patternBlocksHelp =>
      'Tap a shift to add a block; tap the block to change the days.';

  @override
  String patternWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String patternDuration(String days, String weeks) {
    return '$days · $weeks';
  }

  @override
  String patternBlockTitle(String name, String days) {
    return '$name × $days';
  }

  @override
  String get patternOtherNumber => 'Other number';

  @override
  String get patternConsecutiveDays => 'Consecutive days';

  @override
  String get patternDayLess => 'One day less';

  @override
  String get patternDayMore => 'One day more';

  @override
  String get patternBlockUp => 'Move up';

  @override
  String get patternBlockDown => 'Move down';

  @override
  String get patternBlockDuplicate => 'Duplicate';

  @override
  String get patternBlockSplit => 'Split';

  @override
  String get patternBlockSplitAfter => 'Split after this many days';

  @override
  String get patternBlockRemove => 'Remove';

  @override
  String get patternRepeatFrom => 'Repeat from here…';

  @override
  String get patternRepeatHelp =>
      'From this block to the last. Copies are added as ordinary blocks.';

  @override
  String patternRepeatTotal(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times in total',
      one: '1 time in total',
    );
    return '$_temp0 · $days';
  }

  @override
  String get patternRepeatConfirm => 'Repeat';

  @override
  String get patternRepeatLess => 'One time less';

  @override
  String get patternRepeatMore => 'One time more';

  @override
  String get patternAddBlock => 'Add a block';

  @override
  String get patternChangeShift => 'Change shift';

  @override
  String get patternYourCycle => 'Your cycle';

  @override
  String patternShowWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show all $count weeks',
      one: 'Show the whole week',
    );
    return '$_temp0';
  }

  @override
  String get patternCollapseCycle => 'Collapse cycle';

  @override
  String patternCycleDayLabel(int day, int total, String shifts) {
    return 'Day $day of $total, $shifts';
  }

  @override
  String get patternCyclePickHelp =>
      'Choose the cycle day you are on at the start date.';

  @override
  String patternNumberRange(int max) {
    return 'Enter a number between 1 and $max.';
  }

  @override
  String get patternWeeksTitle => 'Weeks per shift';

  @override
  String get patternWeeksHint =>
      'Several weeks in a row on each shift, with or without weekends off.';

  @override
  String get patternWeeksOrder => 'Shifts and order';

  @override
  String get patternWeeksOrderHelp =>
      'Tap shifts in the order you work them. Tap again to remove one.';

  @override
  String patternWeeksPosition(int position) {
    return 'Order: $position';
  }

  @override
  String get patternWeeksEach => 'Weeks on each shift';

  @override
  String get patternWeeksDays => 'Which days you work';

  @override
  String get patternWeeksAllDays => 'Every day';

  @override
  String get patternWeeksWeekdays => 'Monday to Friday';

  @override
  String get patternWeekLess => 'One week less';

  @override
  String get patternWeekMore => 'One week more';

  @override
  String get patternAdjustByHand => 'Adjust by hand';

  @override
  String get patternEdit => 'Edit';

  @override
  String get patternSaveAsNew => 'Save as new pattern';

  @override
  String patternRemoveTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get patternRemoveHint =>
      'It will be removed from your saved patterns.';

  @override
  String get patternUsedHint =>
      'A rotation uses this pattern. You can edit it as a copy.';

  @override
  String get patternRemoveUnavailable =>
      'It was not removed. It may be in use in another calendar or could not be saved.';

  @override
  String get patternManualChange => 'Manual change';

  @override
  String get patternRemove => 'Remove';

  @override
  String get patternCycleScrollable => 'The cycle strip scrolls horizontally';

  @override
  String get patternDurationShortcuts => 'Duration shortcuts';

  @override
  String backupOutsideLast(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last backup outside your phone: $days days ago',
      one: 'Last backup outside your phone: yesterday',
      zero: 'Last backup outside your phone: today',
    );
    return '$_temp0';
  }

  @override
  String get backupOutsideNone =>
      'You haven’t saved a backup outside your phone yet';

  @override
  String get backupReminderSave => 'Save backup';

  @override
  String get backupReminderNotNow => 'Not now';

  @override
  String get backupReminderTitle => 'Backup reminder';

  @override
  String get backupReminderHelp =>
      'A card on the calendar lets you know when that much time has passed since your last backup in a file or in the automatic folder.';

  @override
  String get backupReminderHelpFile =>
      'A card on the calendar lets you know when that much time has passed since you last saved a file.';

  @override
  String get backupReminderSheetTitle =>
      'Remind me if the last backup outside your phone is older than';

  @override
  String backupReminderDays(int days) {
    return '$days days';
  }

  @override
  String get backupReminderNever => 'Never';
}
