// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get title => 'Testador de transcrição';

  @override
  String get changeKey => 'Mudar chave do soniox';

  @override
  String get close => 'Fechar';

  @override
  String get settings => 'Configurações';

  @override
  String get maxInterval => 'Intervalo máximo';

  @override
  String get device => 'Dispositivo';

  @override
  String get transcription => 'Transcrição';

  @override
  String get websocketEvents => 'Eventos do WebSocket';

  @override
  String get language => 'Língua';

  @override
  String get strictLanguage => 'Língua estrita';

  @override
  String get identification => 'Identificação';

  @override
  String get diarization => 'Diarização';

  @override
  String get endpointDetection => 'Detecção de fim de fala';

  @override
  String get key => 'Chave de api';
}
