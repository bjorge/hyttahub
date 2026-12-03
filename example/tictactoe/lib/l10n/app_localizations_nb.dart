// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get app_unexpectedError =>
      'Uventet feil, sjekk internett, gå tilbake og prøv igjen';

  @override
  String get app_appTitle => 'Hytta Hub Skjemaeksempel';

  @override
  String get app_nightMode => 'Nattmodus';

  @override
  String get app_themeSettingsAlwaysOff => 'Alltid av';

  @override
  String get app_themeSettingsAlwaysOn => 'Alltid på';

  @override
  String get app_themeSettingsAutomatic => 'Automatisk';

  @override
  String app_versionInfo(String appVersion, int appBuildNumber) {
    return 'Versjon $appVersion-$appBuildNumber';
  }

  @override
  String get app_selectLanguage => 'Velg språk';

  @override
  String get app_english => 'Engelsk';

  @override
  String get app_italian => 'Italiensk';

  @override
  String get app_spanish => 'Spansk';

  @override
  String get app_norwegian => 'Norsk';

  @override
  String get app_dutch => 'Nederlandsk';

  @override
  String get app_enterButton => 'Enter';

  @override
  String get app_serviceLoginButton => 'Tjenestepålogging';

  @override
  String get app_permissionDenied =>
      'Du har ikke tillatelse til å utføre denne handlingen.';

  @override
  String get app_appEventsOption => 'App-hendelser';

  @override
  String app_eventMove(int player, int x, int y) {
    return 'Spiller $player flyttet til ($x, $y)';
  }

  @override
  String app_eventStartGame(String vsBot) {
    return 'Spill startet (mot Bot: $vsBot)';
  }

  @override
  String get app_eventPlayAgain => 'Spill igjen';

  @override
  String get app_draw => 'Uavgjort!';

  @override
  String app_playerWins(String name) {
    return '$name vinner!';
  }

  @override
  String get app_startMultiplayerGame => 'Start flerspillerspill';

  @override
  String get app_startBotGame => 'Start botspill';

  @override
  String app_playerYou(String name) {
    return '$name (Deg)';
  }

  @override
  String get app_botName => 'Bot';

  @override
  String app_unknownPlayer(int id) {
    return 'Ukjent ($id)';
  }

  @override
  String app_submissionErrorSnack(String errorCode) {
    return 'Innsendingsfeil: $errorCode';
  }

  @override
  String get app_appSpecificEvent => 'App-spesifikk hendelse';

  @override
  String get app_appEventsTitle => 'App-hendelser';

  @override
  String get app_appStateTitle => 'App-tilstand';

  @override
  String get app_platformLabel => 'Plattform';

  @override
  String app_playerWinsOnTime(String name) {
    return '$name vinner på tid!';
  }

  @override
  String app_eventClaimTimeoutWin(int seconds) {
    return 'Krevde seier på tid etter ${seconds}s';
  }

  @override
  String get app_fastTurnTimerOption => 'Rask turtidtaker (feilsøking)';
}
