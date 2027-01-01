// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get backupSwapApplicationsSkipped =>
      'No s’han pogut restaurar alguns registres de canvis de torn. Se n’han conservat les dades per poder-les recuperar.';

  @override
  String swapRestoreSkipped(String date) {
    return 'He conservat el teu torn de $date perquè no he pogut verificar el canvi que es va aplicar.';
  }

  @override
  String get swapRemoveKept =>
      'No he tret el canvi: continua al llibre de canvis i no he tocat cap dels seus dies.';

  @override
  String swapApplyConflict(String date, String name) {
    return 'El $date ja té un altre canvi aplicat (amb $name): treu-lo del quadrant primer.';
  }

  @override
  String get swapRestoreOnSave =>
      'En desar es recuperaran els torns anteriors que es puguin restaurar.';

  @override
  String get onboardingRestoreReceived => 'Revisa la còpia rebuda';

  @override
  String get dayDetailResetManual => 'Treu el canvi manual';

  @override
  String get dayDetailNoRotation => 'Aquell dia no té rotació.';

  @override
  String get summaryEstimateExtrasExcluded => 'Hores extra sense valorar';

  @override
  String monthStripUnrecorded(String date) {
    return 'Sense torn anotat: $date';
  }

  @override
  String get swapEditReturnDate => 'Canvia la data de retorn';

  @override
  String get swapUnapplyNoSnapshot =>
      'No hi ha dades per recuperar els torns anteriors al canvi. El teu quadrant continua igual.';

  @override
  String swapDates(String given, String received) {
    return 'Cedeixes el $given i reps el $received';
  }

  @override
  String get appName => 'Turnly';

  @override
  String get cancel => 'Cancel·la';

  @override
  String get close => 'Tanca';

  @override
  String get delete => 'Esborra';

  @override
  String get save => 'Desa';

  @override
  String get keyboardDone => 'Fet';

  @override
  String get undo => 'Desfés';

  @override
  String get redo => 'Refés';

  @override
  String get retry => 'Torna-ho a provar';

  @override
  String get back => 'Enrere';

  @override
  String get loadingLabel => 'S’està carregant';

  @override
  String get errorGeneric => 'Alguna cosa no ha anat bé. Torna-ho a provar.';

  @override
  String get calendarToday => 'Avui';

  @override
  String calendarPickMonth(String month) {
    return '$month, tria el mes';
  }

  @override
  String get calendarPreviousMonth => 'Mes anterior';

  @override
  String get calendarNextMonth => 'Mes següent';

  @override
  String calendarHeaderTomorrow(String date, String shifts) {
    return 'Demà ($date): $shifts';
  }

  @override
  String calendarHeaderTomorrowNone(String date) {
    return 'Demà ($date): sense torn';
  }

  @override
  String get todayLabelNow => 'Ara';

  @override
  String get todayLabelTonight => 'Aquesta nit';

  @override
  String get todayLabelToday => 'Avui';

  @override
  String get todayLabelFree => 'Avui lliure';

  @override
  String get todayLabelDone => 'Avui acabat';

  @override
  String todayFinishedAt(String time) {
    return 'Ha acabat a les $time';
  }

  @override
  String get todayLabelGap => 'Descans';

  @override
  String todayBackAt(String time) {
    return 'Tornes a les $time';
  }

  @override
  String todayBackIn(String duration) {
    return 'Tornes d’aquí a $duration';
  }

  @override
  String get todayFreeTitle => 'Lliure';

  @override
  String todayUntil(String time) {
    return 'Fins a les $time';
  }

  @override
  String todayStartsIn(String duration) {
    return 'Comença d’aquí a $duration';
  }

  @override
  String todayEndsIn(String duration) {
    return 'Acaba d’aquí a $duration';
  }

  @override
  String todayNext(String name, String weekday, String time) {
    return 'Següent: $name, $weekday $time';
  }

  @override
  String get todayNoNext => 'No hi ha torns a la vista';

  @override
  String todayAlso(String shift) {
    return '+ $shift';
  }

  @override
  String get offToday => 'Avui tens lliure';

  @override
  String offTodayBack(String date) {
    return 'Avui tens lliure; tornes el $date';
  }

  @override
  String get offTomorrow => 'Demà tens lliure';

  @override
  String offOn(String date) {
    return 'Tens lliure el $date';
  }

  @override
  String offWeekend(String range) {
    return 'Cap de setmana lliure: $range';
  }

  @override
  String offStreak(int worked) {
    return 'Portes $worked dies seguits';
  }

  @override
  String offStreakLeft(int worked, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'te’n queden $left',
      one: 'te’n queda 1',
    );
    return 'Portes $worked dies seguits; $_temp0';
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
  String get calendarNoShift => 'Sense torn';

  @override
  String calendarShiftWithTimes(String name, String times) {
    return '$name $times';
  }

  @override
  String get calendarWeekdayMon => 'dl';

  @override
  String get calendarWeekdayTue => 'dt';

  @override
  String get calendarWeekdayWed => 'dc';

  @override
  String get calendarWeekdayThu => 'dj';

  @override
  String get calendarWeekdayFri => 'dv';

  @override
  String get calendarWeekdaySat => 'ds';

  @override
  String get calendarWeekdaySun => 'dg';

  @override
  String get daySemanticsToday => 'avui';

  @override
  String get daySemanticsNoShift => 'sense torn';

  @override
  String daySemanticsShift(String name, String start, String end) {
    return '$name de $start a $end';
  }

  @override
  String daySemanticsShiftSplit(
    String name,
    String start,
    String end,
    String start2,
    String end2,
  ) {
    return '$name de $start a $end i de $start2 a $end2';
  }

  @override
  String daySemanticsAnd(String first, String second) {
    return '$first i $second';
  }

  @override
  String daySemanticsHoliday(String name) {
    return 'festiu: $name';
  }

  @override
  String get daySemanticsNote => 'amb nota';

  @override
  String daySwapWith(String name) {
    return 'Canvi amb $name';
  }

  @override
  String daySemanticsSwap(String name) {
    return 'canvi amb $name';
  }

  @override
  String daySemanticsOvertime(String duration) {
    return 'hores extra: $duration';
  }

  @override
  String daySemanticsEarlyLeave(String duration) {
    return 'sortida anticipada: $duration';
  }

  @override
  String dayCellMoreShifts(int count) {
    return '+$count';
  }

  @override
  String daySheetHoliday(String name) {
    return 'Festiu: $name';
  }

  @override
  String get daySheetNote => 'Nota';

  @override
  String get daySheetEmpty => 'Aquest dia no té torn.';

  @override
  String get dayPaneClose => 'Tanca el dia';

  @override
  String get upcomingTitle => 'Pròxims dies';

  @override
  String dayDetailSourcePattern(String name) {
    return 'De la teva rotació «$name»';
  }

  @override
  String get dayDetailSourceOverride => 'Canviat a mà';

  @override
  String get dayDetailAdd => 'Afegeix torn';

  @override
  String get dayDetailDouble => 'Afegeix un segon torn';

  @override
  String get dayDetailReset => 'Torna a la rotació';

  @override
  String dayDetailPatternGives(String shifts) {
    return 'Segons la teva rotació: $shifts';
  }

  @override
  String dayRotationEnded(String name, String date) {
    return 'La teva rotació «$name» va acabar el $date';
  }

  @override
  String get dayRotationMenu => 'Rotació';

  @override
  String get dayRotationRestart => 'Comença la rotació aquí';

  @override
  String get dayRotationEndHere => 'Últim dia d’aquesta rotació';

  @override
  String get dayRotationResume => 'Comença la teva rotació aquí';

  @override
  String get dayRotationRestartTitle => 'Vols començar la rotació aquí?';

  @override
  String dayRotationRestartBody(String name, String date, String shifts) {
    return 'La teva rotació «$name» tornarà a començar el $date: aquell dia serà el primer del cicle ($shifts).';
  }

  @override
  String dayRotationRestartBodyStep(
    String name,
    String date,
    int day,
    String shifts,
  ) {
    return 'La teva rotació «$name» tornarà a començar el $date: aquell dia serà el dia $day del cicle ($shifts).';
  }

  @override
  String get dayRotationEndKeepsOthers =>
      'Les altres rotacions mantenen les seves dates.';

  @override
  String dayRotationRestartOthersUntil(String date) {
    return 'Aquesta rotació tindrà prioritat fins al $date. Les altres es continuaran aplicant en les dates que quedin fora d’aquest interval.';
  }

  @override
  String get dayRotationRestartOthers =>
      'Les rotacions que havies posat per a després d’aquell dia s’eliminaran.';

  @override
  String get dayRotationKeeps =>
      'Els dies anteriors i els teus canvis a mà no es toquen.';

  @override
  String get dayRotationStartConfirm => 'Comença aquí';

  @override
  String dayRotationStartDone(String date) {
    return 'La rotació comença el $date';
  }

  @override
  String get dayRotationEndTitle => 'Vols acabar la rotació aquest dia?';

  @override
  String dayRotationEndBody(String name, String date) {
    return 'La teva rotació «$name» acabarà el $date.';
  }

  @override
  String dayRotationEndThenNone(String date) {
    return 'El dia $date no tindrà cap rotació assignada.';
  }

  @override
  String dayRotationEndThenOther(String date, String name) {
    return 'El $date s’aplicarà la teva rotació «$name».';
  }

  @override
  String get dayRotationResumeTitle => 'Vols començar la teva rotació aquí?';

  @override
  String dayRotationResumeBody(String name, String date) {
    return 'La teva rotació «$name» es tornarà a aplicar a partir del $date, sense data de final.';
  }

  @override
  String dayRotationResumeBodyUntil(String name, String date, String until) {
    return 'La teva rotació «$name» es tornarà a aplicar del $date al $until, el dia abans que comenci la rotació següent.';
  }

  @override
  String get dayDetailNoteHint => 'Escriu una nota per a aquest dia';

  @override
  String get dayDetailUserHoliday => 'Festiu propi';

  @override
  String get dayDetailUserHolidayDefault => 'Festiu propi';

  @override
  String get dayDetailUserHolidayNameHint => 'Nom del festiu';

  @override
  String get dayDetailDuplicate => 'Duplica en un altre dia';

  @override
  String get dayDetailDuplicateHelp => 'Copia en aquest dia';

  @override
  String dayDetailDuplicated(String date) {
    return 'Copiat: $date';
  }

  @override
  String get dayDetailClear => 'Esborra el dia';

  @override
  String get dayDetailCleared => 'Dia esborrat';

  @override
  String get dayDetailMoveUp => 'Puja';

  @override
  String get dayDetailMoveDown => 'Baixa';

  @override
  String dayDetailRemove(String name) {
    return 'Treu $name';
  }

  @override
  String get dayDetailUndo => 'Desfés l’últim canvi d’aquest dia';

  @override
  String dayDetailShiftMenu(String name) {
    return 'Opcions de $name';
  }

  @override
  String get dayDetailChange => 'Canvia';

  @override
  String dayDetailChangeTitle(String name) {
    return 'Canvia $name per…';
  }

  @override
  String get dayDetailChangeHint =>
      'Per canviar un torn per un altre, toca’n el menú.';

  @override
  String get dayDetailMore => 'Més opcions';

  @override
  String get dayMoreExtras => 'Hores extra';

  @override
  String get dayMoreReminder => 'Avís';

  @override
  String get dayMoreAlarm => 'Alarma';

  @override
  String get dayMoreDuplicate => 'Duplica';

  @override
  String get dayMoreClear => 'Esborra';

  @override
  String get dayExtrasTitle => 'Hores extra / He sortit abans';

  @override
  String get dayExtrasOvertime => 'Hores extra';

  @override
  String get dayExtrasEarlyLeave => 'He sortit abans';

  @override
  String get dayExtrasNone => 'Cap';

  @override
  String get dayExtrasHelper =>
      'Sumen o resten a les hores del mes i a l’estimació. Amb 0 es treu.';

  @override
  String dayExtrasMore(String label) {
    return 'Més $label';
  }

  @override
  String dayExtrasLess(String label) {
    return 'Menys $label';
  }

  @override
  String dayExtrasValue(String label, String value) {
    return '$label: $value';
  }

  @override
  String get shiftTypesTitle => 'Els meus torns';

  @override
  String get shiftTypesEditEntry => 'Edita els torns';

  @override
  String get shiftTypesEmptyTitle => 'No tens torns';

  @override
  String get shiftTypesEmptyMessage =>
      'Crea’n el primer per poder-lo pintar al calendari.';

  @override
  String get shiftTypesNew => 'Torn nou';

  @override
  String get shiftTypesNewTitle => 'Torn nou';

  @override
  String get shiftTypesEditTitle => 'Edita el torn';

  @override
  String get shiftTypesNotFound => 'No trobem aquest torn';

  @override
  String get shiftTypesNotFoundMessage =>
      'Potser l’has arxivat. Torna a la llista de torns.';

  @override
  String get shiftTypesArchive => 'Arxiva';

  @override
  String shiftTypesArchiveTitle(String name) {
    return 'Vols arxivar «$name»?';
  }

  @override
  String get shiftTypesArchiveBody =>
      'Ja no sortirà quan pintis. Els dies que ja el fan servir el continuaran mostrant.';

  @override
  String get shiftTypesArchiveConfirm => 'Arxiva';

  @override
  String get shiftTypesDragHandle => 'Arrossega per reordenar';

  @override
  String shiftTypesArchivedSection(int count) {
    return 'Arxivats ($count)';
  }

  @override
  String get shiftTypesArchivedHelp =>
      'Ja no surten quan pintes. Recupera’ls i tornaran a la paleta.';

  @override
  String get shiftTypesRestore => 'Recupera';

  @override
  String shiftTypesRestoreSemantic(String name) {
    return 'Recupera «$name»';
  }

  @override
  String shiftTypesRestored(String name) {
    return 'S’ha recuperat «$name»';
  }

  @override
  String get patternDiscardTitle => 'Vols descartar la seqüència?';

  @override
  String get discardChangesTitle => 'Vols descartar els canvis?';

  @override
  String get discardChangesBody => 'Els canvis sense desar es perdran.';

  @override
  String get discardChangesConfirm => 'Descarta';

  @override
  String get discardChangesKeep => 'Continua editant';

  @override
  String get shiftTypesDiscardTitle => 'Vols descartar els canvis?';

  @override
  String get shiftTypesDiscardBody =>
      'El que has canviat en aquest torn no es desarà.';

  @override
  String get shiftTypesDiscardKeep => 'Continua editant';

  @override
  String get shiftTypesDiscardConfirm => 'Descarta';

  @override
  String get shiftTypesScopeTitle => 'A quins dies afecta el canvi?';

  @override
  String get shiftTypesScopeBody =>
      'Has canviat les hores o els diners d’aquest torn i ja el tens en dies passats.';

  @override
  String get shiftTypesScopeAll => 'Corregeix-ho a tots els dies';

  @override
  String get shiftTypesScopeAllHint =>
      'Era un error: els dies passats també canvien les hores i els diners.';

  @override
  String shiftTypesScopeAllHintSince(String date) {
    return 'Era un error: canvien els dies des del $date, quan vas canviar aquest torn per última vegada. Els anteriors es queden com estan.';
  }

  @override
  String get shiftTypesScopeFromToday => 'Només a partir d’avui';

  @override
  String get shiftTypesScopeFromTodayHint =>
      'Ha canviat la teva jornada o el teu preu: els dies passats es queden com estaven.';

  @override
  String get shiftTypesNoTimes => 'Sense horari';

  @override
  String shiftTypesRatePerHour(String rate) {
    return '$rate/h';
  }

  @override
  String shiftTypesFixedPlusPerShift(String amount) {
    return '+$amount per torn';
  }

  @override
  String get shiftTypesCategoryWork => 'Feina';

  @override
  String get shiftTypesCategoryRest => 'Descans';

  @override
  String get shiftTypesCategoryAbsence => 'Absència';

  @override
  String get shiftTypesNameLabel => 'Nom';

  @override
  String get shiftTypesCodeLabel => 'Codi';

  @override
  String get shiftTypesCodeHelper =>
      'D’1 a 3 caràcters. És el que es veu a cada casella del mes.';

  @override
  String get shiftTypesColorLabel => 'Color';

  @override
  String shiftTypesColorOption(int number, int total) {
    return 'Color $number de $total';
  }

  @override
  String shiftTypesColorOptionNamed(String name, int number, int total) {
    return '$name, $number de $total';
  }

  @override
  String get shiftColorNameOrange => 'Taronja';

  @override
  String get shiftColorNameCoral => 'Corall';

  @override
  String get shiftColorNameIndigo => 'Indi';

  @override
  String get shiftColorNameLightGrey => 'Gris clar';

  @override
  String get shiftColorNameRed => 'Vermell';

  @override
  String get shiftColorNameLilac => 'Lila';

  @override
  String get shiftColorNameGreen => 'Verd';

  @override
  String get shiftColorNameTeal => 'Turquesa';

  @override
  String get shiftColorNameRaspberry => 'Gerd';

  @override
  String get shiftColorNamePink => 'Rosa';

  @override
  String get shiftColorNameTangerine => 'Mandarina';

  @override
  String get shiftColorNameYellow => 'Groc';

  @override
  String get shiftColorNameLime => 'Llima';

  @override
  String get shiftColorNameForest => 'Verd bosc';

  @override
  String get shiftColorNameMint => 'Menta';

  @override
  String get shiftColorNameCyan => 'Cian';

  @override
  String get shiftColorNameSkyBlue => 'Blau cel';

  @override
  String get shiftColorNameBlue => 'Blau';

  @override
  String get shiftColorNameCobalt => 'Cobalt';

  @override
  String get shiftColorNameViolet => 'Violeta';

  @override
  String get shiftColorNamePurple => 'Morat';

  @override
  String get shiftColorNameBrown => 'Marró';

  @override
  String get shiftColorNameGrey => 'Gris';

  @override
  String get shiftColorNameGraphite => 'Grafit';

  @override
  String get shiftTypesColorCurrent => 'Color actual';

  @override
  String get shiftTypesIconLabel => 'Icona';

  @override
  String get shiftTypesIconHelper =>
      'Opcional. Es veu al costat del codi quan hi ha lloc; el codi i el color sempre hi són.';

  @override
  String get shiftTypesIconNone => 'Sense icona';

  @override
  String get shiftTypesIconChoose => 'Tria una icona';

  @override
  String shiftTypesIconCurrent(String name) {
    return 'Icona: $name';
  }

  @override
  String get shiftIconNameSun => 'Sol';

  @override
  String get shiftIconNameMoon => 'Lluna';

  @override
  String get shiftIconNameSunrise => 'Alba';

  @override
  String get shiftIconNameHospital => 'Hospital';

  @override
  String get shiftIconNameAmbulance => 'Ambulància';

  @override
  String get shiftIconNamePolice => 'Policia';

  @override
  String get shiftIconNameFire => 'Bombers';

  @override
  String get shiftIconNameFactory => 'Fàbrica';

  @override
  String get shiftIconNameTruck => 'Camió';

  @override
  String get shiftIconNamePlane => 'Avió';

  @override
  String get shiftIconNameSchool => 'Escola';

  @override
  String get shiftIconNameHome => 'Casa';

  @override
  String get shiftIconNameBeach => 'Platja';

  @override
  String get shiftIconNameBed => 'Llit';

  @override
  String get shiftIconNameStar => 'Estrella';

  @override
  String get shiftIconNameHeart => 'Cor';

  @override
  String get shiftIconNameCoffee => 'Cafè';

  @override
  String get shiftIconNameBook => 'Llibre';

  @override
  String get shiftIconNameMoney => 'Diners';

  @override
  String get shiftIconNameAlert => 'Avís';

  @override
  String get shiftIconNamePhone => 'Telèfon';

  @override
  String get shiftIconNameCar => 'Cotxe';

  @override
  String get shiftIconNameTrain => 'Tren';

  @override
  String get shiftIconNameBus => 'Autobús';

  @override
  String get shiftIconNameShop => 'Botiga';

  @override
  String get shiftIconNameTool => 'Eines';

  @override
  String get shiftIconNameBaby => 'Nadó';

  @override
  String get shiftIconNameSport => 'Esport';

  @override
  String get shiftIconNameParty => 'Festa';

  @override
  String get shiftIconNameMedical => 'Metge';

  @override
  String get shiftTypesColorMore => 'Més colors…';

  @override
  String get shiftTypesColorPickerTitle => 'Tria el teu color';

  @override
  String get shiftTypesColorPickerHelp =>
      'Mira com queda la casella en clar i en fosc. El text s’ajusta sol perquè es llegeixi bé.';

  @override
  String get shiftTypesColorHue => 'To';

  @override
  String get shiftTypesColorSaturation => 'Intensitat';

  @override
  String get shiftTypesColorLightness => 'Lluminositat';

  @override
  String shiftTypesColorHueSpoken(int degrees) {
    return '$degrees graus';
  }

  @override
  String shiftTypesColorPercentSpoken(int percent) {
    return '$percent per cent';
  }

  @override
  String get shiftTypesColorHexLabel => 'Codi hexadecimal';

  @override
  String get shiftTypesColorHexError =>
      'Escriu 6 xifres o lletres de la A a la F, per exemple #1C7ED6.';

  @override
  String get shiftTypesColorUse => 'Usa aquest color';

  @override
  String get shiftTypesCategoryLabel => 'Categoria';

  @override
  String get shiftTypesTimesLabel => 'Horari';

  @override
  String shiftTypesStarts(String time) {
    return 'Comença $time';
  }

  @override
  String shiftTypesEnds(String time) {
    return 'Acaba $time';
  }

  @override
  String get shiftTypesPickStart => 'Hora d’inici';

  @override
  String get shiftTypesPickEnd => 'Hora de final';

  @override
  String shiftTypesDuration(String duration) {
    return 'Dura $duration';
  }

  @override
  String shiftTypesEndsNextDay(String duration) {
    return 'Acaba l’endemà · dura $duration';
  }

  @override
  String get shiftTypesTwentyFourHours =>
      'Dura 24 h: acaba l’endemà a la mateixa hora';

  @override
  String get shiftTypesSplitLabel => 'Torn partit';

  @override
  String get shiftTypesSplitHelper =>
      'Dos trams el mateix dia, amb una pausa al mig que no compta com a treballada.';

  @override
  String get shiftTypesSplitTemplate => 'Fes servir «Partit 09–13 / 17–21»';

  @override
  String get shiftTypesSplitSecondTitle => 'Segon tram';

  @override
  String get shiftTypesPickSecondStart => 'Inici del tram 2';

  @override
  String get shiftTypesPickSecondEnd => 'Final del tram 2';

  @override
  String shiftTypesSplitSummary(String first, String second, String total) {
    return 'Treballes $first i $second: $total en total';
  }

  @override
  String get shiftTypesErrorSplitIncomplete =>
      'Posa quan comença i quan acaba el segon tram, o desactiva el torn partit.';

  @override
  String get shiftTypesErrorSplitStart =>
      'L’hora d’inici del segon tram no és vàlida.';

  @override
  String get shiftTypesErrorSplitDuration =>
      'El segon tram ha de durar entre 1 minut i 24 h.';

  @override
  String get shiftTypesErrorSplitNotAfter =>
      'El segon tram no pot començar just quan acaba el primer: seria un sol tram. Deixa una pausa entre tots dos.';

  @override
  String get shiftTypesErrorSplitTooLong =>
      'Els dos trams i la pausa entre ells no caben en 24 h. Comprova que el segon comença després que acabi el primer.';

  @override
  String get shiftTypesBreakLabel => 'Pausa no pagada';

  @override
  String get shiftTypesBreakUnit => 'min';

  @override
  String get shiftTypesBreakHint => '0 min';

  @override
  String get shiftTypesRateHint => 'Sense preu';

  @override
  String get shiftTypesBreakHelper =>
      'Minuts del torn que no es paguen. Deixa-ho buit si es paga tot.';

  @override
  String shiftTypesPaidHelper(String duration) {
    return 'Es paguen $duration';
  }

  @override
  String get shiftTypesNightLabel => 'Torn de nit';

  @override
  String get shiftTypesNightHelper =>
      'Automàtic compta com a nit les hores entre les 22:00 i les 06:00.';

  @override
  String get shiftTypesNightAuto => 'Automàtic';

  @override
  String get shiftTypesNightAlways => 'Sempre de nit';

  @override
  String get shiftTypesNightNever => 'Mai de nit';

  @override
  String get shiftTypesFixedPlusLabel => 'Plus per torn (opcional)';

  @override
  String get shiftTypesFixedPlusHelper =>
      'Es suma una vegada per cada torn treballat.';

  @override
  String get shiftTypesFixedPlusHint => 'Sense plus';

  @override
  String get shiftTypesRateLabel => 'Preu per hora (opcional)';

  @override
  String get shiftTypesRateHelper =>
      'Per calcular quant guanyes al resum del mes.';

  @override
  String shiftTypesRateUnit(String symbol) {
    return '$symbol/h';
  }

  @override
  String get shiftTypesPreviewLabel => 'Així es veurà al mes';

  @override
  String get shiftTypesPreviewLight => 'Clar';

  @override
  String get shiftTypesPreviewDark => 'Fosc';

  @override
  String shiftTypesPreviewContrast(String ratio) {
    return 'Contrast $ratio:1';
  }

  @override
  String get shiftTypesErrorCodeEmpty => 'Escriu un codi d’1 a 3 caràcters';

  @override
  String get shiftTypesErrorCodeTooLong =>
      'El codi admet fins a 3 caràcters, sense emojis ni espais';

  @override
  String shiftTypesErrorCodeTaken(String name) {
    return 'Aquest codi ja el fa servir «$name»';
  }

  @override
  String get shiftTypesErrorNameEmpty => 'Posa un nom al torn';

  @override
  String get shiftTypesErrorBreak => 'La pausa ha de ser més curta que el torn';

  @override
  String get shiftTypesErrorRate => 'Escriu un import vàlid, per exemple 12,50';

  @override
  String get paintFab => 'Pinta';

  @override
  String get paintHeader => 'Pintant';

  @override
  String paintHeaderShift(String name, String times) {
    return '$name · $times';
  }

  @override
  String get paintDone => 'Fet';

  @override
  String get paintDouble => 'Dobla';

  @override
  String get paintEraser => 'Esborra';

  @override
  String get paintToolsLabel => 'Eines per pintar';

  @override
  String get paintModeReplace => 'Canvia el torn';

  @override
  String get paintModeAdd => 'Afegeix un altre torn';

  @override
  String get paintModeAddSpoken => 'Afegeix un altre torn (doblar)';

  @override
  String paintHeaderMode(String header, String mode) {
    return '$header · $mode';
  }

  @override
  String get paintPreviewTitle => 'En tocar un dia';

  @override
  String get paintPreviewTitleDouble => 'En tocar un dia (doblar)';

  @override
  String get paintPreviewReplace => 'Substitueix el que hi hagi';

  @override
  String get paintPreviewAdd => 'S’afegeix al que ja hi ha';

  @override
  String get paintPreviewErase => 'Deixa el dia buit';

  @override
  String get paintPreviewEmpty => 'buit';

  @override
  String paintPreviewSpoken(
    String title,
    String before,
    String after,
    String effect,
  ) {
    return '$title: $before passa a $after. $effect';
  }

  @override
  String paintPreviewSpokenTimes(
    String title,
    String before,
    String after,
    String times,
    String effect,
  ) {
    return '$title: $before passa a $after, $times. $effect';
  }

  @override
  String paintToolSpoken(String name, String times) {
    return '$name, $times';
  }

  @override
  String get selectionHeader => 'Selecció';

  @override
  String get selectionHint =>
      'Toca els dies o mantén premut i arrossega per triar-ne diversos';

  @override
  String selectionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies',
      one: '1 dia',
      zero: 'Cap dia',
    );
    return '$_temp0';
  }

  @override
  String get selectionBarLabel => 'Accions per als dies triats';

  @override
  String get selectionSetShift => 'Posa torn…';

  @override
  String get selectionDouble => 'Dobla amb…';

  @override
  String get selectionClear => 'Esborra';

  @override
  String get selectionReset => 'Torna a la rotació';

  @override
  String get selectionCopy => 'Copia';

  @override
  String get selectionCut => 'Retalla';

  @override
  String get selectionPaste => 'Enganxa';

  @override
  String get selectionRepeat => 'Repeteix…';

  @override
  String get selectionNote => 'Nota…';

  @override
  String get selectionCancel => 'Cancel·la';

  @override
  String get selectionCellSelected => 'triat';

  @override
  String get selectionSetShiftTitle => 'Posa torn';

  @override
  String get selectionSetShiftHelp => 'Substitueix els torns dels dies triats.';

  @override
  String get selectionDoubleTitle => 'Afegeix un segon torn';

  @override
  String get selectionDoubleHelp =>
      'Afegeix el torn als que ja tinguin els dies triats.';

  @override
  String get selectionNoteTitle => 'Nota per als dies triats';

  @override
  String get selectionNoteHint => 'La mateixa nota a tots els dies';

  @override
  String get selectionNoteSave => 'Desa la nota';

  @override
  String get selectionNoteRemove => 'Treu les notes';

  @override
  String get selectionPasteTitle => 'Enganxa dies';

  @override
  String selectionPasteSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’enganxen $count dies',
      one: 'S’enganxa 1 dia',
    );
    return '$_temp0 a partir de: $date.';
  }

  @override
  String selectionPasteReach(String from, String to) {
    return 'S’enganxarà de $from a $to.';
  }

  @override
  String get selectionPasteReplaces =>
      'Els torns d’aquests dies se substitueixen. Ho podràs desfer.';

  @override
  String get selectionIncludeNotes => 'Inclou les notes';

  @override
  String get selectionIncludeNotesHelp =>
      'Les notes dels dies copiats substitueixen les que hi hagi al destí.';

  @override
  String get selectionCutNotesMove =>
      'En retallar, les notes es mouen amb els dies.';

  @override
  String get selectionPasteConfirm => 'Enganxa';

  @override
  String get selectionRepeatTitle => 'Repeteix els dies triats';

  @override
  String selectionRepeatTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vegades',
      one: '1 vegada',
    );
    return '$_temp0';
  }

  @override
  String get selectionRepeatLess => 'Una vegada menys';

  @override
  String get selectionRepeatMore => 'Una vegada més';

  @override
  String selectionRepeatPreview(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Canvia $count dies més, fins a: $date.',
      one: 'Canvia 1 dia més, fins a: $date.',
    );
    return '$_temp0';
  }

  @override
  String get selectionRepeatConfirm => 'Repeteix';

  @override
  String selectionChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies canviats',
      one: '1 dia canviat',
    );
    return '$_temp0';
  }

  @override
  String get selectionNothingChanged => 'Aquests dies ja estaven així';

  @override
  String selectionCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies copiats',
      one: '1 dia copiat',
    );
    return '$_temp0. Tria el dia d’inici i toca Enganxa.';
  }

  @override
  String selectionCutDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies retallats',
      one: '1 dia retallat',
    );
    return '$_temp0. Tria el dia d’inici i toca Enganxa.';
  }

  @override
  String selectionPasted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies enganxats',
      one: '1 dia enganxat',
    );
    return '$_temp0';
  }

  @override
  String selectionRepeated(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '$times vegades',
      one: '1 vegada',
    );
    return 'Repetit $_temp0';
  }

  @override
  String get selectionRunsTitle => 'Les meves rotacions';

  @override
  String get selectionRunsSubtitle => 'Acaba o treu un patró d’un cop';

  @override
  String get selectionRunsEmptyTitle => 'Sense rotacions';

  @override
  String get selectionRunsEmptyMessage =>
      'Aplica un patró i la teva primera rotació apareixerà aquí.';

  @override
  String selectionRunsRange(String from, String to) {
    return 'De $from a $to';
  }

  @override
  String selectionRunsOpenEnded(String from) {
    return 'Des de $from, sense data de final';
  }

  @override
  String selectionRunsStep(int day) {
    return 'Comença al dia $day del cicle';
  }

  @override
  String get selectionRunsActive => 'En curs';

  @override
  String get selectionRunsFuture => 'Encara no ha començat';

  @override
  String get selectionRunsEnded => 'Acabada';

  @override
  String get selectionRunsEnd => 'Acaba aquí';

  @override
  String get selectionRunsEndHelp => 'Primer dia sense la rotació';

  @override
  String selectionRunsEndDone(String date) {
    return 'La rotació acaba: $date';
  }

  @override
  String get selectionRunsDelete => 'Elimina';

  @override
  String selectionRunsDeleteTitle(String name) {
    return 'Vols eliminar $name?';
  }

  @override
  String get selectionRunsDeleteBody =>
      'Es treu de tot el calendari. Els dies que vas canviar a mà i les notes es queden com estan. Ho podràs desfer.';

  @override
  String get selectionRunsDeleted => 'Rotació eliminada';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaOpenTooltip => 'Agenda de notes';

  @override
  String get agendaSearchHint => 'Cerca en notes i torns';

  @override
  String get agendaSearchHintShort => 'Cerca';

  @override
  String get agendaModeNotes => 'Notes';

  @override
  String get agendaModeShifts => 'Torns';

  @override
  String get agendaSearchScope =>
      'Cerca en totes les teves notes i festius propis, i en els torns des de fa un any fins d’aquí a un any. També entén dates: 15/10 o 15 oct.';

  @override
  String get agendaSearchClear => 'Esborra la cerca';

  @override
  String get agendaEmptyTitle => 'Sense notes properes';

  @override
  String get agendaEmptyMessage =>
      'Les notes i els festius propis dels propers dies apareixeran aquí.';

  @override
  String get agendaNoResultsTitle => 'No s’ha trobat res';

  @override
  String agendaNoResultsMessage(String query) {
    return 'No hi ha notes ni torns que coincideixin amb «$query».';
  }

  @override
  String agendaHoliday(String name) {
    return 'Festiu: $name';
  }

  @override
  String agendaTruncated(int count) {
    return 'Es mostren els primers $count resultats. Escriu alguna cosa més per afinar.';
  }

  @override
  String agendaResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultats',
      one: '1 resultat',
    );
    return '$_temp0';
  }

  @override
  String agendaSemanticsNote(String note) {
    return 'nota: $note';
  }

  @override
  String get patternButton => 'Patró';

  @override
  String get patternTitle => 'Aplica un patró';

  @override
  String patternStepOf(int current, int total) {
    return 'Pas $current de $total';
  }

  @override
  String get patternStepChoose => 'Tria un patró';

  @override
  String get patternStepStart => 'Quan comences?';

  @override
  String get patternStepEnd => 'Fins quan?';

  @override
  String get patternNext => 'Següent';

  @override
  String get patternBack => 'Enrere';

  @override
  String get patternApply => 'Aplica';

  @override
  String get patternApplied => 'Patró aplicat';

  @override
  String get patternApplyFailed => 'No s’ha pogut aplicar el patró';

  @override
  String patternFromDay(String date) {
    return 'Des de $date';
  }

  @override
  String get patternGroupHealth => 'Sanitat';

  @override
  String get patternGroupPolice => 'Policia i Guàrdia Civil';

  @override
  String get patternGroupFirefighters => 'Bombers';

  @override
  String get patternGroupIndustry => 'Indústria';

  @override
  String get patternGroupSecurity => 'Seguretat';

  @override
  String get patternGroupOther => 'Altres';

  @override
  String get patternGroupMine => 'Els meus patrons';

  @override
  String patternGroupTypical(String shift) {
    return 'Comencen per: $shift';
  }

  @override
  String patternGroupIncluding(String shift) {
    return 'Inclouen: $shift';
  }

  @override
  String patternCycleDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get patternCreateOwn => 'Crea el meu';

  @override
  String get patternCreateOwnHint => 'Munta la teva seqüència dia a dia';

  @override
  String get patternBuilderBack => 'Tria un patró de la llista';

  @override
  String get patternBuilderName => 'Nom del patró';

  @override
  String get patternBuilderDefaultName => 'El meu patró';

  @override
  String get patternBuilderSequence => 'La teva seqüència';

  @override
  String get patternBuilderEmpty =>
      'Toca els torns de sota per anar afegint dies.';

  @override
  String get patternBuilderSameDay => 'Diversos torns en un dia';

  @override
  String get patternBuilderSameDayHint =>
      'Activat: cada torn que toquis se suma a l’últim dia de la seqüència, en lloc de crear un dia nou.';

  @override
  String get patternBuilderRemoveLast => 'Treu l’últim';

  @override
  String get patternBuilderClearCycle => 'Buida el cicle';

  @override
  String patternBuilderAdd(String name) {
    return 'Afegeix $name';
  }

  @override
  String get patternStartLabel => 'Dia d’inici';

  @override
  String get dateSheetStartHint =>
      'El dia en què va començar el teu cicle actual';

  @override
  String get dateSheetLastMonday => 'Dilluns passat';

  @override
  String get dateSheetChooseMonth => 'Tria el mes';

  @override
  String get dateSheetShowDays => 'Mostra els dies';

  @override
  String get dateSheetPreviousYear => 'Any anterior';

  @override
  String get dateSheetNextYear => 'Any següent';

  @override
  String patternSuggestedStart(String weekday) {
    return 'Aquest patró sol començar un $weekday.';
  }

  @override
  String get patternWeekdayMonday => 'dilluns';

  @override
  String get patternWeekdayTuesday => 'dimarts';

  @override
  String get patternWeekdayWednesday => 'dimecres';

  @override
  String get patternWeekdayThursday => 'dijous';

  @override
  String get patternWeekdayFriday => 'divendres';

  @override
  String get patternWeekdaySaturday => 'dissabte';

  @override
  String get patternWeekdaySunday => 'diumenge';

  @override
  String get patternOffsetTitle => 'En quin dia del cicle ets aquell dia?';

  @override
  String patternOffsetHelp(String date) {
    return 'Toca el dia del patró que et toca el $date.';
  }

  @override
  String get patternStartShiftTitle => 'Quin torn et toca aquell dia?';

  @override
  String patternStartShiftHelp(String date) {
    return 'El $date. Tria el torn; si es repeteix al cicle, després tries quin.';
  }

  @override
  String patternStartOccurrenceTitle(String shift) {
    return '$shift es repeteix: quin dia et toca?';
  }

  @override
  String get patternStartOccurrenceHelp =>
      'Compta des del primer dels dies seguits.';

  @override
  String get patternShowCycle => 'Mostra el cicle complet';

  @override
  String get patternHideCycle => 'Amaga el cicle complet';

  @override
  String patternOccurrenceInRun(int position, int count) {
    return 'Dia $position de $count';
  }

  @override
  String patternOccurrenceInRunAfter(int position, int count, String previous) {
    return 'Dia $position de $count, després de $previous';
  }

  @override
  String patternOccurrenceAfter(String previous) {
    return 'Després de $previous';
  }

  @override
  String patternOccurrenceRun(int run, String label) {
    return 'Tanda $run · $label';
  }

  @override
  String patternOffsetThatDay(String shifts) {
    return 'Aquell dia et toca: $shifts';
  }

  @override
  String patternChipDay(int day, String shifts) {
    return 'Dia $day: $shifts';
  }

  @override
  String get patternEndNever => 'Sense final';

  @override
  String get patternEndNeverHint => 'Es repeteix fins que el canviïs.';

  @override
  String get patternEndUntil => 'Fins a una data';

  @override
  String get patternEndUntilHint =>
      'Després d’aquesta data torna el que tenies.';

  @override
  String get patternUntilLabel => 'Últim dia';

  @override
  String get patternOverridesTitle => 'Dies que ja has canviat a mà';

  @override
  String get patternOverridesKeep => 'Respecta els dies que ja he canviat a mà';

  @override
  String get patternOverridesKeepHint =>
      'Els teus canvis es queden; el patró omple la resta.';

  @override
  String get patternOverridesReplace => 'Substitueix-los pel patró';

  @override
  String get patternOverridesReplaceHint =>
      'S’esborren els teus canvis a mà d’aquestes dates. Les notes es queden.';

  @override
  String get patternPreviewTitle => 'Així quedarà';

  @override
  String get patternPreviewNone => 'Tria un patró per veure com queda.';

  @override
  String patternPreviewPostNight(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sortint automàtic: $count dies després d’una nit.',
      one: 'Sortint automàtic: 1 dia després d’una nit.',
    );
    return '$_temp0';
  }

  @override
  String get patternPickBanner => 'Toca el dia en què comença el patró';

  @override
  String get onboardingSkip => 'Omet';

  @override
  String get onboardingNext => 'Següent';

  @override
  String get onboardingContinue => 'Continua';

  @override
  String get onboardingChooseTitle => 'Com comences el teu quadrant?';

  @override
  String get onboardingChooseHelp =>
      'Tria una manera. En menys d’un minut tindràs el mes a punt, i després el pots canviar quan vulguis.';

  @override
  String get onboardingPathImport => 'Importa els meus torns';

  @override
  String get onboardingPathImportHint =>
      'Des del calendari del mòbil, un fitxer .ics o CSV, o una còpia de LRHSoft.';

  @override
  String get onboardingPathRotation => 'Fes servir una rotació';

  @override
  String get onboardingPathRotationHint =>
      'Tria un cicle (matins, tardes, nits, sortint…) o crea el teu i s’omple sol, mes rere mes.';

  @override
  String get onboardingPathRotationTag => 'Si el teu torn es repeteix';

  @override
  String get onboardingPathPaint => 'Pinta a mà';

  @override
  String get onboardingPathPaintHint =>
      'Tria un torn i arrossega pels dies. Per quan cada mes és diferent.';

  @override
  String get onboardingChooseLater =>
      'Després et preguntem el país per marcar els festius. Ho pots ometre.';

  @override
  String get onboardingRestore => 'Recupera una còpia de seguretat';

  @override
  String get onboardingOptional => 'Opcional';

  @override
  String onboardingProgress(int current, int total) {
    return 'Pas $current de $total';
  }

  @override
  String get onboardingProfessionTitle => 'A què et dediques?';

  @override
  String get onboardingProfessionHelp =>
      'Només per deixar-te els horaris típics de la teva feina. Ho pots canviar quan vulguis.';

  @override
  String get onboardingProfessionNursing => 'Infermeria, TCAI i zeladors';

  @override
  String get onboardingProfessionNursingHint =>
      'M 08–15, T 15–22, N 22–08 i sortint';

  @override
  String get onboardingProfessionMedicine => 'Medicina (guàrdies)';

  @override
  String get onboardingProfessionMedicineHint =>
      'Matí, guàrdia de 24 h i sortint';

  @override
  String get onboardingProfessionPolice => 'Policia i Guàrdia Civil';

  @override
  String get onboardingProfessionPoliceHint => 'M 07–15, T 15–23 i N 23–07';

  @override
  String get onboardingProfessionFirefighters => 'Bombers';

  @override
  String get onboardingProfessionFirefightersHint =>
      'Guàrdia de 24 h i descansos llargs';

  @override
  String get onboardingProfessionIndustry => 'Indústria';

  @override
  String get onboardingProfessionIndustryHint =>
      'Torns rotatius: M 06–14, T 14–22 i N 22–06';

  @override
  String get onboardingProfessionSecurity => 'Seguretat privada';

  @override
  String get onboardingProfessionSecurityHint =>
      'Torns de 12 h, de dia i de nit';

  @override
  String get onboardingProfessionHospitality => 'Hostaleria i comerç';

  @override
  String get onboardingProfessionHospitalityHint => 'M 08–16 i T 16–00';

  @override
  String get onboardingProfessionOther => 'Altres';

  @override
  String get onboardingProfessionOtherHint =>
      'Comences amb els torns de sempre';

  @override
  String get onboardingProfessionNursingAbroad => 'Infermeria i sanitat';

  @override
  String get onboardingProfessionNursingAbroadHint =>
      'M 08–15, T 15–22 i N 22–08';

  @override
  String get onboardingProfessionPoliceAbroad => 'Policia';

  @override
  String get onboardingProfessionSecurityAbroad => 'Seguretat';

  @override
  String get onboardingProfessionHospitalityAbroad => 'Hostaleria';

  @override
  String get onboardingProfessionIndustryAbroadHint =>
      'Torns rotatius: M 06–14, T 14–22 i N 22–06';

  @override
  String get onboardingProfessionCommerce => 'Comerç';

  @override
  String get onboardingProfessionCommerceHint => 'M 09–15 i T 15–21';

  @override
  String get onboardingProfessionTransport => 'Transport';

  @override
  String get onboardingProfessionTransportHint => 'M 06–14, T 14–22 i N 22–06';

  @override
  String get onboardingPlaceTitle => 'On treballes?';

  @override
  String get onboardingPlaceHelp =>
      'Per marcar-te al calendari els festius de la teva comunitat i del teu municipi.';

  @override
  String get onboardingPlaceHelpAbroad =>
      'Per marcar-te al calendari els festius oficials del teu país.';

  @override
  String get onboardingCountryLabel => 'País';

  @override
  String get onboardingCountrySheetTitle => 'El teu país';

  @override
  String get onboardingRegionLabel => 'Comunitat';

  @override
  String get onboardingRegionPick => 'Tria la comunitat';

  @override
  String get onboardingRegionSheetTitle => 'La teva comunitat';

  @override
  String get onboardingMunicipalityLabel => 'Municipi (opcional)';

  @override
  String get onboardingMunicipalityPick => 'Cerca el municipi';

  @override
  String get onboardingMunicipalityNeedsRegion => 'Tria abans la comunitat';

  @override
  String get onboardingMunicipalitySheetTitle => 'El teu municipi';

  @override
  String get onboardingMunicipalitySearch => 'Escriu el nom';

  @override
  String get onboardingMunicipalityNone => 'Cap municipi no es diu així';

  @override
  String get onboardingMunicipalityClear => 'Treu el municipi';

  @override
  String get onboardingLocalHolidaysMissing =>
      'Els festius locals del teu municipi els pots afegir tu en dos tocs.';

  @override
  String onboardingLocalHolidaysMissingYear(String year) {
    return 'Els festius locals del $year del teu municipi encara no han sortit: afegeix-los tu en dos tocs o espera una actualització.';
  }

  @override
  String onboardingCountryNoData(String country) {
    return 'Encara no tenim els festius oficials de $country. Pots afegir els teus a Configuració › Festius.';
  }

  @override
  String get onboardingCountryNone =>
      'Sense festius oficials. Pots afegir els teus a Configuració › Festius.';

  @override
  String onboardingCountryIncluded(String country) {
    return 'Marcarem al teu calendari els festius oficials de $country. Pots afegir els teus a Configuració › Festius.';
  }

  @override
  String get onboardingRotationTitle => 'Com és la teva rotació?';

  @override
  String get onboardingRotationHelp =>
      'Per continuar, tria la teva rotació o crea un cicle. Després tries quan comença.';

  @override
  String get onboardingRotationTypical => 'El més habitual a la teva feina';

  @override
  String get onboardingRotationOthers => 'Altres rotacions';

  @override
  String get onboardingRotationAll => 'Rotacions';

  @override
  String get onboardingOwnCycle => 'Crea el meu cicle';

  @override
  String get onboardingOwnCycleHint => 'Munta el teu cicle dia a dia';

  @override
  String get onboardingOwnCycleAnother => 'Crea un altre cicle';

  @override
  String get onboardingOwnCycleNotHere =>
      'No hi és, la teva? Crea el meu cicle';

  @override
  String get onboardingOwnCycleAdjust => 'Ajusta';

  @override
  String get onboardingOwnCycleTitle => 'El teu cicle';

  @override
  String get onboardingOwnCycleUse => 'Fes servir aquest cicle';

  @override
  String get onboardingOwnCycleHours =>
      'Les hores les canvies després a Configuració › Els meus torns.';

  @override
  String get onboardingOwnCycleName => 'El meu cicle';

  @override
  String get onboardingByHand => 'Ho pinto a mà';

  @override
  String get onboardingByHandHint =>
      'Sense rotació: pintes tu els dies al calendari.';

  @override
  String get onboardingStartTitle => 'Quan comences?';

  @override
  String get onboardingStartHelp =>
      'Digues des de quin dia compta i en quin punt del cicle ets aquell dia.';

  @override
  String get onboardingImportTitle => 'Vens d’una altra app?';

  @override
  String get onboardingImportBody =>
      'Si ja portaves els torns a LRHSoft (Shifter), Supershift o una altra app, porta’ls des de la seva còpia, el calendari del mòbil o un fitxer. També ho pots fer més tard, a Configuració.';

  @override
  String get onboardingReadyTitle => 'Tot a punt';

  @override
  String get onboardingReadyBody =>
      'El teu calendari està preparat. Tot això ho pots canviar quan vulguis a Configuració.';

  @override
  String onboardingReadyProfession(String name) {
    return 'Feina: $name';
  }

  @override
  String onboardingReadyPlace(String place) {
    return 'Festius: $place';
  }

  @override
  String onboardingReadyRotation(String name, String date) {
    return 'Rotació: $name, des de $date';
  }

  @override
  String onboardingReadyOffset(int day, String shifts) {
    return 'Comences al dia $day del cicle ($shifts)';
  }

  @override
  String get onboardingReadyByHand => 'Rotació: la pintes tu a mà';

  @override
  String get onboardingReadyNoOfficialHolidays =>
      'Festius: només els que afegeixis tu';

  @override
  String get onboardingReadyNothing =>
      'No has triat res, així que comences amb el calendari en blanc.';

  @override
  String get onboardingReadySaveFailed =>
      'No s’ha pogut desar tot. Revisa els torns i els festius a Configuració.';

  @override
  String get onboardingOpenCalendar => 'Mostra el meu calendari';

  @override
  String get onboardingTipTitle => 'Pinta el mes en un moment';

  @override
  String get onboardingTipBody =>
      'Toca Pinta, tria un torn i arrossega pels dies. Amb el botó Patró repeteixes una rotació sencera d’un cop.';

  @override
  String get onboardingTipDismiss => 'Entesos';

  @override
  String get onboardingTipClose => 'Tanca el consell';

  @override
  String get paintScrollUp => 'Pujar pel mes';

  @override
  String get paintScrollDown => 'Baixar pel mes';

  @override
  String get monthTipPaint => 'Tria un torn i arrossega.';

  @override
  String get postNightAutoTitle => 'Sortint automàtic';

  @override
  String get postNightAutoHelp =>
      'Després d’una nit, l’endemà passa a Sortint si estava buit o lliure.';

  @override
  String get yearTitle => 'Vista anual';

  @override
  String get yearOpenTooltip => 'Mostra l’any';

  @override
  String get yearPrevious => 'Any anterior';

  @override
  String get yearNext => 'Any següent';

  @override
  String get yearShare => 'Comparteix com a imatge';

  @override
  String yearShareSubject(int year) {
    return 'Els meus torns del $year';
  }

  @override
  String get yearShareFailed => 'No s’ha pogut compartir la imatge';

  @override
  String yearImageTitle(int year) {
    return 'Els meus torns $year';
  }

  @override
  String get yearMonthEmpty => 'sense torns';

  @override
  String get yearLegendTitle => 'Torns de l’any';

  @override
  String get yearLegendEmpty => 'Aquest any no té torns.';

  @override
  String yearLegendDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get yearLegendHoliday => 'Festiu';

  @override
  String get summaryTitle => 'Resum';

  @override
  String get summaryOpenTooltip => 'Resum del mes';

  @override
  String get summaryModeMonth => 'Mes';

  @override
  String get summaryModeYear => 'Any';

  @override
  String get summaryModeRange => 'Dates…';

  @override
  String get summaryRangeFrom => 'Des de';

  @override
  String get summaryRangeTo => 'Fins a';

  @override
  String get summaryRangePrevious => 'Període anterior';

  @override
  String get summaryRangeNext => 'Període següent';

  @override
  String summaryRangeDays(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies en total',
      one: '1 dia en total',
    );
    return '$_temp0. Pots triar-ne fins a $max.';
  }

  @override
  String summaryRangeClamped(int max) {
    return 'El màxim són $max dies: hem escurçat la data final.';
  }

  @override
  String summaryRangePreviousName(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'els $days dies anteriors',
      one: 'el dia anterior',
    );
    return '$_temp0';
  }

  @override
  String get summaryRangeEmptyTitle => 'Sense torns en aquestes dates';

  @override
  String get summaryRangeEmptyBody =>
      'Tria unes altres dates o pinta torns al calendari.';

  @override
  String get summaryRangeNoteMidnight =>
      'Les hores d’un torn que passa la mitjanit es compten el dia que comença, també si és l’últim dia de les dates.';

  @override
  String get summaryEmptyTitle => 'Sense torns aquest mes';

  @override
  String get summaryEmptyBody =>
      'Pinta torns al calendari i aquí veuràs les hores i l’estimació.';

  @override
  String get summaryHoursWorked => 'Hores treballades';

  @override
  String get summaryHoursPlanned => 'Hores previstes';

  @override
  String summaryWorkedToDate(String hours) {
    return '$hours treballades fins ahir';
  }

  @override
  String get summaryShiftsWorked => 'Torns treballats';

  @override
  String summaryShiftsPlannedRest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'i $count previstos',
      one: 'i 1 previst',
    );
    return '$_temp0';
  }

  @override
  String get summaryTypesPeriodTotal => 'Total del període, amb el previst';

  @override
  String get summaryNightHours => 'Hores nocturnes';

  @override
  String get summaryRestDays => 'Dies lliures';

  @override
  String get summaryAbsences => 'Absències';

  @override
  String get summaryHolidayHours => 'Hores en festiu';

  @override
  String summaryHolidayDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count torns en festiu',
      one: '1 torn en festiu',
    );
    return '$_temp0';
  }

  @override
  String get summaryOvertime => 'Hores extra';

  @override
  String get summaryEarlyLeave => 'Sortides anticipades';

  @override
  String summaryExtrasPay(String amount) {
    return '$amount a l’estimació';
  }

  @override
  String get summaryExtrasNoRate =>
      'Hi ha hores extra o sortides en dies sense un torn amb preu per hora: no són a l’estimació.';

  @override
  String get summaryNoteExtras =>
      'Hores extra i sortides anticipades: les que anotes a cada dia. Les extra sumen i les sortides resten de les hores treballades (un dia no baixa de 0 h). La sortida retalla el final de l’últim torn del dia i les extra van just després: així compten també en les nocturnes i en festiu. Es valoren al preu per hora del primer torn amb preu d’aquell dia.';

  @override
  String summaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String summaryShifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count torns',
      one: '1 torn',
    );
    return '$_temp0';
  }

  @override
  String summaryNightOf(String hours) {
    return '$hours nocturnes';
  }

  @override
  String get summaryNoTimes => 'sense horari';

  @override
  String get summaryNoRate => 'sense preu';

  @override
  String get summaryGroupWork => 'Torns de feina';

  @override
  String get summaryGroupRest => 'Descansos';

  @override
  String get summaryEstimateTitle => 'Ingressos estimats';

  @override
  String get summaryFixedPluses => 'Plusos';

  @override
  String summaryFixedPlusCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count torns',
      one: '1 torn',
    );
    return '$_temp0';
  }

  @override
  String get summaryNightPlus => 'Plus nocturn';

  @override
  String get summaryHolidayPlus => 'Plus festiu';

  @override
  String get summaryEstimateNote => 'Estimació, abans d’impostos';

  @override
  String get summaryEstimateNone =>
      'Posa el preu per hora o el plus per torn a Els meus torns per veure l’estimació.';

  @override
  String summaryEstimateMissing(String types) {
    return 'No inclou el pagament per hora de $types: sense preu.';
  }

  @override
  String get summaryRateAction => 'Posa preus a Els meus torns';

  @override
  String summaryDelta(String delta, String month) {
    return '$delta respecte a $month';
  }

  @override
  String summaryDeltaSame(String month) {
    return 'Les mateixes hores que a $month';
  }

  @override
  String summaryDeltaNone(String month) {
    return 'Sense torns a $month per comparar';
  }

  @override
  String get summaryNotesTitle => 'Com es compta';

  @override
  String get summaryNoteMidnight =>
      'Les hores d’un torn que passa la mitjanit es compten el dia i el mes que comença.';

  @override
  String get summaryNoteNight =>
      'Nocturnes: de 22:00 a 06:00, tret que marquis una altra cosa al torn.';

  @override
  String get summaryNoteDst =>
      'Són hores de rellotge: la nit del canvi d’hora no s’ajusta a 7 o 9 hores.';

  @override
  String get summaryNoteNoTimes =>
      'Els torns sense horari compten com a torn, però no sumen hores.';

  @override
  String get summaryNoteHoliday =>
      'Hores en festiu: les que cauen en un festiu de la teva comunitat i municipi, també si el torn passa la mitjanit.';

  @override
  String get summaryNoteHolidayHidden =>
      'Hores en festiu: aquesta línia només apareix quan hi ha hores en un festiu de la teva comunitat i municipi; si no n’hi ha cap, no es mostra.';

  @override
  String get summaryNoteTense =>
      'Treballades: els dies anteriors a avui. Previstes: d’avui endavant, segons el teu quadrant.';

  @override
  String get summaryNoteGoal =>
      'Objectiu: en un mes compta la dotzena part de l’anual; en un any, el mensual per 12; en unes dates, la part dels seus dies. La diferència suma les treballades i les previstes.';

  @override
  String summaryNoteClosingDay(int day) {
    return 'Mes de nòmina: amb el dia de tancament el $day, cada mes va de l’endemà del dia $day del mes anterior fins al dia $day (o fins a l’últim dia, si el mes és més curt). Les hores, els diners, l’objectiu i el límit d’hores extra es compten així.';
  }

  @override
  String get summaryGoalTitle => 'Objectiu d’hores';

  @override
  String get summaryGoalAdd => 'Fixa un objectiu d’hores';

  @override
  String get summaryGoalEdit => 'Canvia l’objectiu';

  @override
  String get summaryGoalTarget => 'Objectiu';

  @override
  String get summaryGoalDone => 'Treballades';

  @override
  String get summaryGoalPlanned => 'Previstes';

  @override
  String summaryGoalShort(String hours) {
    return 'Et falten $hours';
  }

  @override
  String summaryGoalShortPlanned(String hours) {
    return 'Amb el que hi ha previst, et falten $hours';
  }

  @override
  String summaryGoalOver(String hours) {
    return 'Portes $hours de més';
  }

  @override
  String summaryGoalOverPlanned(String hours) {
    return 'Amb el que hi ha previst, $hours de més';
  }

  @override
  String get summaryGoalMet => 'Just l’objectiu';

  @override
  String get summaryGoalMetPlanned =>
      'Amb el que hi ha previst, just l’objectiu';

  @override
  String get summaryGoalPerMonth => 'Objectiu mensual';

  @override
  String get summaryGoalPerYear => 'Objectiu anual';

  @override
  String summaryGoalFromYear(String goal) {
    return '$goal per any, entre 12';
  }

  @override
  String summaryGoalFromMonth(String goal) {
    return '$goal per mes, per 12';
  }

  @override
  String summaryGoalRangeFromYear(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '1 dia',
    );
    return '$goal per any, la part de $_temp0';
  }

  @override
  String summaryGoalRangeFromMonth(String goal, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '1 dia',
    );
    return '$goal per mes per 12, la part de $_temp0';
  }

  @override
  String get summaryGoalChoiceYear => 'Per any';

  @override
  String get summaryGoalChoiceMonth => 'Per mes';

  @override
  String get summaryGoalHoursYear => 'Hores per any';

  @override
  String get summaryGoalHoursMonth => 'Hores per mes';

  @override
  String get summaryGoalHelpYear =>
      'Per exemple, 1.642 h, una jornada anual habitual. Mira la del teu conveni. Cada mes compta la dotzena part.';

  @override
  String get summaryGoalHelpMonth =>
      'Per exemple, 140 h. A l’any compta 12 vegades.';

  @override
  String get summaryGoalUnit => 'h';

  @override
  String summaryGoalInvalid(int max) {
    return 'Escriu entre 1 i $max hores.';
  }

  @override
  String get summaryGoalRemove => 'Treu l’objectiu';

  @override
  String get summaryGoalSaveFailed => 'No s’ha pogut desar l’objectiu.';

  @override
  String get summaryHowTitle => 'Com vaig?';

  @override
  String get summaryHowWorked => 'treballades';

  @override
  String get summaryHowWorkedToDate => 'treballades fins ahir';

  @override
  String get summaryHowPlanned => 'previstes';

  @override
  String summaryHowPlannedRest(String hours, String date) {
    return 'i $hours previstes fins al $date';
  }

  @override
  String summaryHowBarLabel(String worked, String planned) {
    return '$worked treballades, $planned previstes';
  }

  @override
  String get summaryBreakdownTitle => 'Detall';

  @override
  String get summaryAbsencesNone => 'Cap';

  @override
  String get summaryEstimateNoPrices => 'Sense preus';

  @override
  String get summaryYearEmpty => 'Aquest any no té torns.';

  @override
  String get summaryYearHint => 'Toca un mes per veure’n el detall.';

  @override
  String get summaryYearHintPlanned =>
      'El «+» separa el que has treballat (fins ahir) del previst (d’avui endavant). Les nocturnes i l’estimat compten tot el mes.';

  @override
  String get summaryYearHeaderMonth => 'Mes';

  @override
  String get summaryYearHeaderShifts => 'Torns';

  @override
  String get summaryYearHeaderHours => 'Hores';

  @override
  String get summaryYearHeaderNight => 'Noct.';

  @override
  String get summaryYearHeaderEstimate => 'Estimat';

  @override
  String get summaryYearTotal => 'Total';

  @override
  String summaryYearEstimated(String amount) {
    return '$amount estimat';
  }

  @override
  String get summaryYearMonthEmpty => 'Sense torns';

  @override
  String get summaryYearRowTitle => 'Hores i estimació';

  @override
  String get summaryYearRowBody => 'Torns, hores i imports de cada mes';

  @override
  String summaryYearMonthSemantics(String month, String shifts, String hours) {
    return '$month: $shifts, $hours';
  }

  @override
  String get shareMonthTooltip => 'Comparteix el mes com a imatge';

  @override
  String shareMonthSubject(String month) {
    return 'Els meus torns: $month';
  }

  @override
  String get shareMonthFailed => 'No s’ha pogut compartir la imatge';

  @override
  String get shareMonthLegendTitle => 'Torns del mes';

  @override
  String get shareMonthLegendEmpty => 'Aquest mes no té torns.';

  @override
  String get reportShareTooltip => 'Informe en PDF o CSV';

  @override
  String get reportSheetTitle => 'Informe de torns';

  @override
  String get reportSheetIntro =>
      'Un PDF net per imprimir o enviar, o un full de càlcul amb els teus torns.';

  @override
  String get reportFormatPdf => 'PDF per imprimir o enviar';

  @override
  String get reportFormatCsv => 'CSV per a Excel o Sheets';

  @override
  String get reportIncludeTitle => 'Què incloure';

  @override
  String get reportIncludeNotes => 'Notes dels dies';

  @override
  String get reportIncludeEarnings => 'Imports estimats';

  @override
  String get reportAbsencesTitle => 'Absències';

  @override
  String get reportAbsencesHidden => 'No mostrar-les';

  @override
  String get reportAbsencesGeneric => 'Només com a «Absència»';

  @override
  String get reportAbsencesDetailed => 'Amb el seu nom i la seva nota';

  @override
  String get reportAbsencesHint =>
      'Una baixa mèdica no surt amb el seu nom ni la seva nota tret que triïs «Amb el seu nom i la seva nota».';

  @override
  String get reportCreate => 'Crea i comparteix';

  @override
  String get reportFailed => 'No s’ha pogut crear l’informe';

  @override
  String reportSubject(String period) {
    return 'Torns: $period';
  }

  @override
  String get reportUntitled => 'Els meus torns';

  @override
  String get reportLegendTitle => 'Llegenda';

  @override
  String get reportTotalsTitle => 'Totals';

  @override
  String get reportNotesTitle => 'Notes';

  @override
  String get reportHolidaysTitle => 'Festius';

  @override
  String get reportHolidayMark => 'Festiu';

  @override
  String get reportAbsenceName => 'Absència';

  @override
  String get reportAbsenceCode => 'ABS';

  @override
  String get reportHoursTotal => 'Hores';

  @override
  String get reportHoursDone => 'Treballades fins ahir';

  @override
  String get reportHoursPlannedFrom => 'Previstes des d’avui';

  @override
  String get reportFooter => 'Creat amb Turnly';

  @override
  String reportPageOf(int page, int total) {
    return 'Pàgina $page de $total';
  }

  @override
  String get reportColDate => 'Data';

  @override
  String get reportColDay => 'Dia';

  @override
  String get reportColShifts => 'Torn';

  @override
  String get reportColCode => 'Codi';

  @override
  String get reportColStart => 'Inici';

  @override
  String get reportColEnd => 'Fi';

  @override
  String get reportColHours => 'Hores';

  @override
  String get reportColNote => 'Nota';

  @override
  String get saveFailed => 'No s’ha pogut desar el canvi';

  @override
  String get settingsTitle => 'Configuració';

  @override
  String get settingsOpenTooltip => 'Obre la configuració';

  @override
  String get settingsSectionSchedule => 'El meu calendari';

  @override
  String get settingsShiftsTitle => 'Els meus torns';

  @override
  String get settingsShiftsSubtitle => 'Colors, codis i hores';

  @override
  String get settingsCalendarsTitle => 'Calendaris';

  @override
  String get settingsSectionAppearance => 'Aparença';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeSystemLight => 'Sistema (clar)';

  @override
  String get settingsThemeSystemDark => 'Sistema (fosc)';

  @override
  String get settingsThemeLight => 'Clar';

  @override
  String get settingsThemeDark => 'Fosc';

  @override
  String get appearanceAccentTitle => 'Color d’accent';

  @override
  String get appearanceAccentIndigo => 'Indi';

  @override
  String get appearanceAccentBlue => 'Blau';

  @override
  String get appearanceAccentPetrol => 'Petroli';

  @override
  String get appearanceAccentRaspberry => 'Gerd';

  @override
  String get appearanceAccentGraphite => 'Grafit';

  @override
  String get appearanceAccentViolet => 'Violeta';

  @override
  String get appearanceAccentPlum => 'Pruna';

  @override
  String get appearanceAccentEmerald => 'Maragda';

  @override
  String get appearanceAccentOlive => 'Oliva';

  @override
  String get appearanceAccentTerracotta => 'Terracota';

  @override
  String get appearanceAccentDefault => 'Per defecte';

  @override
  String get appearanceAccentNote =>
      'Canvia enllaços, interruptors, selecció i pestanyes. Els colors dels teus torns no canvien.';

  @override
  String get appearancePureBlackTitle => 'Fons negre';

  @override
  String get appearancePureBlackSubtitle =>
      'Negre pur darrere de les pantalles al tema fosc, pensat per a mòbils OLED.';

  @override
  String get appearanceCellSizeTitle => 'Mida del torn al mes';

  @override
  String get appearanceCellSizeNormal => 'Normal';

  @override
  String get appearanceCellSizeLarge => 'Gran';

  @override
  String get appearanceCellSizeExtraLarge => 'Molt gran';

  @override
  String get appearanceCellSizeNote =>
      'El codi i l’hora de cada dia del mes. Si no caben en una casella, s’ajusten sols.';

  @override
  String get appearanceCellSizeSampleCode => 'N';

  @override
  String get settingsWeekStartTitle => 'Primer dia de la setmana';

  @override
  String get settingsWeekStartMonday => 'Dilluns';

  @override
  String get settingsWeekStartSunday => 'Diumenge';

  @override
  String get settingsWeekNumbersTitle => 'Mostra el número de setmana';

  @override
  String get settingsWeekNumbersSubtitle => 'Una columna a l’esquerra del mes';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String settingsLanguageSystem(String language) {
    return 'Sistema ($language)';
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
  String get settingsTimeFormatTitle => 'Format d’hora';

  @override
  String settingsTimeFormatAuto(String format) {
    return 'Automàtic ($format)';
  }

  @override
  String get settingsTimeFormat24 => '24 h (22:00)';

  @override
  String get settingsTimeFormat12 => '12 h (10:00 p. m.)';

  @override
  String get settingsTimeFormatShort24 => '24 h';

  @override
  String get settingsTimeFormatShort12 => '12 h';

  @override
  String get settingsCurrencyTitle => 'Moneda';

  @override
  String get settingsCurrencyNote =>
      'Canviar la moneda no converteix els imports. Revisa els preus per hora i els plusos.';

  @override
  String get settingsCurrencySearchHint => 'Cerca una moneda o un codi';

  @override
  String get settingsCurrencyCommon => 'Habituals';

  @override
  String get settingsCurrencyAll => 'Totes';

  @override
  String get settingsCurrencyNone => 'Cap moneda coincideix';

  @override
  String get settingsSaveFailed =>
      'No s’ha pogut desar la configuració. Torna-ho a provar.';

  @override
  String get settingsSectionMore => 'Avisos i widget';

  @override
  String get settingsSectionBackup => 'Còpies i canvi de mòbil';

  @override
  String get settingsHolidaysTitle => 'Festius';

  @override
  String get settingsAlarmsTitle => 'Alarmes';

  @override
  String settingsAlarmsUntil(String date) {
    return 'Avisos fins al $date';
  }

  @override
  String get settingsBackupTitle => 'Còpia de seguretat';

  @override
  String settingsBackupLast(String when) {
    return 'Última: $when, comprovada';
  }

  @override
  String get settingsPrivacyTitle => 'Política de privacitat';

  @override
  String get settingsPrivacySubtitle => 'S’obre al teu navegador';

  @override
  String get settingsPrivacyOpenFailed =>
      'No s’ha pogut obrir la política de privacitat. Torna-ho a provar.';

  @override
  String get faqAlarmsQIos =>
      'Com configuro les alarmes i què és el permís de notificacions?';

  @override
  String get faqAlarmsAIos =>
      'A Configuració › Alarmes activa «Avisa abans de cada torn», tria quanta antelació i, si vols, un avís el dia abans a una hora fixa. Al detall d’un dia pots treure’n l’alarma amb «Sense alarma aquest dia».\n\nSense el permís de notificacions, Turnly no et pot avisar. Si no et surt la finestra per permetre-les, activa-les a la configuració del sistema.';

  @override
  String get faqWidgetAIos =>
      'A Configuració › Afegeix un widget veus les mides (petit: avui i demà; mitjà: els propers 7 dies; gran: el mes sencer) i com col·locar-lo. Mantén premuda la pantalla d’inici, toca el + de dalt i cerca Turnly.\n\nEl widget desa els teus propers dies. El sistema decideix quan l’actualitza i pot endarrerir el canvi de dia. Si es queda sense dades, obre Turnly per posar-lo al dia.';

  @override
  String get faqBackupAIos =>
      'Per canviar de dispositiu, obre Configuració › Còpia de seguretat al mòbil antic i toca «Desa una còpia fora de Turnly». Porta el fitxer .turnly al nou, instal·la Turnly i toca «Importa un fitxer». Revisa la previsualització abans de confirmar «Substitueix el que tinc». El mateix fitxer serveix per passar a un altre iPhone o iPad, i també des d’un altre mòbil o cap a un altre. El pots desar a iCloud Drive des del full per compartir.';

  @override
  String get calExportPermissionDeniedBodyIos =>
      'Activa’l a la configuració del sistema (Turnly › Calendaris) i torna aquí.';

  @override
  String get backupUiWarningIos =>
      'Aquestes còpies es desen en aquest dispositiu. Si desinstal·les l’app sense una altra còpia, es perd. Exporta un fitxer i desa’l a iCloud Drive o envia’l per WhatsApp o correu.';

  @override
  String get backupUiExportSubtitleIos =>
      'Per desar-lo a iCloud Drive o enviar-lo per WhatsApp o correu';

  @override
  String get settingsSectionHelp => 'Ajuda';

  @override
  String get settingsHelpTitle => 'Ajuda i contacte';

  @override
  String get settingsHelpSubtitle => 'Escriu-nos si alguna cosa no va bé';

  @override
  String get settingsHelpBody =>
      'Tens dubtes o alguna cosa no va bé? Explica’ns què et passa i quina versió fas servir.';

  @override
  String get settingsHelpSubtitleSoon => 'Estem preparant el correu de suport';

  @override
  String get settingsHelpBodySoon =>
      'Encara no tenim correu de suport. Mentrestant, mira les preguntes freqüents i, si alguna cosa no va bé, tingues a mà la versió que fas servir.';

  @override
  String get settingsHelpNoEmail =>
      'El correu de suport arribarà amb la versió de la botiga.';

  @override
  String get settingsHelpCopyEmail => 'Copia el correu';

  @override
  String get settingsHelpCopyVersion => 'Copia la versió';

  @override
  String get settingsFaqTitle => 'Preguntes freqüents';

  @override
  String get settingsFaqSubtitle => 'Pintar, rotacions, alarmes, widget i més';

  @override
  String get faqIntro =>
      'Respostes ràpides sobre com funciona Turnly. Tot és en aquest dispositiu: no cal compte ni connexió.';

  @override
  String get faqNotFound => 'No trobes el que busques?';

  @override
  String get faqContact => 'Ajuda i contacte';

  @override
  String get faqPaintQ => 'Com pinto el mes?';

  @override
  String get faqPaintA =>
      'Toca «Pinta» al calendari, tria un torn a baix i toca els dies o passa-hi el dit per sobre. Per buidar un dia fes servir «Esborra». Cada traç es pot desfer i refer amb les fletxes de la barra. Toca «Fet» quan acabis.\n\nSi toques un dia sense estar pintant, se n’obre el detall: allà canvies el torn, hi afegeixes una nota o tornes al patró. Si mantens premut un dia, comences a triar-ne diversos alhora: els pots posar torn, copiar, retallar i enganxar, o repetir una setmana.';

  @override
  String get faqPatternQ => 'Com creo i aplico un patró?';

  @override
  String get faqSwapQ => 'Com anoto un canvi de torn?';

  @override
  String get faqSwapA =>
      'A Configuració › Llibre de canvis, toca «Afegeix un canvi» i anota amb qui cedeixes o intercanvies el torn i qui el deu. Pots deixar pendent la data de devolució. Si tries els torns, «Canvia també el meu quadrant» aplica el canvi en desar. Després pots marcar-lo com a saldat o fer servir «Treu del quadrant» per recuperar els torns anteriors dels dies que continuen tal com els va deixar el canvi.';

  @override
  String get faqAbsenceQ => 'Com porto el compte de vacances i permisos?';

  @override
  String get faqAbsenceA =>
      'A Configuració › Vacances i permisos, afegeix un saldo per a vacances, assumptes propis o lliure disposició i escriu els dies permesos. Tria els tipus d’absència que compten i pinta’ls al quadrant. Si actives «Compta només els dies hàbils», els caps de setmana i els festius del calendari no gasten saldo. Pots ajustar el saldo i arrossegar dies de l’any anterior.';

  @override
  String get faqHoursBankQ =>
      'Com funcionen la borsa d’hores i el dia de tancament?';

  @override
  String get faqHoursBankA =>
      'Fixa l’objectiu d’hores al resum per consultar la borsa d’hores: acumula mes a mes les hores del quadrant que compten per a l’objectiu, menys l’objectiu del mes. El saldo de desembre passa al gener. A Configuració › Hores i diners › Dia de tancament pots triar l’últim dia del mes de nòmina; si el deixes buit, compta el mes natural.';

  @override
  String get faqPayTemplateQ => 'Com faig servir la plantilla de plusos?';

  @override
  String get faqPayTemplateA =>
      'A Configuració › Hores i diners › Plantilla de plusos, tria el sector i els tipus de torn als quals vols aplicar-la. Revisa els imports del teu conveni. Per a cada plus veuràs el valor que ja comparteixen els tipus de torn als quals s’aplica, o zero si no tenen un import comú. En aplicar-la, omple els plusos dels torns triats per a l’estimació del resum.';

  @override
  String get faqSilenceQ => 'Puc silenciar el mòbil durant els torns?';

  @override
  String get faqSilenceA =>
      'A Android, ves a Configuració › Alarmes, activa «Silencia el mòbil durant els meus torns», permet l’accés a No molestis i tria què deixa passar. A Configuració › Els meus torns, obre un torn de treball amb horari i activa «Activa No molestis durant aquest torn». Turnly programa el silenci per a aquest horari i, en acabar, recupera el mode anterior si no l’has canviat. Sense el permís «Alarmes i recordatoris», Android pot retardar el canvi.';

  @override
  String get faqDeviceEventsQ =>
      'Com veig les cites del mòbil al costat dels torns?';

  @override
  String get faqDeviceEventsA =>
      'A Configuració › Cites del mòbil, permet l’accés al calendari i tria els calendaris que vols veure. Al mes, un punt indica els dies amb cites. Toca un dia per veure les cites al costat dels torns. Turnly només les llegeix i no canvia els esdeveniments.';

  @override
  String get faqReportQ => 'Com creo un informe PDF?';

  @override
  String get faqReportA =>
      'Al resum, toca «Informe en PDF o CSV». A l’informe, tria «Mes» o marca l’interval a «Dates…». Selecciona «PDF per imprimir o enviar» i les dades que vols incloure. Toca «Crea i comparteix» per generar el fitxer.';

  @override
  String get faqSilenceAIos =>
      'A l’iPhone i l’iPad, Turnly no pot activar No molestar durant el torn. Pots configurar un mode de concentració als ajustos del dispositiu. Consulta-hi les opcions per triar quan activar-lo.';

  @override
  String get faqPatternA =>
      'En mode pintar prem «Patró» i tria una rotació. A «Crea el meu» afegeixes blocs d’un torn i canvies quants dies dura cadascun; «Repeteix» copia des d’un bloc fins a l’últim. El constructor admet fins a 371 dies. A Indústria, «Setmanes per torn» permet triar l’ordre, les setmanes de cada torn i si tens els caps de setmana lliures.\n\nTria la data d’inici i toca a la tira el dia del cicle que et toca. A sota veus mesos complets fins a completar el cicle. A l’últim pas tries fins quan i si respectes o substitueixes els canvis a mà; la vista prèvia s’actualitza.\n\n«Edita» obre una còpia de qualsevol patró: «Desa com a patró nou» conserva l’original i les seves rotacions. Pots treure un patró propi si cap rotació el fa servir. Per acabar o treure una rotació ves a Configuració › Les meves rotacions.';

  @override
  String get faqDoubleQ => 'Com doblo un torn?';

  @override
  String get faqDoubleA =>
      'Doblar és fer dos torns el mateix dia. Toca el dia i, al detall, fes servir «Afegeix un segon torn». Si estàs pintant, tria el mode «Afegeix un altre torn» i toca els dies. Amb diversos dies triats, «Dobla amb…» afegeix el torn a tots.\n\nUn dia pot tenir els torns que calgui i cadascun suma les seves hores per separat.';

  @override
  String get faqPostNightQ => 'Què és el sortint automàtic?';

  @override
  String get faqPostNightA =>
      'És el descans de l’endemà d’una nit. Si l’actives a Configuració › Sortint automàtic, quan pintes o apliques una nit, l’endemà passa a Sortint si estava buit o lliure. Els dies que ja tenien un altre torn no es toquen. Ve desactivat.';

  @override
  String get faqNotesQ => 'Com faig servir les notes i l’agenda?';

  @override
  String get faqNotesA =>
      'Toca un dia i escriu al camp de la nota; els dies amb nota es marquen al calendari. Obre l’agenda des de dalt del calendari: «Notes» reuneix les notes i els festius propis; «Torns» mostra els torns propers.\n\nCerca per text, sense importar majúscules ni accents, o per data: per exemple, 15/10 o 15 oct. La cerca inclou totes les notes i els festius propis, i els torns des de fa un any fins d’aquí a un any.';

  @override
  String get faqAlarmsQ =>
      'Com configuro les alarmes i què és el permís d’alarmes exactes?';

  @override
  String get faqAlarmsA =>
      'A Configuració › Alarmes activa «Avisa abans de cada torn», tria quanta antelació i, si vols, un avís el dia abans a una hora fixa. Al detall d’un dia pots treure’n l’alarma amb «Sense alarma aquest dia».\n\nA Android calen les notificacions i el permís «Alarmes i recordatoris» de la configuració del sistema: sense, Android pot endarrerir l’avís uns minuts. La pantalla d’alarmes et diu què falta i et porta a la configuració. Si el teu mòbil estalvia bateria de manera agressiva, deixa Turnly sense restriccions perquè no aturi els avisos.';

  @override
  String get faqHolidaysQ => 'Com afegeixo un festiu local?';

  @override
  String get faqHolidaysA =>
      'A Configuració › Festius tria la teva comunitat i el teu municipi i veuràs els festius que et toquen. Si hi falta el del teu poble, toca aquell dia al calendari i activa «Festiu propi»: li poses nom i a partir d’aquell moment compta com a festiu.\n\nTambé pots portar festius del calendari del mòbil des de Configuració › Festius. Tria els calendaris i les dates i revisa la previsualització: només es llegeixen esdeveniments de tot el dia, s’ometen els festius que ja tens i pots desfer l’acció. No es canvien els esdeveniments del calendari.';

  @override
  String get faqWidgetQ => 'Com afegeixo el widget i per què canvia sol?';

  @override
  String get faqWidgetA =>
      'A Configuració › Afegeix un widget veus les mides (petit: avui i demà; mitjà: els propers 7 dies; gran: el mes sencer) i com col·locar-lo. A Android, mantén premuda una zona buida de la pantalla d’inici, tria Widgets i cerca Turnly.\n\nEl widget sempre mostra el dia d’avui: canvia de dia a mitjanit encara que no obris l’app, perquè porta desats els teus propers dies. Si passa molt de temps sense obrir Turnly, es queda sense dades i et demana que obris l’app per posar-se al dia.';

  @override
  String get faqBackupQ => 'Com faig una còpia i canvio de dispositiu?';

  @override
  String get faqBackupA =>
      'Per canviar de dispositiu, obre Configuració › Còpia de seguretat al mòbil antic i toca «Desa una còpia fora de Turnly». Porta el fitxer .turnly al nou, instal·la Turnly i toca «Importa un fitxer». Revisa la previsualització abans de confirmar «Substitueix el que tinc». El mateix fitxer serveix entre dos Android, entre dos iPhone i per passar d’un sistema a l’altre. Si ja tens una còpia recent a la carpeta de còpia automàtica de Drive, pots importar aquest fitxer.';

  @override
  String get faqImportQ =>
      'Puc importar o exportar els meus torns al calendari?';

  @override
  String get faqImportA =>
      'Sí. A Configuració › Importa torns pots portar una còpia «.Shifter» de LRHSoft, torns del calendari del mòbil, un fitxer .ics o un CSV. A LRHSoft, crea una còpia a Menú › Còpia de seguretat › Còpia local i tria el fitxer de Documents › ShifterBackups. Revisa les dates, els tipus de torn i la previsualització abans d’importar.\n\n«Exporta al calendari del mòbil» copia els teus torns una vegada a un calendari del telèfon. Si tornes a exportar no es dupliquen: només es toquen els esdeveniments que va crear Turnly.';

  @override
  String get faqCalendarsQ => 'Puc portar diversos calendaris i comparar-los?';

  @override
  String get faqCalendarsA =>
      'Sí. A Configuració › Calendaris en crees un per a la teva parella, una segona feina o un fill: cadascun té les seves rotacions i els seus dies, i els tipus de torn són els mateixos. Amb dos o més, el nom del calendari damunt del mes et permet canviar de l’un a l’altre. El widget i les alarmes segueixen el calendari marcat com a «Widget i alarmes».\n\nPer veure quan coincidiu lliures, toca «Compara calendaris» en aquesta mateixa pantalla: en tries dos i en veus els torns junts i els dies lliures en comú del mes.';

  @override
  String get faqSummaryQ => 'Com es calculen les hores i els diners?';

  @override
  String get faqSummaryA =>
      'La icona de resum del calendari mostra els torns, les hores, les nocturnes i les de festiu del mes, d’un any sencer o de les dates que triïs a «Dates…» (fins a 366 dies). Un torn compta el dia que comença, encara que passi la mitjanit.\n\nPer veure imports, posa el preu per hora i, si en tens, el plus fix per tipus de torn a Configuració › Els meus torns. L’estimació inclou aquests plusos fixos, abans d’impostos, en la moneda que triïs a Configuració › Aparença. També suma els plusos per hora nocturna i festiva que posis a cada torn; la retenció només canvia el net. A Configuració › Hores i diners tens plantilles de plusos per sector, el dia de tancament del teu mes de nòmina i un límit d’hores extra.\n\nEl «Plus per torn» se suma una vegada per cada torn treballat d’aquell tipus, també si és partit; no depèn de les hores. Els descansos i les absències no el sumen.';

  @override
  String get settingsVersionCopied => 'S’ha copiat la versió';

  @override
  String get settingsEmailCopied => 'S’ha copiat el correu';

  @override
  String get settingsRateTitle => 'Valora Turnly';

  @override
  String get settingsRateSubtitle =>
      'Una ressenya ajuda que altres persones la trobin';

  @override
  String get settingsAboutTitle => 'Quant a';

  @override
  String settingsAboutVersion(String version) {
    return 'Versió $version';
  }

  @override
  String get settingsAboutVersionDev => 'Versió de desenvolupament';

  @override
  String get settingsAboutTagline =>
      'Turnly funciona sense connexió i sense compte: els teus torns es queden al teu mòbil.';

  @override
  String get settingsAboutLicenses => 'Llicències de codi obert';

  @override
  String calendarWeekNumberSemantics(int number) {
    return 'Setmana $number';
  }

  @override
  String get importSectionTitle => 'Importa i exporta';

  @override
  String get importRowTitle => 'Importa torns';

  @override
  String get importRowSubtitle =>
      'Còpia de LRHSoft, calendari del mòbil, .ics o CSV';

  @override
  String get calExportRowTitle => 'Exporta torns';

  @override
  String get calExportRowSubtitle => 'Al calendari del mòbil, sense duplicats';

  @override
  String get importTitle => 'Importa torns';

  @override
  String importStepOf(int current, int total) {
    return 'Pas $current de $total';
  }

  @override
  String get importNext => 'Següent';

  @override
  String get importReading => 'S’està llegint…';

  @override
  String get importSourceTitle => 'D’on venen els teus torns?';

  @override
  String get importSourceHelp =>
      'Turnly llegeix els esdeveniments aquí mateix, al teu mòbil, i no els envia enlloc. Tu decideixes què s’importa.';

  @override
  String get importSourceDevice => 'Calendari del mòbil';

  @override
  String get importSourceDeviceHelp =>
      'Google, iCloud, Outlook… el que tinguis a l’app de calendari.';

  @override
  String get importSourceIcs => 'Fitxer .ics';

  @override
  String get importSourceIcsHelp =>
      'Un calendari exportat, amb un torn per esdeveniment.';

  @override
  String get importSourceCsv => 'Fitxer CSV';

  @override
  String get importSourceCsvHelp =>
      'Un full amb una data i un torn a cada fila.';

  @override
  String get importSourceLrhsoft => 'Còpia de LRHSoft (Calendario de Turnos)';

  @override
  String get importSourceLrhsoftHelp =>
      'El fitxer .Shifter de la teva còpia local';

  @override
  String get importFileLrhsoft => 'Còpia de LRHSoft';

  @override
  String get importHowToTitle => 'Vens de LRHSoft o Supershift?';

  @override
  String get importHowToBody =>
      'LRHSoft o Shifter: a l’app, Menú › Còpia de seguretat › Còpia local. Després tria aquí aquest fitxer .Shifter: és a la memòria del mòbil, a Documents › ShifterBackups.\nSupershift: exporta els teus torns al calendari del mòbil i tria «Calendari del mòbil».';

  @override
  String get calExportPermissionTitle => 'Falta el permís del calendari';

  @override
  String get calExportPermissionReadBody =>
      'Per importar, Turnly ha de llegir els esdeveniments dels teus calendaris. Només ho fa ara, mentre importes, i no desa res fora del mòbil.';

  @override
  String get calExportPermissionWriteBody =>
      'Per afegir els teus torns, Turnly necessita accés als teus calendaris. Només afegeix o canvia els seus propis esdeveniments, i només quan exportes o mentre tinguis activat «Mantenir al dia». Si el calendari que triïs se sincronitza amb un compte (Google, iCloud...), aquest compte també rebrà els torns.';

  @override
  String get calExportPermissionAgainBody =>
      'No has donat el permís. Sense ell no podem fer servir els teus calendaris, però pots permetre-ho ara. Si el tornes a rebutjar, l’hauràs d’activar a la configuració del sistema.';

  @override
  String get calExportPermissionAllow => 'Permet l’accés';

  @override
  String get calExportPermissionDeniedTitle =>
      'L’accés al calendari està desactivat';

  @override
  String get calExportPermissionDeniedBody =>
      'Activa’l a la configuració del sistema (Permisos › Calendari) i torna aquí.';

  @override
  String get calExportPermissionSettings => 'Obre la configuració';

  @override
  String get calExportPermissionRecheck => 'Torna-ho a comprovar';

  @override
  String get calExportPermissionRestrictedTitle =>
      'Aquest mòbil no deixa fer servir el calendari';

  @override
  String get calExportPermissionRestrictedBody =>
      'Pot ser un control parental o un perfil de feina. Si importes, prova amb un fitxer .ics.';

  @override
  String get calExportPermissionWriteOnlyBody =>
      'El sistema només ha donat permís per afegir esdeveniments. Turnly necessita accés complet per llegir els calendaris o per substituir els esdeveniments d’una exportació anterior.';

  @override
  String get importCalendarsTitle => 'Tria els calendaris';

  @override
  String get importCalendarsHelp =>
      'Marca d’on venen els teus torns. Els altres no es toquen.';

  @override
  String get importCalendarsEmpty => 'No hi ha calendaris en aquest mòbil.';

  @override
  String get importCalendarsNoAccount => 'Sense compte';

  @override
  String get importCalendarsReadOnly => 'Només lectura';

  @override
  String importCalendarSemantics(String name, String account) {
    return '$name, $account';
  }

  @override
  String get importRangeTitle => 'De quines dates?';

  @override
  String get importRangeHelp =>
      'Només es miren els esdeveniments d’aquests dies.';

  @override
  String get importRangeFrom => 'Des de';

  @override
  String get importRangeTo => 'Fins a';

  @override
  String get importRangeDefault => 'Últims 12 mesos i propers 6';

  @override
  String get importRangeInvalid =>
      'La data final no pot ser anterior a la inicial.';

  @override
  String get importRangeClamped =>
      'El màxim són 5 anys: s’ha retallat el principi.';

  @override
  String importRangeFile(String name) {
    return 'Fitxer: $name';
  }

  @override
  String importRangeFileEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El fitxer porta $count esdeveniments.',
      one: 'El fitxer porta 1 esdeveniment.',
    );
    return '$_temp0';
  }

  @override
  String importRangeFileSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments no tenen una data vàlida i no es llegiran.',
      one: '1 esdeveniment no té una data vàlida i no es llegirà.',
    );
    return '$_temp0';
  }

  @override
  String importRangeFileRules(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count esdeveniments tenen una repetició que no entenem i compten una sola vegada.',
      one: '1 esdeveniment té una repetició que no entenem i compta una sola vegada.',
    );
    return '$_temp0';
  }

  @override
  String get importColumnsTitle => 'Què és cada columna?';

  @override
  String get importColumnsHelp =>
      'Mira les primeres files i confirma quina és la data i quina el torn.';

  @override
  String get importColumnsHeader => 'La primera fila són els títols';

  @override
  String get importColumnDate => 'Data';

  @override
  String get importColumnTitle => 'Torn o codi';

  @override
  String get importColumnStart => 'Hora d’inici (opcional)';

  @override
  String get importColumnEnd => 'Hora de final (opcional)';

  @override
  String get importColumnNone => 'Cap';

  @override
  String importColumnNumber(int number) {
    return 'Columna $number';
  }

  @override
  String importColumnNamed(int number, String name) {
    return '$number: $name';
  }

  @override
  String get importColumnsScrollHint =>
      'Llisca cap als costats per veure totes les columnes.';

  @override
  String get importColumnsPreview => 'Primeres files';

  @override
  String get importMappingTitle => 'A quin torn correspon cada títol?';

  @override
  String get importMappingHelp =>
      'Agrupem els esdeveniments per títol i horari. Tria un dels teus torns, crea’n un de nou o ignora’ls.';

  @override
  String importMappingSummary(int days, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dies',
      one: '1 dia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups títols',
      one: '1 títol',
    );
    return '$_temp0 en $_temp1';
  }

  @override
  String importMappingTruncated(String limit) {
    return 'Hi ha més de $limit esdeveniments: només s’han llegit els primers. Escurça les dates per veure la resta.';
  }

  @override
  String importMappingSkippedRows(int count, int line) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'S’han saltat $count files perquè no tenen una data o un torn vàlids (per exemple, la línia $line).',
      one:
          'S’ha saltat 1 fila perquè no té una data o un torn vàlids (per exemple, la línia $line).',
    );
    return '$_temp0';
  }

  @override
  String get importMappingNothing => 'Tria almenys un títol per importar.';

  @override
  String importGroupDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get importGroupAllDay => 'Tot el dia';

  @override
  String get importGroupOtherHours => 'Mateix títol, amb un altre horari';

  @override
  String importGroupTypeHours(String name, String hours) {
    return 'El teu tipus «$name» és de $hours: aquests dies tindran aquest horari.';
  }

  @override
  String importGroupSomeDays(String name) {
    return 'En alguns d’aquests dies, el teu tipus «$name» té un altre horari: s’hi farà servir el del tipus.';
  }

  @override
  String importGroupHoursDropped(String name) {
    return 'El teu tipus «$name» no té horari: aquests dies es desaran sense hora.';
  }

  @override
  String importGroupExamples(String dates) {
    return 'p. ex. $dates';
  }

  @override
  String get importGroupUntitled => 'Sense títol';

  @override
  String get importMapIgnore => 'Ignora';

  @override
  String get importMapCreate => 'Crea un tipus nou';

  @override
  String get importMapChoose => 'Tria el torn';

  @override
  String get importMapSuggested => 'Suggerit';

  @override
  String importMapNew(String name) {
    return 'Nou: $name';
  }

  @override
  String importMapPickTitle(String title) {
    return 'Quin torn és «$title»?';
  }

  @override
  String importMapSemantics(String title, String choice) {
    return '$title: $choice';
  }

  @override
  String get importNewTypeTitle => 'Tipus de torn nou';

  @override
  String get importNewTypeUse => 'Usa aquest tipus';

  @override
  String get importPreviewTitle => 'Així quedarà';

  @override
  String get importPreviewHelp =>
      'Revisa els mesos. No es desa res fins que toquis Importa.';

  @override
  String importPreviewTarget(String name) {
    return 'S’importa a «$name».';
  }

  @override
  String importPreviewDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’escriuran $count dies.',
      one: 'S’escriurà 1 dia.',
    );
    return '$_temp0';
  }

  @override
  String importPreviewUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies ja estaven igual.',
      one: '1 dia ja estava igual.',
    );
    return '$_temp0';
  }

  @override
  String importPreviewNewTypes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Es crearan $count tipus de torn nous.',
      one: 'Es crearà 1 tipus de torn nou.',
    );
    return '$_temp0';
  }

  @override
  String get importPreviewEmpty => 'Amb aquestes tries no canvia cap dia.';

  @override
  String importPreviewMoreMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I $count mesos més sense mostrar.',
      one: 'I 1 mes més sense mostrar.',
    );
    return '$_temp0';
  }

  @override
  String importConflictsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies ja tenen torn',
      one: '1 dia ja té torn',
    );
    return '$_temp0';
  }

  @override
  String get importConflictsHelp => 'Què en fem?';

  @override
  String get importConflictReplace => 'Substitueix';

  @override
  String get importConflictKeep => 'Mantén el meu';

  @override
  String importConflictsExamples(String dates) {
    return 'Per exemple: $dates';
  }

  @override
  String importApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count dies',
      one: 'Importa 1 dia',
    );
    return '$_temp0';
  }

  @override
  String importApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’han importat $count dies.',
      one: 'S’ha importat 1 dia.',
    );
    return '$_temp0';
  }

  @override
  String importAppliedWithTypes(int days, int types) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'S’han importat $days dies',
      one: 'S’ha importat 1 dia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      types,
      locale: localeName,
      other: '$types tipus de torn nous',
      one: '1 tipus de torn nou',
    );
    return '$_temp0 i $_temp1.';
  }

  @override
  String get importUndoDone => 'S’ha desfet la importació.';

  @override
  String importUndoKeptTypes(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Es queden els tipus «$names»: alguna cosa els usa.',
      one: 'Es queda el tipus «$names»: alguna cosa l’usa.',
    );
    return '$_temp0';
  }

  @override
  String get importApplyFailed => 'No s’ha pogut importar. Torna-ho a provar.';

  @override
  String get importProblemPermissionDenied =>
      'Sense el permís no podem llegir els teus calendaris.';

  @override
  String get importProblemPermissionRestricted =>
      'Aquest mòbil no deixa que Turnly faci servir el calendari. Prova amb un fitxer.';

  @override
  String get importProblemCalendarUnavailable =>
      'Aquest mòbil no té calendaris disponibles.';

  @override
  String get importProblemReadFailed =>
      'No s’han pogut llegir els esdeveniments. Torna-ho a provar.';

  @override
  String get importProblemFileTooLarge =>
      'El fitxer pesa més de 5 MB. En exportar-lo, tria menys dates.';

  @override
  String get importProblemFileUnreadable =>
      'No hem pogut obrir aquest fitxer. Acceptem .csv, .ics i la còpia .Shifter de LRHSoft.';

  @override
  String get importProblemNotCalendar =>
      'Aquest fitxer no sembla un calendari .ics.';

  @override
  String get importProblemNotCsv =>
      'No hem trobat cap columna de dates en aquest CSV.';

  @override
  String get importProblemNoEvents =>
      'No hi ha esdeveniments en aquestes dates.';

  @override
  String get importProblemTooComplex =>
      'Aquest fitxer és massa gran o complicat i tarda massa. En exportar-lo, tria menys dates.';

  @override
  String get importProblemUnknown =>
      'Alguna cosa no ha anat bé en llegir el fitxer. Prova amb un altre.';

  @override
  String get importProblemNotLrhsoft =>
      'Aquest fitxer no sembla una còpia de LRHSoft (.Shifter). Prova de crear-ne una altra de local.';

  @override
  String importRangeLrhsoftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La còpia porta $count dies.',
      one: 'La còpia porta 1 dia.',
    );
    return '$_temp0';
  }

  @override
  String importMappingInvalidRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’han ignorat $count files no vàlides.',
      one: 'S’ha ignorat 1 fila no vàlida.',
    );
    return '$_temp0';
  }

  @override
  String get importLrhsoftNotImported =>
      'No s’hi porten les alarmes, els dibuixos, les fotos ni les hores extra.';

  @override
  String importNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 nota',
    );
    return '$_temp0';
  }

  @override
  String importApplyNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count notes',
      one: 'Importa 1 nota',
    );
    return '$_temp0';
  }

  @override
  String importAppliedNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’han importat $count notes.',
      one: 'S’ha importat 1 nota.',
    );
    return '$_temp0';
  }

  @override
  String importPreviewNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’afegiran $count notes.',
      one: 'S’afegirà 1 nota.',
    );
    return '$_temp0';
  }

  @override
  String get calExportTitle => 'Exporta torns';

  @override
  String get calExportHelp =>
      'Afegeix els teus torns com a esdeveniments a un calendari del mòbil, una sola vegada. Si ho repeteixes, Turnly substitueix els seus esdeveniments anteriors en aquestes dates en lloc de duplicar-los.';

  @override
  String calExportSource(String name) {
    return 'S’exporten els torns de «$name».';
  }

  @override
  String get calExportCalendarLabel => 'Calendari';

  @override
  String get calExportNewCalendar => 'Crea el calendari «Turnly»';

  @override
  String get calExportNewCalendarHelp =>
      'Així el pots amagar o esborrar sencer quan vulguis.';

  @override
  String get calExportRangeLabel => 'Dates';

  @override
  String get calExportFrom => 'Des de';

  @override
  String get calExportTo => 'Fins a';

  @override
  String get calExportIncludeRest => 'Inclou els dies lliures';

  @override
  String get calExportIncludeRestHelp =>
      'Lliure i Sortint també s’afegeixen, com a esdeveniments de tot el dia.';

  @override
  String get calExportIncludeAbsences => 'Inclou les absències';

  @override
  String get calExportIncludeAbsencesHelp =>
      'Vacances, baixes i altres absències. S’afegirien a aquest calendari i al compte amb què se sincronitzi.';

  @override
  String calExportSynced(String account) {
    return 'Aquest calendari se sincronitza amb $account: els teus torns s’hi veuran.';
  }

  @override
  String get calExportSyncedUnnamed =>
      'Aquest calendari se sincronitza amb un compte: els teus torns s’hi veuran.';

  @override
  String calExportPlanAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’afegiran $count esdeveniments.',
      one: 'S’afegirà 1 esdeveniment.',
    );
    return '$_temp0';
  }

  @override
  String calExportPlanReplace(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se substituiran $count esdeveniments d’una exportació anterior.',
      one: 'Se substituirà 1 esdeveniment d’una exportació anterior.',
    );
    return '$_temp0';
  }

  @override
  String calExportPlanRemove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Es trauran $count esdeveniments d’una exportació anterior.',
      one: 'Es traurà 1 esdeveniment d’una exportació anterior.',
    );
    return '$_temp0';
  }

  @override
  String calExportPlanSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments ja estan al dia.',
      one: '1 esdeveniment ja està al dia.',
    );
    return '$_temp0';
  }

  @override
  String get calExportPlanNothing =>
      'Tot està al dia: no hi ha res per canviar.';

  @override
  String get calExportPlanNone => 'No hi ha torns en aquestes dates.';

  @override
  String get calExportButton => 'Exporta';

  @override
  String calExportRunning(int done, int total) {
    return 'S’està exportant… $done de $total';
  }

  @override
  String get calExportDoneTitle => 'Exportació feta';

  @override
  String get calExportDoneCalendar => 'S’ha creat el calendari «Turnly».';

  @override
  String calExportDoneCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments afegits',
      one: '1 esdeveniment afegit',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments anteriors substituïts',
      one: '1 esdeveniment anterior substituït',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments trets',
      one: '1 esdeveniment tret',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments ja estaven al dia',
      one: '1 esdeveniment ja estava al dia',
    );
    return '$_temp0';
  }

  @override
  String calExportDoneFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No s’han pogut escriure $count esdeveniments. Torna a exportar per completar-los.',
      one: 'No s’ha pogut escriure 1 esdeveniment. Torna a exportar per completar-lo.',
    );
    return '$_temp0';
  }

  @override
  String get calExportProblemPermission =>
      'Sense el permís no podem escriure al teu calendari.';

  @override
  String get calExportProblemUnavailable =>
      'Aquest mòbil no té calendaris disponibles.';

  @override
  String get calExportProblemFailed =>
      'No s’ha pogut exportar. Torna-ho a provar.';

  @override
  String get calExportRangeClamped =>
      'El màxim és un any: s’ha retallat el final.';

  @override
  String get calSyncTitle => 'Mantenir al dia';

  @override
  String get calSyncHelp =>
      'Turnly actualitza aquests esdeveniments tot sol, cada cop que canvies el quadrant i en obrir l’app: des de fa una setmana fins als propers tres mesos. Només toca els esdeveniments que va crear ell. Si ho apagues, els que ja hi són es queden.';

  @override
  String calSyncLast(String when) {
    return 'Última actualització: $when';
  }

  @override
  String calSyncFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No s’han pogut actualitzar $count esdeveniments. Es tornarà a provar en la propera actualització.',
      one: 'No s’ha pogut actualitzar 1 esdeveniment. Es tornarà a provar en la propera actualització.',
    );
    return '$_temp0';
  }

  @override
  String get calSyncLocked =>
      'Per triar un altre calendari, apaga abans «Mantenir al dia».';

  @override
  String calSyncSource(String name) {
    return 'Es manté al dia el calendari «$name». El que triïs aquí no el canvia.';
  }

  @override
  String get calSyncRunning => 'S’està actualitzant el calendari…';

  @override
  String get calSyncNoticePermission =>
      '«Mantenir al dia» s’ha apagat: Turnly ja no té permís per usar el teu calendari.';

  @override
  String get calSyncNoticeCalendarGone =>
      '«Mantenir al dia» s’ha apagat: el calendari del mòbil ja no hi és o ha canviat de nom.';

  @override
  String get calSyncNoticeSourceGone =>
      '«Mantenir al dia» s’ha apagat: el calendari de Turnly que s’exportava ja no existeix.';

  @override
  String get calSyncNoticeDismiss => 'Entesos';

  @override
  String get calExportIcsTitle => 'Desa com a fitxer .ics';

  @override
  String get calExportIcsHelp =>
      'Un fitxer que obren Google Calendar, Outlook i Apple Calendar, per enviar-lo o desar-lo on vulguis. No necessita permís.';

  @override
  String calExportIcsRange(String from, String to) {
    return 'Del $from al $to';
  }

  @override
  String get calExportIcsButton => 'Desa el fitxer .ics';

  @override
  String get calExportIcsRunning => 'S’està preparant el fitxer…';

  @override
  String get calExportIcsFailed =>
      'No s’ha pogut crear el fitxer. Torna-ho a provar.';

  @override
  String get shareLinkRowTitle => 'Comparteix per enllaç';

  @override
  String get shareLinkRowSubtitle =>
      'La teva família veu els teus torns al seu calendari';

  @override
  String get shareLinkRowPublished => 'Enllaç publicat';

  @override
  String get shareLinkTitle => 'Comparteix per enllaç';

  @override
  String get shareLinkIntro =>
      'Publica un enllaç només de lectura: qui el tingui veurà els teus torns al seu calendari (Google, Apple, Outlook) sense instal·lar res. S’actualitza sol quan canvies el quadrant.';

  @override
  String get shareLinkUnavailableTitle => 'Encara no disponible';

  @override
  String get shareLinkUnavailableBody =>
      'Aquesta versió encara no pot publicar enllaços. Mentrestant, pots desar els teus torns com a fitxer .ics a Exporta torns.';

  @override
  String get shareLinkCalendarLabel => 'Calendari';

  @override
  String get shareLinkOptionsLabel => 'Què es comparteix';

  @override
  String get shareLinkIncludeRest => 'Inclou els dies lliures';

  @override
  String get shareLinkIncludeRestHelp =>
      'Lliure i Sortint, com a esdeveniments de tot el dia.';

  @override
  String get shareLinkIncludeAbsences =>
      'Mostra les absències com a «Absència»';

  @override
  String get shareLinkIncludeAbsencesHelp =>
      'Sense el motiu: no se sap si és una baixa, vacances o un dia de lliure disposició.';

  @override
  String get shareLinkPrivacyTitle => 'Què surt i què no';

  @override
  String get shareLinkPrivacyBody =>
      'Surten el nom, el codi i l’hora de cada torn, i el nom del calendari. Mai no surten les teves notes, les baixes ni el motiu de cap absència. Qui tingui l’enllaç pot veure els teus torns: passa’l només a qui vulguis i revoca’l quan vulguis.';

  @override
  String get shareLinkPublishButton => 'Publica l’enllaç';

  @override
  String get shareLinkPublishConfirmTitle => 'Vols publicar els teus torns?';

  @override
  String get shareLinkPublishConfirmBody =>
      'Els teus torns es pujaran al servidor de Turnly perquè l’enllaç funcioni. És l’únic que l’app envia fora del mòbil. S’esborren en revocar l’enllaç o després de sis mesos sense actualitzar-se.';

  @override
  String get shareLinkPublishConfirm => 'Publica';

  @override
  String get shareLinkQrLabel => 'Codi QR amb l’enllaç dels teus torns';

  @override
  String get shareLinkLinkLabel => 'Enllaç';

  @override
  String get shareLinkCopy => 'Copia';

  @override
  String get shareLinkCopied => 'Enllaç copiat';

  @override
  String get shareLinkShare => 'Comparteix';

  @override
  String shareLinkShareText(String url) {
    return 'Els meus torns a Turnly. Afegeix-los al teu calendari amb aquest enllaç: $url';
  }

  @override
  String shareLinkLastPublished(String date) {
    return 'Darrera publicació: $date';
  }

  @override
  String get shareLinkPublishing => 'S’està publicant…';

  @override
  String get shareLinkWaiting => 'S’actualitzarà d’aquí a un moment.';

  @override
  String get shareLinkNotPublished => 'Encara no s’ha pogut publicar.';

  @override
  String get shareLinkRefresh => 'Actualitza ara';

  @override
  String shareLinkSharedCalendar(String name) {
    return 'Es comparteixen els torns de «$name».';
  }

  @override
  String get shareLinkCalendarMissing =>
      'El calendari que comparties ja no hi és. Tria’n un altre per continuar actualitzant l’enllaç.';

  @override
  String get shareLinkHowTitle => 'Com subscriure-s’hi';

  @override
  String get shareLinkHowBody =>
      'A Google Calendar: Altres calendaris › Des d’un URL, i enganxa l’enllaç. A l’iPhone: obre l’enllaç, o ves a Configuració › Calendari › Comptes › Afegeix un compte › Altres › Afegeix un calendari subscrit. Cada calendari decideix cada quan mira els canvis: poden trigar unes hores.';

  @override
  String get shareLinkRevoke => 'Revoca l’enllaç';

  @override
  String get shareLinkRevokeConfirmTitle => 'Vols revocar l’enllaç?';

  @override
  String get shareLinkRevokeConfirmBody =>
      'S’esborra del servidor i deixa de funcionar per a tothom. Si tornes a publicar, es crea un enllaç nou.';

  @override
  String get shareLinkRevokeConfirm => 'Revoca';

  @override
  String get shareLinkRevoking => 'S’està revocant…';

  @override
  String get shareLinkRevokePending =>
      'La revocació està pendent: es tornarà a provar sola d’aquí a un moment. Mentrestant no es publica res.';

  @override
  String get shareLinkProblemNetwork =>
      'No hi ha connexió amb el servidor. Es tornarà a provar més tard.';

  @override
  String get shareLinkProblemRateLimited =>
      'Massa actualitzacions seguides. Es tornarà a provar d’aquí a un moment.';

  @override
  String get shareLinkProblemTooLarge =>
      'El quadrant és massa gran per publicar-lo.';

  @override
  String get shareLinkProblemRejected =>
      'El servidor no ha acceptat l’enllaç. Revoca’l i publica’n un de nou.';

  @override
  String get shareLinkProblemRevoked =>
      'Aquest enllaç es va revocar i ja no funciona. Publica’n un de nou si vols tornar a compartir els teus torns.';

  @override
  String get shareLinkProblemServer =>
      'No s’ha pogut completar. Torna-ho a provar.';

  @override
  String get shareLinkAbsence => 'Absència';

  @override
  String get onboardingImportButton => 'Importa ara';

  @override
  String get onboardingImportLrhsoftButton => 'Importa la còpia de LRHSoft';

  @override
  String get backupUiRowSubtitle => 'Automàtica, exportar i importar';

  @override
  String get backupUiStatusNoneTitle => 'Encara no hi ha cap còpia';

  @override
  String get backupUiStatusNoneBody =>
      'Fes-ne una ara: tarda un segon. Mentre no en tinguis, si perds el dispositiu o desinstal·les l’app, es perd el teu quadrant.';

  @override
  String get backupUiStatusLast => 'Última còpia';

  @override
  String get backupUiStatusWhere => 'En aquest dispositiu';

  @override
  String get backupUiStatusVerified => 'Comprovada: es pot recuperar sencera';

  @override
  String get backupUiStatusRunning => 'S’està desant la còpia…';

  @override
  String get backupUiStatusPending =>
      'Hi ha canvis nous: la còpia es farà d’aquí a uns segons.';

  @override
  String backupUiStatusPendingAt(String time) {
    return 'Hi ha canvis nous: la pròxima còpia es farà cap a les $time. Si no vols esperar, toca «Fes una còpia ara».';
  }

  @override
  String get backupUiStatusPendingLater =>
      'Hi ha canvis nous: la pròxima còpia es farà d’aquí a uns minuts. Si no vols esperar, toca «Fes una còpia ara».';

  @override
  String get backupUiStatusFailedTitle => 'L’última còpia automàtica ha fallat';

  @override
  String backupUiStatusFailedWithGood(String when, String good) {
    return 'Ho hem intentat $when i no s’ha pogut desar. La teva última còpia bona és de: $good.';
  }

  @override
  String backupUiStatusFailedNoGood(String when) {
    return 'Ho hem intentat $when i no s’ha pogut desar. Encara no tens cap còpia bona.';
  }

  @override
  String get backupUiFailDiskFull => 'El dispositiu no té espai lliure.';

  @override
  String get backupUiFailGeneric =>
      'No s’ha pogut escriure el fitxer de la còpia.';

  @override
  String get backupUiRetry => 'Torna-ho a provar';

  @override
  String get backupUiSystemOn => 'Còpia del sistema d’Android: activada';

  @override
  String get backupUiSystemOff =>
      'Còpia del sistema d’Android: desactivada. Activa-la a la configuració d’Android per tenir una altra còpia.';

  @override
  String get backupUiSystemUnknown =>
      'Còpia del sistema d’Android: no la podem comprovar des de l’app. Mira a la configuració d’Android que estigui activada.';

  @override
  String get backupUiWarning =>
      'Aquestes còpies es desen en aquest dispositiu. Si desinstal·les l’app sense una altra còpia, es perd. Exporta un fitxer i desa’l a Drive o envia’l per WhatsApp o correu.';

  @override
  String get backupUiBackupNow => 'Fes una còpia ara';

  @override
  String get backupUiBackupDone => 'Còpia feta';

  @override
  String get backupUiBackupFailed =>
      'No s’ha pogut fer la còpia. Les teves dades continuen com estaven.';

  @override
  String backupWarnRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La còpia que hem fet abans no inclou $count adjunts: els fitxers no hi eren o no es van poder llegir.',
      one: 'La còpia que hem fet abans no inclou 1 adjunt: el fitxer no hi era o no es va poder llegir.',
    );
    return '$_temp0';
  }

  @override
  String backupWarnCopySkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Còpia feta, però sense $count adjunts: els fitxers no hi són o no es poden llegir.',
      one: 'Còpia feta, però sense 1 adjunt: el fitxer no hi és o no es pot llegir.',
    );
    return '$_temp0';
  }

  @override
  String get backupUiAutoTitle => 'Còpies automàtiques';

  @override
  String get backupUiAutoOn =>
      'Després de canviar alguna cosa, sense que te n’adonis. Desem les 7 últimes i una per dia durant 30 dies.';

  @override
  String get backupUiAutoOff =>
      'Desactivades: només es copia quan tu ho demanes.';

  @override
  String get autoBackupFolderTitle => 'Còpia automàtica en una carpeta';

  @override
  String get autoBackupFolderIntro =>
      'Una còpia al dia a la carpeta que triïs. Si en tries una de Drive, Dropbox o OneDrive, la conserves encara que perdis el dispositiu; no totes surten al selector. Desem les 10 últimes.';

  @override
  String get autoBackupFolderPrivacy =>
      'La còpia porta tot el teu quadrant, absències i baixes incloses, i es desa allà on sigui aquesta carpeta (per exemple, al teu núvol). No cal cap compte a Turnly.';

  @override
  String get autoBackupFolderChoose => 'Tria una carpeta';

  @override
  String get autoBackupFolderChooseSubtitle =>
      'S’obre el selector de carpetes del sistema';

  @override
  String get autoBackupFolderFolder => 'Carpeta';

  @override
  String get autoBackupFolderUnnamed => 'Carpeta triada';

  @override
  String get autoBackupFolderChange => 'Toca per triar-ne una altra';

  @override
  String autoBackupFolderLast(String when) {
    return 'Última còpia a la carpeta: $when';
  }

  @override
  String get autoBackupFolderNone => 'Encara no hi ha cap còpia a la carpeta.';

  @override
  String get autoBackupFolderSchedule =>
      'Es copia un cop al dia i, amb l’app oberta, després dels teus canvis (com a molt cada 6 hores).';

  @override
  String get autoBackupFolderCopyNow => 'Copia ara a la carpeta';

  @override
  String get autoBackupFolderCopyDone => 'Còpia desada a la carpeta';

  @override
  String get autoBackupFolderVerify => 'Prova la còpia de la carpeta';

  @override
  String get autoBackupFolderVerifySubtitle =>
      'Comprova que l’última còpia de la carpeta es pot recuperar sencera';

  @override
  String get autoBackupFolderStop => 'Deixa de copiar en aquesta carpeta';

  @override
  String get autoBackupFolderStopSubtitle =>
      'Les còpies que ja són a la carpeta no s’esborren';

  @override
  String get autoBackupFolderStopped =>
      'Ja no es fan còpies en aquesta carpeta';

  @override
  String get autoBackupFolderFailedTitle => 'La còpia a la carpeta no funciona';

  @override
  String autoBackupFolderFailedWhen(String when) {
    return 'Últim intent: $when.';
  }

  @override
  String get autoBackupFolderErrRevoked =>
      'Turnly ja no té permís per fer servir aquesta carpeta. Torna-la a triar.';

  @override
  String get autoBackupFolderErrMissing =>
      'No trobem la carpeta: potser s’ha esborrat o s’ha mogut. Tria’n una altra.';

  @override
  String get autoBackupFolderErrUnwritable =>
      'Aquesta carpeta no deixa desar fitxers. Tria’n una altra.';

  @override
  String get autoBackupFolderErrNoSpace =>
      'No queda espai on és la carpeta (el dispositiu o el teu núvol). Allibera espai i torna-ho a provar.';

  @override
  String get autoBackupFolderErrTooLarge =>
      'La còpia és massa gran per desar-la.';

  @override
  String get autoBackupFolderErrFailed =>
      'No s’ha pogut desar la còpia a la carpeta. Ho tornarem a intentar.';

  @override
  String get autoBackupFolderErrDamaged =>
      'No hem pogut llegir la configuració de la còpia a la carpeta. Torna a triar la carpeta.';

  @override
  String get autoBackupFolderChooseAgain => 'Torna a triar la carpeta';

  @override
  String get autoBackupFolderPickFailed =>
      'No s’ha pogut fer servir aquesta carpeta. Prova’n una altra.';

  @override
  String get backupUiSectionFile => 'Fitxer';

  @override
  String get backupUiSectionCheck => 'Comprova';

  @override
  String get backupUiSectionCopies => 'Còpies en aquest dispositiu';

  @override
  String get backupUiExport => 'Exporta un fitxer';

  @override
  String get backupUiSaveOutside => 'Desa una còpia fora de Turnly';

  @override
  String get backupUiSaveOutsideHelp =>
      'Al teu núvol, en un altre dispositiu o per correu. Si perds el mòbil o en canvies, la recuperes amb «Importa un fitxer».';

  @override
  String get backupUiExportSubtitle =>
      'Per desar-lo a Drive o enviar-lo per WhatsApp o correu';

  @override
  String get backupUiExportFailed => 'No s’ha pogut exportar el fitxer.';

  @override
  String get backupUiSave => 'Desa al dispositiu';

  @override
  String get backupUiSaveSubtitle => 'Tria una carpeta, per exemple Baixades';

  @override
  String get backupUiSaveDone => 'Fitxer desat';

  @override
  String get backupUiSaveFailed =>
      'No s’ha pogut desar el fitxer. Prova una altra carpeta o fes servir «Exporta un fitxer».';

  @override
  String get backupUiImport => 'Importa un fitxer';

  @override
  String get backupUiImportSubtitle => 'Recupera un fitxer de Turnly';

  @override
  String get backupUiVerify => 'Prova la restauració';

  @override
  String get backupUiVerifySubtitle =>
      'Comprova que la teva última còpia es pot recuperar sencera';

  @override
  String get backupUiVerifyRunning => 'S’està comprovant la còpia…';

  @override
  String get backupUiVerifyNone =>
      'Encara no hi ha cap còpia per provar. Fes-ne una primer.';

  @override
  String backupUiVerifyOk(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'La còpia és completa: $days dies comprovats',
      one: 'La còpia és completa: 1 dia comprovat',
    );
    return '$_temp0';
  }

  @override
  String get backupUiVerifySame => 'És idèntica al que tens ara.';

  @override
  String backupUiVerifyOlder(String day) {
    return 'És anterior al que tens ara (el primer dia que canvia és $day). És normal si has fet canvis després.';
  }

  @override
  String get backupUiVerifyOlderNoDay =>
      'És anterior al que tens ara. És normal si has fet canvis després.';

  @override
  String backupUiVerifyMismatch(String day) {
    return 'La còpia no es reconstrueix igual. Primer dia diferent: $day. Fes una còpia nova i avisa’ns.';
  }

  @override
  String get backupUiVerifyMismatchNoDay =>
      'La còpia no es reconstrueix igual: les dades desades no coincideixen. Fes una còpia nova i avisa’ns.';

  @override
  String backupUiVerifyError(String reason) {
    return 'No s’ha pogut provar la còpia. $reason';
  }

  @override
  String get backupUiCopiesEmpty => 'Aquí apareixeran les teves còpies.';

  @override
  String get backupUiCopyLocal => 'Còpia del dispositiu';

  @override
  String get backupUiCopySafety => 'Abans de restaurar';

  @override
  String backupUiCopyMeta(String kind, String size) {
    return '$kind · $size';
  }

  @override
  String backupUiCopyMetaVersion(String kind, String version, String size) {
    return '$kind · $version · $size';
  }

  @override
  String get backupUiCopyRestore => 'Restaura aquesta';

  @override
  String backupUiCopyRestoreLabel(String day, String time, String date) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today': 'Restaura la còpia d’avui a les $time',
      'yesterday': 'Restaura la còpia d’ahir a les $time',
      'other': 'Restaura la còpia del $date a les $time',
    });
    return '$_temp0';
  }

  @override
  String backupUiWhenToday(String time) {
    return 'avui a les $time';
  }

  @override
  String backupUiWhenYesterday(String time) {
    return 'ahir a les $time';
  }

  @override
  String backupUiWhenDate(String date, String time) {
    return '$date a les $time';
  }

  @override
  String get backupUiPreviewTitle => 'Restaura una còpia';

  @override
  String get backupUiPreviewReading => 'S’està llegint el fitxer…';

  @override
  String get backupUiOriginFile => 'Fitxer que has triat';

  @override
  String get backupUiOriginShared => 'Fitxer rebut d’una altra app';

  @override
  String get backupUiOriginLocal => 'Còpia d’aquest dispositiu';

  @override
  String get backupUiOriginSafety => 'Còpia de just abans de restaurar';

  @override
  String get backupUiOriginCloud => 'Còpia a iCloud';

  @override
  String backupUiPreviewSaved(String when) {
    return 'Desada $when';
  }

  @override
  String backupUiPreviewSender(String sender) {
    return 'Enviat des de: $sender';
  }

  @override
  String get backupUiPreviewSenderHint =>
      'Ho indica el dispositiu. Si no esperaves aquest fitxer, cancel·la.';

  @override
  String get backupUiPreviewTurnsOffTitle =>
      'Aquesta còpia desactiva opcions que tens activades';

  @override
  String get backupUiPreviewTurnsOffAuto =>
      'Desactiva les còpies automàtiques.';

  @override
  String get backupUiPreviewTurnsOffAlarms => 'Desactiva les alarmes de torn.';

  @override
  String get backupUiPreviewContains => 'Què porta';

  @override
  String backupUiPreviewNow(String value) {
    return 'Ara: $value';
  }

  @override
  String get backupUiPreviewCalendars => 'Calendaris';

  @override
  String backupUiPreviewArchived(String name) {
    return '$name (arxivat)';
  }

  @override
  String get backupUiPreviewDays => 'Dies amb torn o nota posats a mà';

  @override
  String get backupUiPreviewRuns => 'Rotacions';

  @override
  String get backupUiPreviewTypes => 'Tipus de torn';

  @override
  String get backupUiPreviewOvertime => 'Blocs d’hores extra';

  @override
  String get backupUiPreviewRange => 'Dates';

  @override
  String backupUiPreviewRangeValue(String from, String to) {
    return 'De $from a $to';
  }

  @override
  String backupUiPreviewRangeOpen(String from, String to) {
    return 'De $from a $to, i una rotació continua després';
  }

  @override
  String get backupUiPreviewRangeNone => 'Sense dates';

  @override
  String get backupUiPreviewReplace =>
      'Això substitueix el que tens ara; abans desem una còpia.';

  @override
  String get backupUiPreviewConfirm => 'Substitueix el que tinc';

  @override
  String get backupUiPreviewCancel => 'Cancel·la';

  @override
  String get backupUiRestoring => 'S’està restaurant el teu quadrant…';

  @override
  String get backupUiRestoringHint => 'No tanquis l’app.';

  @override
  String get backupUiDoneTitle => 'Fet, el teu quadrant està restaurat';

  @override
  String get backupUiDoneBody =>
      'Abans de canviar res, hem desat el que tenies. Si no era el que esperaves, pots tornar enrere.';

  @override
  String get backupUiDoneView => 'Mostra el meu calendari';

  @override
  String get backupUiDoneUndo => 'Torna a com estava';

  @override
  String get backupUiErrorNotOurs => 'Aquest fitxer no és una còpia de Turnly.';

  @override
  String get backupUiErrorNewer =>
      'Aquest fitxer és d’una versió més nova de Turnly: actualitza l’app.';

  @override
  String get backupUiErrorCorrupt =>
      'El fitxer està malmès o incomplet i no es pot fer servir.';

  @override
  String get backupUiErrorTooLarge =>
      'Aquest fitxer és massa gran per ser una còpia de Turnly.';

  @override
  String get backupUiErrorUnreadable => 'No s’ha pogut llegir el fitxer.';

  @override
  String get backupUiErrorUntouched =>
      'No hem canviat res: les teves dades continuen com estaven.';

  @override
  String get backupUiErrorRestoreFailed =>
      'No s’ha pogut restaurar. Les teves dades continuen com estaven.';

  @override
  String get backupUiErrorRestoreReload =>
      'Hem restaurat les teves dades, però la pantalla no s’ha pogut actualitzar. Tanca Turnly i torna’l a obrir.';

  @override
  String get backupUiBack => 'Torna';

  @override
  String get widgetWeekdaysShort => 'dl,dt,dc,dj,dv,ds,dg';

  @override
  String get widgetWeekdayHeaders => 'dl,dt,dc,dj,dv,ds,dg';

  @override
  String get widgetMonthNames =>
      'gener,febrer,març,abril,maig,juny,juliol,agost,setembre,octubre,novembre,desembre';

  @override
  String get widgetTomorrow => 'Demà';

  @override
  String get widgetEmptyCircular => '–';

  @override
  String get widgetStaleTitle => 'Turnly';

  @override
  String get widgetStaleBody => 'Obre Turnly per estar al dia';

  @override
  String get widgetAddTitle => 'Afegeix un widget';

  @override
  String get widgetAddSubtitle => 'El teu torn d’avui a la pantalla d’inici';

  @override
  String get widgetAddBody =>
      'El widget sempre mostra el dia d’avui, encara que no obris l’app.';

  @override
  String get widgetAddSmall => 'Petit: avui i demà';

  @override
  String get widgetAddMedium => 'Mitjà: els propers 7 dies';

  @override
  String get widgetAddLarge => 'Gran: el mes sencer';

  @override
  String get widgetAddAgenda => 'Agenda: propers torns';

  @override
  String get widgetAddTwoWeeks => 'Dues setmanes: actual i següent';

  @override
  String get widgetAddManualAndroid =>
      'Mantén premuda una zona buida de la pantalla d’inici, tria Widgets i cerca Turnly.';

  @override
  String get widgetAddManualIos =>
      'Mantén premuda la pantalla d’inici, toca el + de dalt i cerca Turnly.';

  @override
  String get widgetNameSmall => 'Petit';

  @override
  String get widgetNameMedium => 'Mitjà';

  @override
  String get widgetNameLarge => 'Gran';

  @override
  String get widgetNameAgenda => 'Agenda';

  @override
  String get widgetNameTwoWeeks => 'Dues setmanes';

  @override
  String get widgetDescSmall => 'Avui i demà';

  @override
  String get widgetDescMedium => 'Els propers 7 dies';

  @override
  String get widgetDescLarge => 'El mes sencer';

  @override
  String get widgetDescAgenda => 'Propers torns';

  @override
  String get widgetDescTwoWeeks => 'Actual i següent';

  @override
  String widgetAddNamed(String name) {
    return 'Afegeix $name';
  }

  @override
  String get compareTitle => 'Compara calendaris';

  @override
  String get compareOpen => 'Compara calendaris';

  @override
  String get compareOpenSubtitle => 'Mira quan coincidiu lliures';

  @override
  String get compareSwap => 'Intercanvia';

  @override
  String get compareIntro =>
      'Tria de dos a sis calendaris i mira’n els torns junts. Es marquen els dies lliures de tots.';

  @override
  String get comparePickTitle => 'Tria els calendaris';

  @override
  String get compareNeedTwoTitle => 'Necessites dos calendaris';

  @override
  String get compareNeedTwoBody =>
      'Crea un altre calendari (la teva parella, una segona feina) per veure quan coincidiu lliures.';

  @override
  String compareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies lliures en comú aquest mes',
      one: '1 dia lliure en comú aquest mes',
      zero: 'Cap dia lliure en comú aquest mes',
    );
    return '$_temp0';
  }

  @override
  String get compareFreeListTitle => 'Dies lliures en comú';

  @override
  String get compareLegendFree => 'Lliures en comú';

  @override
  String get compareNote =>
      'Compta com a lliure un dia en què cap treballa i tots tenen anotat un lliure o una absència (vacances, baixa…). Un dia sense torns anotats no compta com a lliure: es marca com a «sense anotar». Cada torn compta el dia que comença.';

  @override
  String get compareNoShiftMark => '–';

  @override
  String get compareBothFree => 'lliures en comú';

  @override
  String compareCellCalendar(String calendar, String shifts) {
    return '$calendar: $shifts';
  }

  @override
  String get compareLegendUnrecorded => 'Sense anotar en algun';

  @override
  String compareUnrecordedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies sense anotar en algun',
      one: '1 dia sense anotar en algun',
    );
    return '$_temp0';
  }

  @override
  String get compareUnrecorded => 'sense anotar en algun';

  @override
  String get compareLoadFailed => 'No s’han pogut llegir els calendaris.';

  @override
  String get calendarsTitle => 'Calendaris';

  @override
  String get calendarsIntro =>
      'Cada calendari té el seu propi quadrant: el teu, el de la teva parella, una segona feina. Els tipus de torn són els mateixos a tots.';

  @override
  String get calendarsActiveBadge => 'Actiu';

  @override
  String get calendarsPrimaryBadge => 'Widget i alarmes';

  @override
  String get calendarsAdd => 'Calendari nou';

  @override
  String get calendarsNewTitle => 'Calendari nou';

  @override
  String get calendarsEditTitle => 'Edita el calendari';

  @override
  String get calendarsNameLabel => 'Nom';

  @override
  String get calendarsNameHint => 'Parella, segona feina…';

  @override
  String get calendarsColorLabel => 'Color';

  @override
  String calendarsColorOption(int index) {
    return 'Color $index';
  }

  @override
  String get calendarsCreate => 'Crea';

  @override
  String get calendarsMakePrimary => 'Usa’l per al widget i les alarmes';

  @override
  String get calendarsPrimaryHelp =>
      'El widget i les alarmes segueixen aquest calendari encara que n’estiguis mirant un altre.';

  @override
  String get calendarsArchive => 'Arxiva';

  @override
  String calendarsArchiveTitle(String name) {
    return 'Vols arxivar «$name»?';
  }

  @override
  String get calendarsArchiveBody =>
      'Ja no sortirà a la llista, però el podràs recuperar des d’«Arxivats». Els seus torns es queden desats al mòbil.';

  @override
  String calendarsArchivePrimaryNote(String name) {
    return 'El widget i les alarmes passaran a «$name».';
  }

  @override
  String calendarsArchivedSection(int count) {
    return 'Arxivats ($count)';
  }

  @override
  String get calendarsRestore => 'Recupera';

  @override
  String calendarsRestoreSemantic(String name) {
    return 'Recupera «$name»';
  }

  @override
  String calendarsRestored(String name) {
    return 'S’ha recuperat «$name»';
  }

  @override
  String get calendarsDelete => 'Esborra';

  @override
  String calendarsDeleteSemantic(String name) {
    return 'Esborra «$name» per sempre';
  }

  @override
  String calendarsDeleteTitle(String name) {
    return 'Vols esborrar «$name» per sempre?';
  }

  @override
  String get calendarsDeleteBody =>
      'S’esborraran d’aquest mòbil els seus torns, notes, tasques i canvis de torn. No es pot desfer. Abans desarem una còpia de seguretat per si la necessites.';

  @override
  String get calendarsDeleteConfirm => 'Esborra per sempre';

  @override
  String calendarsDeleted(String name) {
    return 'S’ha esborrat «$name»';
  }

  @override
  String get calendarsDeleteNotArchivedError =>
      'Només es poden esborrar els calendaris arxivats.';

  @override
  String get calendarsDeleteBackupFailed =>
      'No s’ha pogut desar la còpia de seguretat prèvia, així que no s’ha esborrat res. Revisa l’espai del mòbil i torna-ho a provar.';

  @override
  String get calendarsLastError =>
      'No pots arxivar l’últim calendari: sempre n’hi ha d’haver un.';

  @override
  String get calendarsNameRequired => 'Posa un nom al calendari.';

  @override
  String get calendarsNotFoundError => 'Aquest calendari ja no existeix.';

  @override
  String get calendarsSaveFailed =>
      'No s’ha pogut desar el calendari. Torna-ho a provar.';

  @override
  String calendarsSwitcherLabel(String name) {
    return 'Calendari $name. Canvia de calendari';
  }

  @override
  String get calendarsSwitcherTitle => 'Canvia de calendari';

  @override
  String get calendarsSwitchFailed => 'No s’ha pogut canviar de calendari.';

  @override
  String get calendarsManage => 'Gestiona els calendaris';

  @override
  String get holidayImportAction => 'Porta festius del calendari del mòbil';

  @override
  String get holidayImportTitle => 'Festius';

  @override
  String get holidayImportHelp =>
      'Només esdeveniments de tot el dia. Tot es queda al teu mòbil; el teu calendari no canvia.';

  @override
  String get holidayImportRangeHelp => 'D’entrada, aquest any i el següent.';

  @override
  String get holidayImportSkipped => 'Ja existeix · s’omet';

  @override
  String get holidayImportReady => 'S’afegirà';

  @override
  String holidayImportIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S’ometen $count esdeveniments amb hora.',
      one: 'S’omet 1 esdeveniment amb hora.',
    );
    return '$_temp0';
  }

  @override
  String holidayImportCapped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esdeveniments superen 31 dies: es retallen.',
      one: '1 esdeveniment supera 31 dies: es retalla.',
    );
    return '$_temp0';
  }

  @override
  String holidayImportAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afegeix $count festius',
      one: 'Afegeix 1 festiu',
    );
    return '$_temp0';
  }

  @override
  String holidayImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count festius afegits',
      one: '1 festiu afegit',
    );
    return '$_temp0';
  }

  @override
  String get holidayImportEmpty => 'No hi ha festius nous.';

  @override
  String get holidayImportPreviewHelp =>
      'Les dates que ja tenen festiu s’ometen.';

  @override
  String get holidaysSettingsRegionTitle => 'Comunitat autònoma';

  @override
  String get holidaysSettingsRegionUnset => 'Sense triar';

  @override
  String get holidaysSettingsRegionClear => 'Sense comunitat';

  @override
  String get holidaysSettingsCountryTitle => 'País';

  @override
  String get holidaysSettingsCountryOther =>
      'Un altre país: sense festius oficials';

  @override
  String get holidaysSettingsCountryNone => 'Sense festius oficials';

  @override
  String get holidaysSettingsMunicipalityTitle => 'Municipi';

  @override
  String get holidaysSettingsMunicipalityNone => 'Cap';

  @override
  String get holidaysSettingsMunicipalitySearch => 'Cerca el municipi';

  @override
  String holidaysSettingsMunicipalityNoMatch(String query) {
    return 'Cap municipi no coincideix amb «$query»';
  }

  @override
  String get holidaysSettingsMunicipalityLoadFailed =>
      'No s’ha pogut carregar la llista de municipis.';

  @override
  String get holidaysSettingsStatusNoRegion =>
      'Sense comunitat només surten els festius estatals. Tria la teva per veure els autonòmics.';

  @override
  String get holidaysSettingsStatusNoMunicipality =>
      'Tria el teu municipi per veure’n els festius locals, o afegeix-los tu a sota.';

  @override
  String holidaysSettingsStatusCountryNoData(String country) {
    return 'Encara no tenim els festius oficials de $country: afegeix els teus a sota';
  }

  @override
  String get holidaysSettingsStatusNoOfficial =>
      'Sense festius oficials: només surten els que afegeixes tu a sota';

  @override
  String holidaysSettingsStatusLocalIncluded(String municipality) {
    return 'Festius locals de $municipality: inclosos';
  }

  @override
  String holidaysSettingsStatusYearPending(String year) {
    return 'Els festius oficials del $year arribaran amb una actualització';
  }

  @override
  String get holidaysSettingsStatusLocalMissing =>
      'Encara no tenim els del teu municipi: afegeix-los tu a sota';

  @override
  String holidaysSettingsStatusLocalMissingYear(
    String municipality,
    String year,
  ) {
    return 'Encara no tenim els de $municipality del $year: afegeix-los tu a sota';
  }

  @override
  String get holidaysSubdivisionKindState => 'Estat';

  @override
  String get holidaysSubdivisionKindFederalState => 'Estat federat';

  @override
  String get holidaysSubdivisionKindProvince => 'Província';

  @override
  String get holidaysSubdivisionKindRegion => 'Regió';

  @override
  String get holidaysSubdivisionKindNation => 'Nació';

  @override
  String get holidaysSubdivisionKindCanton => 'Cantó';

  @override
  String get holidaysSubdivisionKindCity => 'Ciutat';

  @override
  String get holidaysSubdivisionKindCityOrRegion => 'Ciutat o regió';

  @override
  String get holidaysSubdivisionKindDepartment => 'Departament';

  @override
  String get holidaysSubdivisionSearch => 'Cerca';

  @override
  String get holidaysSettingsStatusNoSubdivision =>
      'Sense triar només surten els festius de tot el país. Tria el teu per veure també els de la teva zona.';

  @override
  String get holidaysSettingsAdd => 'Afegeix un festiu local';

  @override
  String get holidaysSettingsAddName => 'Nom';

  @override
  String get holidaysSettingsAddDefaultName => 'Festa local';

  @override
  String holidaysSettingsEmptyYear(String year) {
    return 'Encara no tenim els festius del $year.';
  }

  @override
  String get holidaysSettingsScopeNational => 'Estatal';

  @override
  String get holidaysSettingsScopeLocal => 'Local';

  @override
  String get holidaysSettingsScopeUser => 'Teu';

  @override
  String holidaysSettingsNoteReplaces(String name) {
    return 'Substitueix: $name';
  }

  @override
  String holidaysSettingsNoteCovered(String name) {
    return 'Al teu calendari el tapa «$name»';
  }

  @override
  String holidaysSettingsSubstitutedTitle(String region) {
    return 'No són festius a: $region';
  }

  @override
  String get holidaysSettingsSubstitutedBody =>
      'Una comunitat pot canviar aquests festius estatals per uns de propis.';

  @override
  String get holidaysSettingsRemove => 'Treu el festiu';

  @override
  String holidaysSettingsRemoved(String name) {
    return 'Festiu tret: $name';
  }

  @override
  String holidaysSettingsRowSemantics(String date, String name, String scope) {
    return '$date. $name. $scope';
  }

  @override
  String alarmTitle(String name, String start) {
    return 'Torn: $name a les $start';
  }

  @override
  String alarmBody(String name, String start, String end) {
    return '$name: de $start a $end';
  }

  @override
  String get alarmChannelName => 'Alarmes de torn';

  @override
  String get alarmChannelDescription => 'T’avisa abans que comenci cada torn.';

  @override
  String alarmsNotifDayBeforeTitle(String name, String start) {
    return 'Demà: $name a les $start';
  }

  @override
  String get alarmsNotifSnooze => 'Ajorna 10 min';

  @override
  String get alarmsNotifAwake => 'Ja estic despert';

  @override
  String get alarmsNotifTestTitle => 'Avís de prova';

  @override
  String get alarmsNotifTestBody => 'Així t’avisarà Turnly abans del teu torn.';

  @override
  String get alarmsRowOn => 'Activades';

  @override
  String get alarmsRowOff => 'Desactivades';

  @override
  String get alarmsMasterTitle => 'Avisa abans de cada torn';

  @override
  String get alarmsMasterHelp =>
      'Un avís al mòbil, sense connexió i sense compte.';

  @override
  String get alarmsPermOkTitle => 'Tot a punt';

  @override
  String get alarmsPermOkBody =>
      'Les notificacions i les alarmes a l’hora exacta estan permeses.';

  @override
  String get alarmsPermOkBodyIos => 'Les notificacions estan permeses.';

  @override
  String get alarmsPermNotifTitle => 'Falten les notificacions';

  @override
  String get alarmsPermNotifBody =>
      'Sense el permís de notificacions, Turnly no et pot avisar. Si no et surt la finestra per permetre-les, activa-les a la configuració del sistema.';

  @override
  String get alarmsPermNotifAllow => 'Permet';

  @override
  String get alarmsPermNotifBlockedBody =>
      'Android ja no et pregunta per les notificacions. Activa-les a la configuració del sistema i Turnly et podrà avisar.';

  @override
  String get alarmsPermNotifBlockedBodyIos =>
      'L’iOS ja no et pregunta per les notificacions. Activa-les a Configuració › Turnly › Notificacions i Turnly et podrà avisar.';

  @override
  String get alarmsPermNotifOpenSettings => 'Obre la configuració';

  @override
  String get alarmsPermExactTitle => 'Alarmes i recordatoris';

  @override
  String get alarmsPermExactBody =>
      'Les alarmes poden arribar amb uns minuts de retard. Perquè sonin a l’hora exacta, permet «Alarmes i recordatoris» a la configuració del sistema.';

  @override
  String get alarmsPermExactOpen => 'Obre la configuració';

  @override
  String get alarmsSectionTypes => 'Tipus de torn';

  @override
  String get alarmsTypesEmpty =>
      'Cap dels teus torns no té horari. Posa-li hora a Els meus torns perquè Turnly et pugui avisar.';

  @override
  String get alarmsBeforeTitle => 'Abans del torn';

  @override
  String get alarmsBeforeAtStart => 'En començar';

  @override
  String get alarmsBeforeSheetTitle => 'Quanta antelació';

  @override
  String get alarmsBeforeCustom => 'Personalitzat';

  @override
  String get alarmsBeforeCustomTitle => 'Antelació personalitzada';

  @override
  String get alarmsBeforeCustomHelp =>
      'Hores i minuts abans que comenci el torn.';

  @override
  String get alarmsBeforeCustomApply => 'Desa';

  @override
  String get alarmsSecondSegmentTitle => 'Avisa també abans del segon tram';

  @override
  String get alarmsSecondSegmentHelper =>
      'Un segon avís, amb la mateixa antelació, abans de tornar a la feina.';

  @override
  String get alarmsDayBeforeTitle => 'Avís el dia abans';

  @override
  String alarmsDayBeforeAt(String time) {
    return 'A les $time';
  }

  @override
  String alarmsTypePauseLine(String timing) {
    return 'Pausa: $timing';
  }

  @override
  String get alarmsDayBeforeTimeTitle => 'Hora de l’avís';

  @override
  String get alarmsLabelTitle => 'Text de l’avís';

  @override
  String get alarmsLabelDefault => 'El de sempre';

  @override
  String get alarmsLabelHint => 'Per exemple: A treballar';

  @override
  String get alarmsLabelApply => 'Desa';

  @override
  String get alarmsLabelReset => 'Fes servir el de sempre';

  @override
  String get alarmsTestButton => 'Prova l’avís';

  @override
  String get alarmsTestScheduled => 'T’avisarem d’aquí a 10 segons.';

  @override
  String get alarmsTestDenied =>
      'Sense el permís de notificacions no podem provar l’avís.';

  @override
  String alarmsNextLine(String when, String shift) {
    return 'Proper avís: $when · $shift';
  }

  @override
  String alarmsNextLineDayBefore(String when, String shift) {
    return 'Proper avís: $when · $shift, el dia abans';
  }

  @override
  String alarmsNextWhen(String weekday, int day, String month, String time) {
    return '$weekday $day $month, $time';
  }

  @override
  String get alarmsNextNone => 'No hi ha cap avís previst els propers dies.';

  @override
  String get alarmsNextOff => 'Les alarmes estan desactivades.';

  @override
  String alarmsScheduledUntil(String date) {
    return 'Avisos programats fins al $date';
  }

  @override
  String get alarmsSyncFailedTitle => 'Avisos sense actualitzar';

  @override
  String get alarmsSyncFailedBody =>
      'No hem pogut programar tots els avisos al dispositiu. Pot ser que en falti algun o que en soni un d’antic.';

  @override
  String get alarmsRenewalTitle => 'Avisos de torn';

  @override
  String alarmsRenewalBody(String date) {
    return 'Els teus avisos de torn arriben fins al $date. Obre Turnly per programar els següents.';
  }

  @override
  String get alarmsSkipDay => 'Sense alarma aquest dia';

  @override
  String get alarmsReminderTitle => 'Recordatori';

  @override
  String get alarmsReminderEmptyBody => 'Tens un recordatori per a avui';

  @override
  String get alarmsReminderChannelName => 'Recordatoris de notes';

  @override
  String get alarmsReminderChannelDescription =>
      'T’avisa a l’hora que triïs a la nota d’un dia.';

  @override
  String get alarmsPauseTitle => 'Toca pausa';

  @override
  String get alarmsPauseChannelName => 'Avisos de pausa';

  @override
  String get alarmsPauseChannelDescription =>
      'T’avisa a mig torn perquè facis una pausa.';

  @override
  String get dayReminderAdd => 'Avisa’m';

  @override
  String dayReminderAt(String time) {
    return 'Avís a les $time';
  }

  @override
  String get dayReminderChange => 'Canvia l’hora de l’avís';

  @override
  String get dayReminderRemove => 'Treu l’avís';

  @override
  String get dayReminderRemoved => 'Avís tret';

  @override
  String get dayReminderPickHelp => 'Hora de l’avís';

  @override
  String get dayReminderPast => 'Aquesta hora ja ha passat: no sonarà.';

  @override
  String get dayReminderNoPermission =>
      'Les notificacions estan desactivades, així que l’avís no sonarà. Activa-les a la configuració del mòbil.';

  @override
  String get dayReminderOnlyPrimary =>
      'Només sonen els avisos del calendari principal.';

  @override
  String agendaSemanticsReminder(String time) {
    return 'avís a les $time';
  }

  @override
  String get dndSection => 'No molestis durant el torn';

  @override
  String get dndMasterTitle => 'Silencia el mòbil durant els meus torns';

  @override
  String get dndMasterHelp =>
      'S’activa «No molestis» quan comença el torn i es desactiva quan acaba.';

  @override
  String get dndFilterTitle => 'Què deixa passar';

  @override
  String get dndFilterSheetTitle => 'Què deixa passar durant el torn';

  @override
  String get dndFilterAll => 'Tot';

  @override
  String get dndFilterPriority => 'Només el que és prioritari';

  @override
  String get dndFilterAlarms => 'Només les alarmes';

  @override
  String get dndFilterNone => 'Silenci total';

  @override
  String get dndPermOkTitle => 'Tot a punt';

  @override
  String get dndPermOkBody =>
      'Turnly pot activar «No molestis» al mòbil durant els teus torns. Es programa com una alarma del sistema: el rellotge pot mostrar l’inici o el final del torn com a propera alarma.';

  @override
  String get dndPermTitle => 'Falta l’accés a No molestis';

  @override
  String get dndPermBody =>
      'Per silenciar el mòbil durant el torn, permet que Turnly accedeixi a «No molestis» a la configuració del sistema.';

  @override
  String get dndPermOpen => 'Obre la configuració';

  @override
  String get dndShiftSection => 'No molestis';

  @override
  String get dndShiftSwitch => 'Activa No molestis durant aquest torn';

  @override
  String get dndShiftHelper => 'El mòbil se silencia mentre fas aquest torn.';

  @override
  String get shiftTypesAlarmSection => 'Alarma';

  @override
  String get shiftTypesSoundLabel => 'So';

  @override
  String get shiftTypesSoundHelper =>
      'Sona amb el volum de les alarmes, quan activis l’alarma d’aquest torn a Configuració.';

  @override
  String get shiftTypesSoundDefault => 'Predeterminat';

  @override
  String get shiftTypesSoundCustom => 'So del mòbil';

  @override
  String get shiftTypesSoundMissing => 'No disponible: sona el predeterminat';

  @override
  String get shiftTypesSoundReset => 'Fes servir el predeterminat';

  @override
  String get shiftTypesPauseSection => 'Avís de pausa';

  @override
  String get shiftTypesPauseSwitch => 'Avisa’m per fer una pausa';

  @override
  String shiftTypesPauseHelperLong(String duration) {
    return 'Aquest torn dura $duration: sol anar bé parar una estona a mig torn.';
  }

  @override
  String get shiftTypesPauseHelperShort =>
      'Un avís a mig torn per recordar-te de parar.';

  @override
  String get shiftTypesPauseWhen => 'Quan';

  @override
  String get shiftTypesPauseMid => 'A mig torn';

  @override
  String shiftTypesPauseAfter(String duration) {
    return '$duration després de començar';
  }

  @override
  String get shiftTypesPauseSheetTitle => 'Quan t’avisem';

  @override
  String get shiftTypesPauseCustomTitle => 'Temps des de l’inici';

  @override
  String get shiftTypesPauseCustomHelp =>
      'Hores i minuts després que comenci el torn.';

  @override
  String get shiftTypesPauseSplitNote =>
      'En un torn partit, l’avís va al tram més llarg.';

  @override
  String get shiftTypesPauseOutside =>
      'Aquest temps és més llarg que el torn: no sonarà.';

  @override
  String get shiftTypesPauseAlarmsOff =>
      'Les alarmes estan desactivades. Activa-les a Configuració › Alarmes perquè soni l’avís.';

  @override
  String get catalogShiftMorningName => 'Matí';

  @override
  String get catalogShiftMorningCode => 'M';

  @override
  String get catalogShiftAfternoonName => 'Tarda';

  @override
  String get catalogShiftAfternoonCode => 'T';

  @override
  String get catalogShiftNightName => 'Nit';

  @override
  String get catalogShiftNightCode => 'N';

  @override
  String get catalogShiftRestName => 'Lliure';

  @override
  String get catalogShiftRestCode => 'L';

  @override
  String get catalogShiftGuard24Name => 'Guàrdia 24 h';

  @override
  String get catalogShiftGuard24Code => 'G';

  @override
  String get catalogShiftPostNightName => 'Sortint';

  @override
  String get catalogShiftPostNightCode => 'S';

  @override
  String get catalogShiftVacationName => 'Vacances';

  @override
  String get catalogShiftVacationCode => 'V';

  @override
  String get catalogShiftPersonalDayName => 'Lliure disposició';

  @override
  String get catalogShiftPersonalDayCode => 'LD';

  @override
  String get catalogShiftDay12Name => 'Dia 12 h';

  @override
  String get catalogShiftDay12Code => 'D';

  @override
  String get catalogShiftNight12Name => 'Nit 12 h';

  @override
  String get catalogShiftNight12Code => 'N12';

  @override
  String get catalogShiftSplitName => 'Partit';

  @override
  String get catalogShiftSplitCode => 'P';

  @override
  String get catalogPatternCorreturnosName => 'Torns rotatius';

  @override
  String get catalogPatternCorreturnosDescription =>
      '5 matins, 2 lliures, 5 tardes, 2 lliures, 5 nits, 2 lliures';

  @override
  String get catalogPattern24x72Name => '24 x 72';

  @override
  String get catalogPattern24x72Description =>
      'Guàrdia de 24 h i 72 h lliures (també 1-3)';

  @override
  String get catalogPattern12hName => '12 hores';

  @override
  String get catalogPattern12hDescription =>
      'Dia 12 h, nit 12 h, sortint i lliure';

  @override
  String get catalogPattern6x4Name => '6 x 4';

  @override
  String get catalogPattern6x4Description => '6 matins i 4 lliures';

  @override
  String get catalogPattern4x4Name => '4 x 4';

  @override
  String get catalogPattern4x4Description =>
      '4 dies de 12 h i 4 lliures, sense nits (4x4 o quatre i quatre)';

  @override
  String get catalogPattern5x2Name => '5 x 2';

  @override
  String get catalogPattern5x2Description =>
      '5 matins i 2 lliures (de dilluns a divendres)';

  @override
  String get catalogPattern223Name => '2-2-3';

  @override
  String get catalogPattern223Description =>
      'Dos dies de 12 h, dos lliures, tres de 12 h, dos lliures, dos de 12 h i tres lliures (també 2-2-3-2-2-3). També es coneix com a Pitman o Panamà.';

  @override
  String get catalogPatternContinentalName => 'Continental';

  @override
  String get catalogPatternContinentalDescription =>
      'Torn continu de 28 dies amb 4 equips: blocs de 2 i 3 matins, tardes i nits, i 7 lliures';

  @override
  String get catalogPatternDupontName => 'DuPont';

  @override
  String get catalogPatternDupontDescription =>
      'Cicle de 28 dies en torns de 12 h: 4 nits, 3 lliures, 3 dies, 1 lliure, 3 nits, 3 lliures, 4 dies i 7 lliures';

  @override
  String get catalogPatternPn2226Name => 'Policia Nacional 2-2-2-6';

  @override
  String get catalogPatternPn2226Description =>
      '2 matins, 2 tardes, 2 nits, sortint i 5 lliures (el 6x6 de la Policia Nacional)';

  @override
  String get catalogPatternGuard14Name => 'Guàrdia 1-4';

  @override
  String get catalogPatternGuard14Description =>
      'Guàrdia de 24 h i 4 dies lliures (1 guàrdia i 4 lliures)';

  @override
  String get catalogPattern4x4NightsName => '4 x 4 amb nits';

  @override
  String get catalogPattern4x4NightsDescription =>
      '4 dies de 12 h, 4 lliures, 4 nits de 12 h i 4 lliures';

  @override
  String get catalogPatternGuard2448Name => 'Guàrdia 24/48';

  @override
  String get catalogPatternGuard2448Description =>
      'Guàrdia de 24 h i 48 h lliures (24/48)';

  @override
  String get catalogPattern6x6Name => '6 x 6';

  @override
  String get catalogPattern6x6Description =>
      '6 dies de feina i 6 lliures (6x6). Tria el teu torn de feina.';

  @override
  String get catalogPattern7x7Name => '7 x 7';

  @override
  String get catalogPattern7x7Description =>
      '7 dies de feina i 7 lliures (7x7). Tria el teu torn de feina.';

  @override
  String get catalogPattern14x14Name => '14 x 14';

  @override
  String get catalogPattern14x14Description =>
      '14 dies de feina i 14 lliures (14x14). Tria el teu torn de feina.';

  @override
  String get holidayNameNewYear => 'Cap d’Any';

  @override
  String get holidayNameEpiphany => 'Reis';

  @override
  String get holidayNameMaundyThursday => 'Dijous Sant';

  @override
  String get holidayNameGoodFriday => 'Divendres Sant';

  @override
  String get holidayNameEasterMonday => 'Dilluns de Pasqua';

  @override
  String get holidayNameLabourDay => 'Festa del Treball';

  @override
  String get holidayNameAssumption => 'L’Assumpció';

  @override
  String get holidayNameNationalDay => 'Festa Nacional d’Espanya';

  @override
  String get holidayNameAllSaints => 'Tots Sants';

  @override
  String get holidayNameConstitution => 'Dia de la Constitució';

  @override
  String get holidayNameImmaculate => 'La Immaculada';

  @override
  String get holidayNameChristmas => 'Nadal';

  @override
  String get holidayNameStStephen => 'Sant Esteve';

  @override
  String get holidayNameStJoseph => 'Sant Josep';

  @override
  String get holidayNameStJames => 'Sant Jaume';

  @override
  String get holidayNameGaliciaDay => 'Dia de Galícia';

  @override
  String get holidayNameStJamesGalicia => 'Sant Jaume / Dia de Galícia';

  @override
  String get holidayNameCataloniaDay => 'Diada Nacional de Catalunya';

  @override
  String get holidayNameBasqueDay => 'Dia del País Basc';

  @override
  String get holidayNameStJohn => 'Sant Joan';

  @override
  String get holidayNameAndalusiaDay => 'Dia d’Andalusia';

  @override
  String get holidayNameDayAfterAllSaints => 'Dia després de Tots Sants';

  @override
  String get holidayNameMondayAfterConstitution =>
      'Dilluns següent al Dia de la Constitució';

  @override
  String get holidayNameAragonDay => 'Sant Jordi / Dia d’Aragó';

  @override
  String get holidayNameAsturiasDay => 'Dia d’Astúries';

  @override
  String get holidayNameCantabriaInstitutionsDay =>
      'Dia de les Institucions de Cantàbria';

  @override
  String get holidayNameBienAparecida => 'La Bien Aparecida';

  @override
  String get holidayNameEidAdha => 'Festa del Sacrifici (Eid al-Adha)';

  @override
  String get holidayNameEidFitr => 'Festa de l’Eid al-Fitr';

  @override
  String get holidayNameOurLadyAfrica => 'Nostra Senyora d’Àfrica';

  @override
  String get holidayNameCeutaDay => 'Dia de Ceuta';

  @override
  String get holidayNameCastileLeonDay => 'Festa de Castella i Lleó';

  @override
  String get holidayNameCorpusChristi => 'Corpus Christi';

  @override
  String get holidayNameCanaryDay => 'Dia de Canàries';

  @override
  String get holidayNameExtremaduraDay => 'Dia d’Extremadura';

  @override
  String get holidayNameMurciaDay => 'Dia de la Regió de Múrcia';

  @override
  String get holidayNameMadridDay => 'Festa de la Comunitat de Madrid';

  @override
  String get holidayNameRiojaDay => 'Dia de La Rioja';

  @override
  String get holidayNameValencianDay => 'Dia de la Comunitat Valenciana';

  @override
  String get holidayNameBalearicDay => 'Dia de les Illes Balears';

  @override
  String get holidayNameMondayAfterBalearicDay =>
      'Dilluns següent al Dia de les Illes Balears';

  @override
  String get holidayNameCastillaMancha => 'Dia de Castella-la Manxa';

  @override
  String get holidayNameAugustReplacement => 'Substitució del 15 d’agost';

  @override
  String get holidayNameMondayAfterAssumption =>
      'Dilluns següent a l’Assumpció';

  @override
  String get holidayNameAssumptionMoved => 'Trasllat de l’Assumpció';

  @override
  String get holidayNameGalicianLettersDay => 'Dia de les Lletres Gallegues';

  @override
  String get holidayNameFirstBasqueGovernment =>
      'Aniversari del primer Govern Basc';

  @override
  String get holidayNameIslandPino => 'Festa insular (Nostra Senyora del Pino)';

  @override
  String get holidayNameIslandPena =>
      'Festa insular (Nostra Senyora de la Peña)';

  @override
  String get holidayNameIslandVolcanoes =>
      'Festa insular (Nostra Senyora dels Volcans)';

  @override
  String get holidayNameIslandCandelaria =>
      'Festa insular (Mare de Déu de la Candelaria)';

  @override
  String get holidayNameIslandGuadalupe =>
      'Festa insular (Nostra Senyora de Guadalupe)';

  @override
  String get holidayNameIslandNieves =>
      'Festa insular (Nostra Senyora de les Neus)';

  @override
  String get holidayNameIslandReyes =>
      'Festa insular (Nostra Senyora dels Reis)';

  @override
  String holidayNameLocalFeast(String place) {
    return 'Festa local ($place)';
  }

  @override
  String get catalogCalendarMainName => 'El meu quadrant';

  @override
  String get historyUndone => 'Canvi desfet';

  @override
  String get historyRedone => 'Canvi refet';

  @override
  String get historyNothingToUndo => 'Res a desfer';

  @override
  String get historyNothingToRedo => 'Res a refer';

  @override
  String get monthPresentationGrid => 'Quadrícula';

  @override
  String get monthPresentationList => 'Llista';

  @override
  String get monthSelectDays => 'Selecciona dies';

  @override
  String get monthNavMonth => 'Mes';

  @override
  String get monthNavRotation => 'Rotació';

  @override
  String get monthNavAgenda => 'Agenda';

  @override
  String get monthNavSummary => 'Resum';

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
    return 'Per completar: $hours';
  }

  @override
  String monthStripOver(String hours) {
    return '$hours de més';
  }

  @override
  String monthStripNextOff(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Pròxim dia lliure: $date, d’aquí a $days dies',
      one: 'Pròxim dia lliure: $date, d’aquí a 1 dia',
    );
    return '$_temp0';
  }

  @override
  String monthStripFirstOff(String date) {
    return 'Primer dia lliure: $date';
  }

  @override
  String monthStripLabel(String facts) {
    return 'Resum del mes: $facts';
  }

  @override
  String get todayCardCollapse => 'Plega la targeta d’avui';

  @override
  String get todayCardExpand => 'Desplega la targeta d’avui';

  @override
  String get monthSelectDay => 'Toca per triar aquest dia';

  @override
  String get monthListRecommended =>
      'Llista recomanada per veure els horaris complets i el text gran.';

  @override
  String get monthListSelected => 'Presentació de llista';

  @override
  String get monthGridSelected => 'Presentació de quadrícula';

  @override
  String get absenceRowTitle => 'Vacances i permisos';

  @override
  String get absenceRowSubtitle => 'Dies permesos, usats i els que et queden';

  @override
  String get absenceTitle => 'Vacances i permisos';

  @override
  String get absenceYearPrevious => 'Any anterior';

  @override
  String get absenceYearNext => 'Any següent';

  @override
  String absenceDays(num days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dies',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get absenceEmptyTitle => 'Encara no hi ha saldos';

  @override
  String get absenceEmptyBody =>
      'Crea un saldo (vacances, assumptes particulars…) i l’app compta els dies a partir del teu quadrant.';

  @override
  String get absenceAdd => 'Afegeix un saldo';

  @override
  String get absenceContinueSeries => 'Continua una sèrie';

  @override
  String get absenceContinueSeriesHelper =>
      'Si continues la sèrie d’un any anterior, se’n copien el nom, els tipus i el topall, i el que et va sobrar s’arrossega. Tu només omples els dies permesos.';

  @override
  String get absenceCopyNextYear => 'Copia a l’any següent';

  @override
  String absenceCopiedNextYear(int year) {
    return 'Saldo copiat a $year.';
  }

  @override
  String absenceLeftCaption(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dies que et queden',
      one: 'dia que et queda',
    );
    return '$_temp0';
  }

  @override
  String absenceLeftSemantics(String name, String days) {
    return '$name: et queden $days';
  }

  @override
  String get absenceAllowed => 'Permesos';

  @override
  String get absenceWorkingDaysNote => 'En dies hàbils';

  @override
  String get absenceCarried => 'Arrossegats';

  @override
  String get absenceAdjustment => 'Ajustos';

  @override
  String get absenceEnjoyed => 'Gaudits';

  @override
  String get absencePlanned => 'Planificats';

  @override
  String absenceCarriedUntil(String date) {
    return 'Caduquen el $date';
  }

  @override
  String get absenceCarriedNoExpiry => 'Sense caducitat';

  @override
  String absenceCarriedExpired(String date) {
    return 'Van caducar el $date';
  }

  @override
  String absenceWarnExpiring(String days, String date) {
    return 'Et queden $days de l’any anterior que caduquen el $date.';
  }

  @override
  String absenceWarnPlanned(String planned, String left) {
    return 'Has planificat més dels que tens: $planned planificats i $left disponibles.';
  }

  @override
  String get absenceNewTitle => 'Nou saldo';

  @override
  String get absenceEditTitle => 'Edita el saldo';

  @override
  String absenceEditTooltip(String name) {
    return 'Edita $name';
  }

  @override
  String get absenceFieldName => 'Nom';

  @override
  String get absenceFieldNameHint => 'Vacances';

  @override
  String get absenceFieldAllowed => 'Dies permesos';

  @override
  String get absenceFieldAllowedHelper =>
      'Els que et corresponen aquest any, sense comptar els que arrossegues.';

  @override
  String get absenceFieldAdjustment => 'Ajust manual';

  @override
  String get absenceFieldAdjustmentHelper =>
      'Suma o resta dies a mà: els que ja vas gastar abans d’usar l’app o un dia extra que t’han donat. Admet negatius.';

  @override
  String get absenceDaysSuffix => 'dies';

  @override
  String get absenceFieldCarry => 'Arrossega el que sobri de l’any anterior';

  @override
  String get absenceFieldWorkingDays => 'Compta només els dies hàbils';

  @override
  String get absenceFieldWorkingDaysHelper =>
      'De dilluns a divendres, sense els festius del teu calendari: un dia pintat en cap de setmana o en festiu no gasta saldo.';

  @override
  String get absenceFieldCarryCap => 'Màxim que s’arrossega';

  @override
  String get absenceFieldCarryCapHelper => 'Deixa-ho buit si s’arrossega tot.';

  @override
  String get absenceFieldExpiry => 'Caduquen el';

  @override
  String get absenceFieldExpiryNone => 'Sense caducitat';

  @override
  String get absenceFieldExpiryClear => 'Treu la caducitat';

  @override
  String get absenceFieldTypes => 'Tipus de torn que compten';

  @override
  String get absenceFieldTypesHelper =>
      'Cada dia pintat amb un d’aquests tipus gasta un dia d’aquest saldo.';

  @override
  String get absenceFieldTypesNone =>
      'No tens tipus de torn d’absència. Crea’n un a Els meus torns amb la categoria Absència.';

  @override
  String absenceInvalidName(int max) {
    return 'Posa-hi un nom (màxim $max lletres).';
  }

  @override
  String get absenceInvalidAllowed =>
      'Escriu un nombre de dies vàlid, per exemple 22.';

  @override
  String get absenceInvalidAdjustment =>
      'Escriu dies en passos d’un quart, per exemple -1 o 0,5.';

  @override
  String get absenceInvalidCap => 'Escriu un màxim vàlid, per exemple 5.';

  @override
  String get absenceRemove => 'Treu el saldo';

  @override
  String get absenceRemoveTitle => 'Vols treure aquest saldo?';

  @override
  String absenceRemoveBody(String name, int year) {
    return 'S’esborra el saldo «$name» de $year. Els teus torns no canvien.';
  }

  @override
  String get absenceRemoveConfirm => 'Treu';

  @override
  String get absenceSaveFailed =>
      'No s’ha pogut desar el saldo. Torna-ho a provar.';

  @override
  String absenceSummaryLeft(String days, String name) {
    return 'Et queden $days de $name';
  }

  @override
  String get absenceSummaryOpen => 'Obre vacances i permisos';

  @override
  String get moneyNightPlusLabel => 'Plus nocturn per hora';

  @override
  String get moneyNightPlusHelper =>
      'S’afegeix per cada hora nocturna treballada.';

  @override
  String get moneyHolidayPlusLabel => 'Plus festiu per hora';

  @override
  String get moneyHolidayPlusHelper =>
      'S’afegeix per cada hora treballada en festiu.';

  @override
  String get moneyLocationLabel => 'Lloc';

  @override
  String get moneyLocationHint => 'Hospital, planta 3';

  @override
  String get moneyLocationHelper =>
      'Surt als informes (PDF i CSV) al costat del nom del torn.';

  @override
  String get moneyExtraTitle => 'Import extra';

  @override
  String get moneyExtraHelper =>
      'Dietes, quilometratge, un bonus… Fes servir un import negatiu per a una deducció. S’afegeix a l’estimació del dia.';

  @override
  String get moneyExtraHint => 'Sense import';

  @override
  String get moneyExtraInvalid =>
      'Escriu un import vàlid, per exemple 25 o -10,50';

  @override
  String get moneyExtraClear => 'Treu l’import extra';

  @override
  String get moneySectionTitle => 'Hores i diners';

  @override
  String get moneyWithholdingTitle => 'Retenció (%)';

  @override
  String get moneyWithholdingSubtitle => 'Per calcular el net estimat';

  @override
  String moneyWithholdingValue(int percent) {
    return '$percent %';
  }

  @override
  String get moneyWithholdingNone => 'Sense retenció';

  @override
  String get moneyWithholdingHelper =>
      'El percentatge que et retenen de la nòmina (IRPF i cotitzacions). Amb aquest valor calculem un net aproximat; no substitueix la teva nòmina.';

  @override
  String get moneyWithholdingField => 'Percentatge de retenció';

  @override
  String get moneyWithholdingInvalid => 'Escriu un nombre enter entre 0 i 100.';

  @override
  String get closingDayTitle => 'Dia de tancament';

  @override
  String get closingDaySubtitle => 'L’últim dia del teu mes de nòmina';

  @override
  String get closingDayNone => 'Final de mes';

  @override
  String closingDayValue(int day) {
    return 'Dia $day';
  }

  @override
  String get closingDayField => 'Dia de tancament';

  @override
  String get closingDayHelper =>
      'Si cobres del 21 al 20, escriu 20: el resum de novembre anirà del 21 d’octubre al 20 de novembre. Deixa’l buit per comptar el mes natural.';

  @override
  String get closingDayInvalid =>
      'Escriu un dia de l’1 al 30, o deixa’l buit per al mes natural.';

  @override
  String get overtimeCapTitle => 'Límit d’hores extra';

  @override
  String get overtimeCapSubtitle => 'T’avisa al resum quan t’hi acostes';

  @override
  String get overtimeCapNone => 'Sense límit';

  @override
  String overtimeCapValueYear(int hours) {
    return '$hours h l’any';
  }

  @override
  String overtimeCapValueMonth(int hours) {
    return '$hours h al mes';
  }

  @override
  String get overtimeCapIntro =>
      'Compta les hores extra que anotes cada dia. L’Estatut dels Treballadors en fixa un màxim de 80 l’any; el teu conveni en pot fixar un altre.';

  @override
  String get overtimeCapPerYear => 'L’any';

  @override
  String get overtimeCapPerMonth => 'Al mes';

  @override
  String get overtimeCapField => 'Hores extra com a màxim';

  @override
  String get overtimeCapHoursSuffix => 'h';

  @override
  String overtimeCapInvalid(int max) {
    return 'Escriu un nombre enter d’hores entre 1 i $max.';
  }

  @override
  String get overtimeCapRemove => 'Treu el límit';

  @override
  String get overtimeCapUsedYear => 'Hores extra de l’any';

  @override
  String get overtimeCapUsedMonth => 'Hores extra del mes';

  @override
  String overtimeCapOf(String used, String cap) {
    return '$used de $cap';
  }

  @override
  String overtimeCapLeft(String left) {
    return 'Et queden $left';
  }

  @override
  String overtimeCapNear(String left) {
    return 'T’acostes al límit: et queden $left.';
  }

  @override
  String get overtimeCapReached => 'Has arribat al límit d’hores extra.';

  @override
  String overtimeCapOver(String excess) {
    return 'Has passat el límit d’hores extra en $excess.';
  }

  @override
  String get payTemplateTitle => 'Plantilla de plusos';

  @override
  String get payTemplateSubtitle => 'Sanitat pública, bombers o vigilants';

  @override
  String get payTemplateIntro =>
      'Omple d’una vegada els plusos dels teus torns de treball. La plantilla no porta imports, perquè canvien amb cada conveni i cada any: comencen a 0 i hi escrius els de la teva nòmina.';

  @override
  String get payTemplatePublicHealth => 'Sanitat pública';

  @override
  String get payTemplateFirefighters => 'Bombers';

  @override
  String get payTemplatePrivateSecurity => 'Vigilants de seguretat';

  @override
  String get payTemplateGuardPlus => 'Plus per guàrdia';

  @override
  String payTemplateGuardHelper(int hours) {
    return 'Se suma un cop per cada guàrdia: els torns de $hours h o més.';
  }

  @override
  String get payTemplateHolidayHelper =>
      'Se suma per cada hora treballada en festiu. Si una guàrdia passa a un festiu, només compten les hores d’aquell dia.';

  @override
  String get payTemplateAnnualHours => 'Jornada anual (opcional)';

  @override
  String get payTemplateAnnualHoursHelper =>
      'Es desa com el teu objectiu d’hores l’any. Deixa’l buit per no canviar-lo.';

  @override
  String payTemplateAnnualHoursSource(int hours) {
    return 'El conveni estatal d’empreses de seguretat fixa $hours h de treball efectiu l’any. Es desa com el teu objectiu d’hores l’any; canvia’l o esborra’l si el teu és un altre.';
  }

  @override
  String get payTemplateAnnualHoursNone => 'Sense canvis';

  @override
  String payTemplateAnnualHoursInvalid(int max) {
    return 'Escriu un nombre enter d’hores entre 1 i $max.';
  }

  @override
  String get payTemplateTypes => 'Tipus de torn als quals s’aplica';

  @override
  String get payTemplateTypesNone =>
      'No tens tipus de torn de treball amb horari per a aquesta plantilla. Crea’ls a Els meus torns.';

  @override
  String get payTemplateApply => 'Aplica';

  @override
  String payTemplateApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plantilla aplicada a $count tipus de torn.',
      one: 'Plantilla aplicada a 1 tipus de torn.',
      zero: 'Plantilla aplicada: no canvia cap tipus de torn.',
    );
    return '$_temp0';
  }

  @override
  String get moneyGross => 'Brut estimat';

  @override
  String get moneyNet => 'Net estimat';

  @override
  String moneyNetNote(int percent) {
    return 'Amb una retenció del $percent %';
  }

  @override
  String get moneyNetSetup => 'Posa la teva retenció per veure el net';

  @override
  String get moneyEarnedTitle => 'Guanyat fins ara';

  @override
  String get moneyEarnedNote =>
      'Els dies que han passat i el que has treballat avui, fins ara.';

  @override
  String get moneyModeQuarter => 'Trimestre';

  @override
  String moneyQuarterLabel(int quarter, int year) {
    return 'T$quarter $year';
  }

  @override
  String get moneyQuarterPrevious => 'Trimestre anterior';

  @override
  String get moneyQuarterNext => 'Trimestre següent';

  @override
  String get moneyBagTitle => 'Borsa d’hores';

  @override
  String moneyBagFavour(String hours) {
    return '$hours de més';
  }

  @override
  String moneyBagOwed(String hours) {
    return 'Et falten $hours';
  }

  @override
  String get moneyBagEven => 'A zero';

  @override
  String moneyBagNote(String month) {
    return 'Hores treballades menys objectiu, acumulades mes a mes fins a $month. El saldo de desembre passa al gener.';
  }

  @override
  String get moneyReportExtraColumn => 'Import extra';

  @override
  String get moneyReportExtraTotal => 'Imports extra';

  @override
  String get moneyPlusHint => 'Sense import';

  @override
  String get swapRowTitle => 'Llibre de canvis';

  @override
  String get swapRowSubtitle => 'Els torns que et deuen i els que els deus';

  @override
  String get swapTitle => 'Llibre de canvis';

  @override
  String get swapBalancesTitle => 'Balanç';

  @override
  String swapBalanceTheyOwe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em deu $count torns',
      one: 'Em deu 1 torn',
    );
    return '$_temp0';
  }

  @override
  String swapBalanceIOwe(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Li dec $count torns',
      one: 'Li dec 1 torn',
    );
    return '$_temp0';
  }

  @override
  String get swapBalanceEven => 'No res pendent';

  @override
  String get swapChangesTitle => 'Canvis';

  @override
  String get swapEmptyTitle => 'Encara no hi ha canvis';

  @override
  String get swapEmptyBody =>
      'Anota un canvi de torn amb un company i l’app recordarà qui et deu què.';

  @override
  String get swapAdd => 'Afegeix un canvi';

  @override
  String get swapNewTitle => 'Canvi nou';

  @override
  String get swapEditTitle => 'Edita el canvi';

  @override
  String get swapStagePending => 'Pendent';

  @override
  String get swapStageReturned => 'Amb data';

  @override
  String get swapStageSettled => 'Saldat';

  @override
  String get swapDirectionTheyOwe => 'Me’l deuen';

  @override
  String get swapDirectionIOwe => 'L’hi dec';

  @override
  String get swapFieldService => 'Dades del servei';

  @override
  String get swapFieldColleague => 'Amb qui';

  @override
  String get swapFieldColleagueHint => 'Per exemple: Marta';

  @override
  String get swapInvalidColleague => 'Escriu amb qui és el canvi.';

  @override
  String get swapInvalidNote => 'La nota és massa llarga. Escurça-la.';

  @override
  String get swapFieldDirection => 'Qui deu el torn';

  @override
  String get swapFieldDirectionHelper =>
      'Tria qui queda en deute amb el canvi.';

  @override
  String get swapFieldDate => 'El dia que cedeixes el torn';

  @override
  String get swapFieldReturnDate => 'El dia que reps el torn';

  @override
  String get swapFieldReturnNone => 'Encara no l’has rebut';

  @override
  String get swapFieldReturnClear => 'Treu el dia';

  @override
  String get swapFieldGivenTypes => 'El torn que cedeixes';

  @override
  String get swapFieldReceivedTypes => 'El torn que reps';

  @override
  String get swapFieldTypesHelper =>
      'Tria els torns del canvi per poder aplicar-lo al quadrant.';

  @override
  String get swapFieldNote => 'Nota';

  @override
  String get swapNoteHint => 'Per exemple: me’l torna el dilluns';

  @override
  String get swapRemove => 'Treu el canvi';

  @override
  String get swapRemoveTitle => 'Vols treure aquest canvi?';

  @override
  String swapRemoveBody(String name, String date) {
    return 'S’esborra el canvi amb $name del $date. Els teus torns no canvien.';
  }

  @override
  String get swapRemoveAppliedBody =>
      'Què vols fer amb els torns que va canviar?';

  @override
  String get swapRemoveAndRestore => 'Treu el canvi i restaura el teu quadrant';

  @override
  String get swapRemoveOnly => 'Treu només el canvi';

  @override
  String get swapSavedUnapplied =>
      'Desat. S’han restaurat els torns anteriors al teu quadrant';

  @override
  String get swapRemoveConfirm => 'Treu';

  @override
  String get swapSaveFailed =>
      'No s’ha pogut desar el canvi. Torna-ho a provar.';

  @override
  String get swapRemoved => 'Canvi tret';

  @override
  String swapEditTooltip(String name) {
    return 'Edita el canvi amb $name';
  }

  @override
  String get swapMarkReturned => 'Marca com a retornat';

  @override
  String get swapMarkReturnedTitle => 'Quin dia te’l tornen?';

  @override
  String get swapReturnDateSaved => 'Data de devolució desada';

  @override
  String get swapMarkSettled => 'Marca com a saldat';

  @override
  String get swapMarkedSettled => 'Canvi saldat';

  @override
  String get swapReopen => 'Marca com a pendent';

  @override
  String get swapReopened => 'El canvi torna a estar pendent';

  @override
  String get swapApplyToCalendar => 'Aplica al quadrant';

  @override
  String get swapUndoFromCalendar => 'Treu del quadrant';

  @override
  String get swapApplied => 'Canvi aplicat al quadrant';

  @override
  String get swapUnapplied => 'Canvi tret del quadrant';

  @override
  String get swapNothingToApply => 'Els dies ja estan com diu el canvi';

  @override
  String get swapNotApplied => 'Aquest canvi no està aplicat al quadrant';

  @override
  String get swapApplyStateApplied => 'Aplicat';

  @override
  String get swapApplyStatePending => 'Sense aplicar';

  @override
  String get swapApplyToggle => 'Canvia també el meu quadrant';

  @override
  String get swapApplyToggleOn =>
      'Els teus dies canvien en desar. Ho podràs desfer.';

  @override
  String get swapApplyToggleOff =>
      'Només s’anota el canvi: el teu quadrant no es toca.';

  @override
  String get swapApplyToggleNone =>
      'Tria els torns del canvi per poder canviar el teu quadrant.';

  @override
  String get swapApplyToggleDone => 'El teu quadrant ja està com diu el canvi.';

  @override
  String get swapSavedApplied => 'Desat i aplicat al teu quadrant';

  @override
  String get swapSavedNotApplied =>
      'Desat. El teu quadrant no canvia fins que l’apliquis';

  @override
  String get swapApplyAction => 'Aplica';

  @override
  String get swapDaySection => 'Canvi de torn';

  @override
  String get swapDayAdd => 'Anota un canvi';

  @override
  String get swapDayEmpty => 'Aquest dia no té cap canvi anotat.';

  @override
  String get swapMenuTooltip => 'Opcions del canvi';

  @override
  String get swapGivesLabel => 'Cedeixes';

  @override
  String get swapReceivesLabel => 'Reps';

  @override
  String get noteAttachmentsSection => 'Adjunts';

  @override
  String get noteAttachmentsEmptyTitle => 'Encara no hi ha fotos ni fitxers';

  @override
  String get noteAttachmentsEmptyBody =>
      'Pots afegir una foto, un fitxer o un dibuix a aquest dia.';

  @override
  String get noteAttachmentsAdd => 'Afegeix';

  @override
  String get noteAttachmentsAddPhoto => 'Fes una foto';

  @override
  String get noteAttachmentsAddGallery => 'Tria de la galeria';

  @override
  String get noteAttachmentsAddFile => 'Tria un fitxer';

  @override
  String get noteAttachmentsAddSketch => 'Dibuixa';

  @override
  String get noteAttachmentKindPhoto => 'Foto';

  @override
  String get noteAttachmentKindFile => 'Fitxer';

  @override
  String get noteAttachmentKindSketch => 'Dibuix';

  @override
  String noteAttachmentOpen(String name) {
    return 'Obre $name';
  }

  @override
  String noteAttachmentRemove(String name) {
    return 'Treu $name';
  }

  @override
  String noteAttachmentRemoveHint(String name) {
    return 'Mantén premut per treure $name';
  }

  @override
  String noteAttachmentRemoved(String name) {
    return 'S’ha tret $name';
  }

  @override
  String get noteAttachmentsViewerTitle => 'Adjunt';

  @override
  String get noteAttachmentTooLarge =>
      'Aquest fitxer és massa gran (el màxim són 50 MB).';

  @override
  String get noteAttachmentStoreFull => 'No queda espai per a més adjunts.';

  @override
  String get noteAttachmentUnreadable => 'No s’ha pogut llegir el fitxer.';

  @override
  String get noteAttachmentCameraDenied =>
      'Sense el permís no podem obrir la càmera.';

  @override
  String get noteAttachmentGalleryDenied =>
      'Sense el permís no podem obrir la galeria.';

  @override
  String get noteAttachmentFailed => 'No s’ha pogut desar l’adjunt.';

  @override
  String get noteAttachmentRemoveFailed => 'No s’ha pogut treure l’adjunt.';

  @override
  String get noteTasksSection => 'Tasques';

  @override
  String get noteTasksEmpty => 'Aquest dia no té tasques.';

  @override
  String get noteTasksAdd => 'Afegeix una tasca';

  @override
  String get noteTasksHint => 'Què cal fer';

  @override
  String get noteTasksInvalid => 'Escriu què cal fer.';

  @override
  String get noteTasksUndo => 'Desfés l’últim canvi de les tasques';

  @override
  String get noteTaskMenu => 'Opcions de la tasca';

  @override
  String get noteTaskMoveUp => 'Puja';

  @override
  String get noteTaskMoveDown => 'Baixa';

  @override
  String get noteTaskRemove => 'Treu la tasca';

  @override
  String get sketchTitle => 'Dibuix';

  @override
  String get sketchPen => 'Traç';

  @override
  String get sketchEraser => 'Esborrador';

  @override
  String get sketchUndo => 'Desfés el traç';

  @override
  String get sketchRedo => 'Refés el traç';

  @override
  String get sketchClear => 'Esborra el dibuix';

  @override
  String get sketchSave => 'Desa';

  @override
  String get sketchColor => 'Color del traç';

  @override
  String get sketchColorInk => 'Tinta';

  @override
  String get sketchColorAccent => 'Accent';

  @override
  String get sketchColorHighlight => 'Ambre';

  @override
  String get sketchColorHoliday => 'Vermell';

  @override
  String get sketchColorSuccess => 'Verd';

  @override
  String get sketchEmpty => 'Dibuixa alguna cosa per poder desar-la.';

  @override
  String get sketchFailed => 'No s’ha pogut desar el dibuix.';

  @override
  String get appearanceNoteInMonthTitle => 'Mostra la nota al mes';

  @override
  String get appearanceNoteInMonthSubtitle =>
      'La primera línia de la nota a la casella del dia';

  @override
  String get appearancePaintSoundTitle => 'So en pintar';

  @override
  String get appearancePaintSoundSubtitle =>
      'Un clic en pintar un dia, tret del mode silenci';

  @override
  String get appearancePresetsTitle => 'Paletes preparades';

  @override
  String get appearancePresetsNote =>
      'Canvien alhora el color dels torns que fan servir els colors de fàbrica. Els que hagis pintat al teu gust es queden igual.';

  @override
  String get appearancePresetsChoose => 'Tria';

  @override
  String get appearancePresetsApplied => 'Paleta aplicada. Pots desfer-ho.';

  @override
  String get appearancePresetSunset => 'Capvespre';

  @override
  String get appearancePresetSea => 'Mar';

  @override
  String get appearancePresetForest => 'Bosc';

  @override
  String get appearancePresetCandy => 'Caramel';

  @override
  String get appearancePresetNocturnal => 'Nit tancada';

  @override
  String get appearanceBackgroundTitle => 'Imatge de fons del calendari';

  @override
  String get appearanceBackgroundChoose => 'Tria';

  @override
  String get appearanceBackgroundChange => 'Canvia';

  @override
  String get appearanceBackgroundPick => 'Tria de la galeria';

  @override
  String get appearanceBackgroundRemove => 'Treu la imatge';

  @override
  String get appearanceBackgroundOnDevice =>
      'Es queda en aquest mòbil: no viatja amb la còpia de seguretat';

  @override
  String get appearanceBackgroundNote =>
      'Es tria de la teva galeria i es veu darrere del mes, amb un vel perquè tot es llegeixi bé. Les caselles del torn no canvien.';

  @override
  String get appearanceBackgroundTooLarge =>
      'Aquesta imatge és massa gran. Prova’n una de més petita.';

  @override
  String get appearanceBackgroundFailed => 'No s’ha pogut desar la imatge.';

  @override
  String get widgetAddFourWeeks => 'Quatre setmanes: un mes';

  @override
  String get widgetNameFourWeeks => 'Quatre setmanes';

  @override
  String get widgetDescFourWeeks => 'El mes per setmanes';

  @override
  String get compareSelectorTitle => 'Calendaris comparats';

  @override
  String get compareSelectorAction => 'Canvia';

  @override
  String get compareSheetHint => 'Pots comparar de 2 a 6 calendaris.';

  @override
  String get compareSheetDone => 'Fet';

  @override
  String get compareSheetMinWarning =>
      'Fan falta com a mínim 2 calendaris per comparar.';

  @override
  String get compareSheetMaxWarning => 'Ja compares 6 calendaris, el màxim.';

  @override
  String get compareWeekendTitle => 'Caps de setmana lliures en comú';

  @override
  String compareWeekendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caps de setmana lliures en comú aquest mes',
      one: '1 cap de setmana lliure en comú aquest mes',
      zero: 'Cap cap de setmana lliure en comú aquest mes',
    );
    return '$_temp0';
  }

  @override
  String compareWeekendDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies de cap de setmana lliures en comú',
      one: '1 dia de cap de setmana lliure en comú',
    );
    return '$_temp0';
  }

  @override
  String compareWeekendSpoken(String saturday, String sunday) {
    return '$saturday i $sunday, lliures en comú';
  }

  @override
  String get compareTableNames => 'Calendaris';

  @override
  String get devEventsRowTitle => 'Cites del mòbil';

  @override
  String get devEventsRowSubtitle =>
      'Les cites del teu calendari al costat dels torns';

  @override
  String get devEventsTitle => 'Cites del mòbil';

  @override
  String get devEventsHelp =>
      'Tria els calendaris del mòbil les cites dels quals vols veure al costat dels torns. Turnly només els llegeix: no hi escriu ni hi canvia res.';

  @override
  String get devEventsPermissionTitle => 'Falta el permís del calendari';

  @override
  String get devEventsPermissionBody =>
      'Per llegir les cites del mòbil, Turnly necessita permís per veure els teus calendaris. No es demana en obrir l’app: només si ho acceptes aquí.';

  @override
  String get devEventsPermissionDeniedTitle =>
      'L’accés al calendari està desactivat';

  @override
  String get devEventsPermissionDeniedBody =>
      'Activa’l a la configuració del sistema (Permisos › Calendari) i torna aquí.';

  @override
  String get devEventsPermissionDeniedBodyIos =>
      'Activa’l a la configuració del sistema (Turnly › Calendaris) i torna aquí.';

  @override
  String get devEventsPermissionRestrictedTitle =>
      'Aquest mòbil no deixa fer servir el calendari';

  @override
  String get devEventsPermissionRestrictedBody =>
      'Pot ser un control parental o un perfil de feina. Sense aquest permís no es poden mostrar les cites.';

  @override
  String get devEventsPermissionDeclinedBody =>
      'No has donat el permís. Sense ell no podem llegir els teus calendaris, però pots permetre-ho ara.';

  @override
  String get devEventsPermissionAllow => 'Permet l’accés';

  @override
  String get devEventsPermissionSettings => 'Obre la configuració';

  @override
  String get devEventsPermissionRecheck => 'Torna-ho a comprovar';

  @override
  String get devEventsCalendarsTitle => 'Calendaris del mòbil';

  @override
  String devEventsChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calendaris triats',
      one: '1 calendari triat',
    );
    return '$_temp0';
  }

  @override
  String get devEventsEmptyTitle => 'No hi ha calendaris';

  @override
  String get devEventsEmptyBody =>
      'Aquest mòbil no té cap calendari que Turnly pugui llegir.';

  @override
  String get devEventsReadFailedTitle =>
      'No s’han pogut llegir els teus calendaris';

  @override
  String get devEventsReadFailedBody =>
      'El calendari del mòbil no ha respost. Comprova’l una altra vegada.';

  @override
  String get devEventsOffTitle => 'Ara no es mostren cites';

  @override
  String get devEventsOffBody =>
      'No has triat cap calendari. Fins que en triïs un, el mes i el dia no mostren cites.';

  @override
  String get devEventsSaveFailed => 'No s’han pogut desar els canvis.';

  @override
  String get devEventsSectionTitle => 'Cites del mòbil';

  @override
  String get devEventsAllDay => 'Tot el dia';

  @override
  String devEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cites',
      one: '1 cita',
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
  String get resetTitle => 'Esborra-ho tot i comença de zero';

  @override
  String get resetListTitle => 'Què s’esborra';

  @override
  String get resetCalendars =>
      'Tots els calendaris i els seus torns, rotacions i excepcions.';

  @override
  String get resetNotes =>
      'Notes, adjunts (fotos, dibuixos i fitxers) i tasques.';

  @override
  String get resetAbsences => 'Vacances, permisos i absències.';

  @override
  String get resetSwaps => 'El llibre de canvis.';

  @override
  String get resetAlarms => 'Alarmes i avisos programats.';

  @override
  String get resetWidget => 'El contingut del widget.';

  @override
  String get resetDnd => 'Les regles i franges de No molestis.';

  @override
  String get resetCalendarEvents =>
      'Els esdeveniments que Mantenir al dia ha escrit al calendari del mòbil.';

  @override
  String get resetPreferences => 'Tots els ajustos.';

  @override
  String get resetKeepLanguage =>
      'Només conservem l’idioma de l’app. La còpia de seguretat es queda al mòbil i la podràs restaurar en el primer ús.';

  @override
  String get resetBackupPreparing => 'Desant la còpia…';

  @override
  String resetBackupSavedAt(String day, String time, String date) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today': 'Abans d’esborrar desem una còpia d’avui a les $time.',
      'yesterday': 'Abans d’esborrar desem una còpia d’ahir a les $time.',
      'other': 'Abans d’esborrar desem una còpia del $date a les $time.',
    });
    return '$_temp0';
  }

  @override
  String get resetShare => 'Desa la còpia en un altre lloc';

  @override
  String get resetDelete => 'Esborra-ho tot';

  @override
  String get resetConfirmTitle => 'Vols esborrar-ho tot?';

  @override
  String resetConfirmBody(String day, String time, String date) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today': 'No es pot desfer, però tens la còpia d’avui a les $time.',
      'yesterday': 'No es pot desfer, però tens la còpia d’ahir a les $time.',
      'other': 'No es pot desfer, però tens la còpia del $date a les $time.',
    });
    return '$_temp0';
  }

  @override
  String get resetBackupFailed =>
      'No s’ha pogut desar i comprovar la còpia de seguretat. No s’ha esborrat res. Revisa l’espai del mòbil i torna-ho a provar.';

  @override
  String get resetShareFailed =>
      'No s’ha pogut compartir la còpia. La còpia local continua desada al mòbil.';

  @override
  String get resetFailed =>
      'No s’ha pogut completar l’esborrament. La teva còpia de seguretat continua desada al mòbil. Torna-ho a provar.';

  @override
  String get resetHolidays => 'Els festius que vas afegir a mà.';

  @override
  String get resetShareLink => 'L’enllaç que vas compartir.';

  @override
  String get resetFolderBackup =>
      'La còpia diària a la teva carpeta (els arxius que ja hi ha es queden on són).';

  @override
  String get resetDeleting => 'Esborrant…';

  @override
  String get resetCleanupWarning =>
      'Algunes dades del sistema no s’han pogut netejar.';

  @override
  String get resetCalendarCleanupWarning =>
      'Alguns esdeveniments del calendari del mòbil no s’han pogut treure.';

  @override
  String get backupUiCopyPreReset => 'Abans de començar de zero';

  @override
  String get backupUiOriginPreReset =>
      'Còpia de just abans de començar de zero';

  @override
  String get overtimeSheetAdd => 'Afegeix hores extra';

  @override
  String get overtimeSheetEdit => 'Edita les hores extra';

  @override
  String get overtimeTypeLabel => 'Tipus';

  @override
  String get overtimeManageTypes => 'Gestiona els tipus';

  @override
  String get overtimeAfterShift => 'Just després del torn';

  @override
  String get overtimeNextDay => 'Acaba l’endemà';

  @override
  String get overtimeQuickLabel => 'Durada';

  @override
  String overtimeQuickHours(int hours) {
    return '+$hours h';
  }

  @override
  String get overtimeBreakLabel => 'Pausa no pagada (opcional)';

  @override
  String get overtimeBreakUnit => 'min';

  @override
  String get overtimeNoteLabel => 'Nota curta (opcional)';

  @override
  String overtimePreviewPriced(String duration, String rate, String amount) {
    return '$duration × $rate = $amount';
  }

  @override
  String overtimePreviewUnpriced(String duration) {
    return '$duration, sense preu';
  }

  @override
  String get overtimeBreakTooLong =>
      'La pausa ha de ser més curta que el bloc.';

  @override
  String overtimeDayTotal(String hours) {
    return 'Total del dia: $hours';
  }

  @override
  String overtimeDayTotalMoney(String hours, String amount) {
    return 'Total del dia: $hours · $amount';
  }

  @override
  String get overtimeBaseRateTitle => 'Preu base per hora';

  @override
  String get overtimeBaseRateHelp =>
      'El fan servir les hores extra «com el torn» els dies sense torn amb preu.';

  @override
  String get overtimeBaseRateNone => 'Sense preu base';

  @override
  String get overtimeBaseRateField => 'Preu per hora';

  @override
  String get overtimeTypesTitle => 'Tipus d’hores extra';

  @override
  String get overtimeTypesHelp =>
      'Cada bloc d’hores extra té un tipus: com es paga i si compta per al teu objectiu d’hores.';

  @override
  String overtimeTypesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tipus',
      one: '1 tipus',
    );
    return '$_temp0';
  }

  @override
  String get overtimeNewType => 'Tipus nou';

  @override
  String get overtimeEditType => 'Edita el tipus';

  @override
  String overtimeTypeMoveUp(String name) {
    return 'Puja $name';
  }

  @override
  String overtimeTypeMoveDown(String name) {
    return 'Baixa $name';
  }

  @override
  String get overtimeTypeArchive => 'Arxiva';

  @override
  String get overtimeTypeRestore => 'Recupera';

  @override
  String overtimeTypesArchived(int count) {
    return 'Arxivats ($count)';
  }

  @override
  String get overtimeTypeCounts => 'Compta per a l’objectiu';

  @override
  String get overtimeTypeNotCounts => 'No compta per a l’objectiu';

  @override
  String get overtimeRateLabel => 'Com es paga';

  @override
  String get overtimeRateShift => 'Com el torn';

  @override
  String get overtimeRateMultiplier => 'Multiplicador';

  @override
  String get overtimeRateFixed => 'Preu fix per hora';

  @override
  String get overtimeRateNone => 'Sense preu';

  @override
  String overtimeRateMultiplierSummary(String factor) {
    return 'Torn ×$factor';
  }

  @override
  String overtimeRateFixedSummary(String amount) {
    return '$amount l’hora';
  }

  @override
  String get overtimeRateShiftHelp =>
      'El preu per hora del torn del dia; sense torn amb preu, el preu base.';

  @override
  String overtimeMultiplierShortcut(String factor) {
    return '×$factor';
  }

  @override
  String get overtimeMultiplierField => 'Un altre multiplicador';

  @override
  String get overtimeFixedRateField => 'Preu per hora';

  @override
  String get overtimeCountsForGoal => 'Compta per al meu objectiu d’hores';

  @override
  String get overtimeTypeNameLabel => 'Nom';

  @override
  String get overtimeTypeColorLabel => 'Color';

  @override
  String get overtimeTypeInvalidName => 'Posa-li un nom.';

  @override
  String get overtimeTypeInvalidMultiplier =>
      'Escriu un multiplicador entre 0,01 i 100.';

  @override
  String get overtimeTypeInvalidRate => 'Escriu un preu per hora.';

  @override
  String overtimeRateOutOfRange(String max) {
    return 'Escriu un preu per hora entre 0 i $max.';
  }

  @override
  String overtimeRateAtMax(String max) {
    return 'El màxim és $max.';
  }

  @override
  String get overtimeTypeOvertime => 'Hores extra';

  @override
  String get overtimeTypeOtherWork => 'Una altra feina';

  @override
  String dayCellOvertime(String hours) {
    return '+$hours h';
  }

  @override
  String dayCellOvertimeClock(String time) {
    return '+$time';
  }

  @override
  String get overtimeOnNextDay => 'L’endemà';

  @override
  String overtimeTypeArchiveNamed(String name) {
    return 'Arxiva $name';
  }

  @override
  String get catalogPattern2x2Name => '2 i 2';

  @override
  String get catalogPattern2x2Description =>
      '2 dies de feina i 2 lliures (2x2). Tria el teu torn de feina.';

  @override
  String get catalogPattern3x1Name => '3 i 1';

  @override
  String get catalogPattern3x1Description =>
      '3 dies de feina i 1 lliure (3x1). Tria el teu torn de feina.';

  @override
  String patternStartConfirmation(String date) {
    return 'La teva rotació comença el $date i es repeteix des d’aquell dia.';
  }

  @override
  String get patternWorkShiftTitle => 'Quin torn fas els dies de feina?';

  @override
  String get summaryLongestStreak => 'Ratxa més llarga';

  @override
  String summaryStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies seguits',
      one: '1 dia seguit',
    );
    return '$_temp0';
  }

  @override
  String get summaryStreakHelp =>
      'La ratxa compta només els dies amb algun torn de treball dins del període. Els dies lliures, les absències i els dies buits la tallen, encara que tinguin hores extra.';

  @override
  String widgetOvertime(String duration) {
    return '+$duration extra';
  }

  @override
  String widgetOvertimeType(String duration, String type) {
    return '+$duration $type';
  }

  @override
  String widgetEarlyLeave(String duration) {
    return 'He sortit $duration abans';
  }

  @override
  String widgetSevenDayHours(String duration) {
    return '7 dies: $duration';
  }

  @override
  String patternCopyName(String name, int number) {
    return '$name ($number)';
  }

  @override
  String get patternCycleLimit => 'El cicle pot tenir fins a 371 dies.';

  @override
  String get patternBlocksHelp =>
      'Toca un torn per afegir un bloc; toca el bloc per canviar els dies.';

  @override
  String patternWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count setmanes',
      one: '1 setmana',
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
  String get patternOtherNumber => 'Un altre nombre';

  @override
  String get patternConsecutiveDays => 'Dies seguits';

  @override
  String get patternDayLess => 'Un dia menys';

  @override
  String get patternDayMore => 'Un dia més';

  @override
  String get patternBlockUp => 'Puja';

  @override
  String get patternBlockDown => 'Baixa';

  @override
  String get patternBlockDuplicate => 'Duplica';

  @override
  String get patternBlockSplit => 'Parteix';

  @override
  String get patternBlockSplitAfter => 'Parteix després d’aquests dies';

  @override
  String get patternBlockRemove => 'Treu';

  @override
  String get patternRepeatFrom => 'Repeteix des d’aquí…';

  @override
  String get patternRepeatHelp =>
      'Des d’aquest bloc fins a l’últim. S’afegeixen còpies com a blocs normals.';

  @override
  String patternRepeatTotal(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vegades en total',
      one: '1 vegada en total',
    );
    return '$_temp0 · $days';
  }

  @override
  String get patternRepeatConfirm => 'Repeteix';

  @override
  String get patternRepeatLess => 'Una vegada menys';

  @override
  String get patternRepeatMore => 'Una vegada més';

  @override
  String get patternAddBlock => 'Afegeix un bloc';

  @override
  String get patternChangeShift => 'Canvia el torn';

  @override
  String get patternYourCycle => 'El teu cicle';

  @override
  String patternShowWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra les $count setmanes',
      one: 'Mostra la setmana completa',
    );
    return '$_temp0';
  }

  @override
  String get patternCollapseCycle => 'Plega el cicle';

  @override
  String patternCycleDayLabel(int day, int total, String shifts) {
    return 'Dia $day de $total, $shifts';
  }

  @override
  String get patternCyclePickHelp =>
      'Tria el dia del cicle que et toca en la data d’inici.';

  @override
  String patternNumberRange(int max) {
    return 'Escriu un nombre entre 1 i $max.';
  }

  @override
  String get patternWeeksTitle => 'Setmanes per torn';

  @override
  String get patternWeeksHint =>
      'Diverses setmanes seguides de cada torn, amb caps de setmana lliures o sense.';

  @override
  String get patternWeeksOrder => 'Torns i ordre';

  @override
  String get patternWeeksOrderHelp =>
      'Toca els torns en l’ordre en què els fas. Torna a tocar per treure’n un.';

  @override
  String patternWeeksPosition(int position) {
    return 'Ordre: $position';
  }

  @override
  String get patternWeeksEach => 'Setmanes de cada torn';

  @override
  String get patternWeeksDays => 'Quins dies treballes';

  @override
  String get patternWeeksAllDays => 'Tots els dies';

  @override
  String get patternWeeksWeekdays => 'De dilluns a divendres';

  @override
  String get patternWeekLess => 'Una setmana menys';

  @override
  String get patternWeekMore => 'Una setmana més';

  @override
  String get patternAdjustByHand => 'Ajusta a mà';

  @override
  String get patternEdit => 'Edita';

  @override
  String get patternSaveAsNew => 'Desa com a patró nou';

  @override
  String patternRemoveTitle(String name) {
    return 'Vols treure «$name»?';
  }

  @override
  String get patternRemoveHint => 'Es traurà dels teus patrons desats.';

  @override
  String get patternUsedHint =>
      'Una rotació fa servir aquest patró. El pots editar com a còpia.';

  @override
  String get patternRemoveUnavailable =>
      'No s’ha tret. Pot estar en ús en un altre calendari o potser no s’ha pogut desar.';

  @override
  String get patternManualChange => 'Canvi a mà';

  @override
  String get patternRemove => 'Treu';

  @override
  String get patternCycleScrollable =>
      'La tira del cicle es desplaça horitzontalment';

  @override
  String get patternDurationShortcuts => 'Dreceres de durada';

  @override
  String backupOutsideLast(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Última còpia fora del mòbil: fa $days dies',
      one: 'Última còpia fora del mòbil: ahir',
      zero: 'Última còpia fora del mòbil: avui',
    );
    return '$_temp0';
  }

  @override
  String get backupOutsideNone =>
      'Encara no has desat cap còpia fora del mòbil';

  @override
  String get backupReminderSave => 'Desa una còpia';

  @override
  String get backupReminderNotNow => 'Ara no';

  @override
  String get backupReminderTitle => 'Recordatori de còpia';

  @override
  String get backupReminderHelp =>
      'Una targeta al calendari t’avisa quan passa aquest temps des de la teva última còpia en un fitxer o a la carpeta automàtica.';

  @override
  String get backupReminderHelpFile =>
      'Una targeta al calendari t’avisa quan passa aquest temps des de l’última vegada que vas desar un fitxer.';

  @override
  String get backupReminderSheetTitle =>
      'Avisa’m si l’última còpia fora del mòbil té més de';

  @override
  String backupReminderDays(int days) {
    return '$days dies';
  }

  @override
  String get backupReminderNever => 'Mai';
}
