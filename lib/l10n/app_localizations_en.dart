// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Soniox tester';

  @override
  String get changeKey => 'Change soniox key';

  @override
  String get close => 'Close';

  @override
  String get settings => 'Settings';

  @override
  String get maxInterval => 'Maximum interval';

  @override
  String get device => 'Device';

  @override
  String get transcription => 'Transcription';

  @override
  String get websocketEvents => 'WebSocket events';

  @override
  String get language => 'Language';

  @override
  String get strictLanguage => 'Strict language';

  @override
  String get identification => 'Identification';

  @override
  String get diarization => 'Diarization';

  @override
  String get endpointDetection => 'Endpoint detection';

  @override
  String get key => 'Api Key';
}
