// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get settings => 'Einstellungen';

  @override
  String get addClub => 'Verein hinzufügen';

  @override
  String get editClub => 'Verein bearbeiten';

  @override
  String get clubAlreadyExists => 'Dieser Verein ist bereits vorhanden.';

  @override
  String get clubAlreadyExistsUpdateCancelled =>
      'Dieser Verein ist bereits vorhanden. Update abgebrochen.';

  @override
  String get next => 'NÄCHSTE';

  @override
  String get last => 'LETZTE';

  @override
  String get viewAll_button => 'Alle anzeigen';

  @override
  String get upcoming => 'Anstehend';

  @override
  String get table => 'Tabelle';

  @override
  String resultCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ergebnisse',
      one: 'Ergebnis',
      zero: 'Keine Ergebnisse',
    );
    return '$_temp0';
  }

  @override
  String get loading => 'Lädt';

  @override
  String get matchesPlayed => 'Gespielt';

  @override
  String get rank => 'Rang';

  @override
  String get name => 'Name';

  @override
  String get points => 'Pkt';

  @override
  String get won => 'Gewonnen';

  @override
  String get versus => 'VS';

  @override
  String get nuliga_button => 'Nuliga';

  @override
  String get maps_button => 'Maps';

  @override
  String get homeGame => 'Heimspiel';

  @override
  String get homeGame_short => 'Zuhause';

  @override
  String get awayGame_short => 'Auswärts';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get matchStartsIn => 'Spiel startet in';

  @override
  String get days => 'Tage';

  @override
  String get hours => 'Std';

  @override
  String get minutes => 'Min';

  @override
  String get seconds => 'Sek';

  @override
  String set(String number) {
    return 'Satz $number';
  }

  @override
  String get leagueUrl => 'Liga URL';

  @override
  String get matchesUrl => 'Spielplan URL';

  @override
  String get team => 'Verein';

  @override
  String get teamShortName => 'Team Kürzel';

  @override
  String get review => 'Überprüfen';

  @override
  String get back_button => 'Zurück';

  @override
  String get next_button => 'Weiter';

  @override
  String get leagueOverviewUrl => 'Liga Überblick URL';

  @override
  String get invalidUrl => 'Ungültige URL';

  @override
  String get instructions => 'Anleitung';

  @override
  String get openYourAssociationWebsite => 'Öffne die Website deines Verbandes';

  @override
  String get exampleAssociationUrl =>
      'Beispiel: https://bwbv-badminton.liga.nu';

  @override
  String get navigateToYourLeague => 'Navigiere zur Liga deines Vereines';

  @override
  String get exampleLeaguePath =>
      'Beispiel: BWBV-Ligen > Landesliga \"Oberrhein\"';

  @override
  String get copyUrlAndPasteAbove => 'Kopiere die URL und füge sie oben ein';

  @override
  String get matchPlanOverallUrl => 'Spielplan (Gesamt) URL';

  @override
  String get confirmOverwrite => 'Überschreiben bestätigen';

  @override
  String get confirmOverwriteMatchPlanUrl =>
      'Möchten Sie die aktuelle Spielplan URL wirklich überschreiben?';

  @override
  String get cancel_button => 'Abbrechen';

  @override
  String get overwrite_button => 'Überschreiben';

  @override
  String get generateFromLeagueUrl_button => 'Aus Liga URL generieren';

  @override
  String get pleaseEnterLeagueUrlInStep1 =>
      'Bitte Liga URL in Schritt 1 eingeben.';

  @override
  String get noTeamFound => 'Kein Team gefunden';

  @override
  String get shortNameMaxLength => 'Kürzel darf maximal 7 Zeichen lang sein';

  @override
  String get matchResultWin => 'Sieg';

  @override
  String get matchResultLoss => 'Niederlage';

  @override
  String get matchResultDraw => 'Unentschieden';

  @override
  String get matchResultUnknown => 'Unbekannt';

  @override
  String get gameTypeMen1Singles => '1. Herreneinzel';

  @override
  String get gameTypeMen2Singles => '2. Herreneinzel';

  @override
  String get gameTypeMen3Singles => '3. Herreneinzel';

  @override
  String get gameTypeMen1Doubles => '1. Herrendoppel';

  @override
  String get gameTypeMen2Doubles => '2. Herrendoppel';

  @override
  String get gameTypeMixedDoubles => 'Gemischtes Doppel';

  @override
  String get gameTypeWomenSingles => 'Dameneinzel';

  @override
  String get gameTypeWomenDoubles => 'Damendoppel';

  @override
  String get nothingToDisplay =>
      'Nichts zum Anzeigen. Lade die Seite neu oder versuche eine andere URL.';

  @override
  String get noUpcomingMatches => 'Keine nächsten Spiele';

  @override
  String get upcomingMatchesError =>
      'Die kommenden Spiele konnten nicht geladen werden. Bitte aktualisieren.';

  @override
  String get lastMatchesError =>
      'Die letzten Spiele konnten nicht geladen werden. Bitte aktualisieren.';

  @override
  String get leagueTableError =>
      'Die Tabelle konnte nicht geladen werden. Bitte aktualisieren.';

  @override
  String get matchResultError =>
      'Das Spielergebnis konnte nicht geladen werden.';

  @override
  String get locationError => 'Der Spielort konnte nicht geladen werden.';

  @override
  String get matchdayError => 'Die Spieltage konnten nicht geladen werden.';

  @override
  String get settingsValidationError =>
      'Die URL konnte nicht überprüft werden.';

  @override
  String get settingsTeamsError => 'Die Teams konnten nicht geladen werden.';

  @override
  String get matchupsUrlGenerationError =>
      'Die Spielplan-URL konnte nicht erstellt werden.';

  @override
  String get followedClubs => 'Vereine';

  @override
  String get language => 'Sprache';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get matchday => 'Spieltag';

  @override
  String get home => 'Überblick';

  @override
  String get matches => 'Spiele';
}
