// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'RedTeam32';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get scanDevices => 'Buscar dispositivos';

  @override
  String get scanningDevices => 'Buscando…';

  @override
  String get devicesTitleScanning => 'Buscando dispositivos';

  @override
  String get devicesSubtitleScanning => 'Verificando as portas USB agora.';

  @override
  String get devicesTitleEmpty => 'Nenhum dispositivo encontrado';

  @override
  String get devicesSubtitleEmpty =>
      'Conecte o ESP32 por um cabo OTG e busque de novo.';

  @override
  String get devicesTitleReady => 'Pronto para conectar';

  @override
  String get devicesSubtitleReady =>
      'Toque em um dispositivo para abrir o console.';

  @override
  String get devicesTitleConnecting => 'Conectando';

  @override
  String get devicesSubtitleConnecting => 'Abrindo a porta serial…';

  @override
  String get devicesTitleConnectFailed => 'Falha na conexão';

  @override
  String get devicesSubtitleConnectFailed =>
      'Não foi possível abrir a porta serial. Tente de novo.';

  @override
  String get devicesTitleScanFailed => 'Falha na busca';

  @override
  String get devicesSubtitleScanFailed =>
      'Algo deu errado ao listar os dispositivos.';

  @override
  String get unknownDevice => 'Dispositivo sem nome';

  @override
  String get unknownManufacturer => 'Fabricante desconhecido';

  @override
  String get connected => 'Conectado';

  @override
  String get disconnected => 'Desconectado';

  @override
  String get assistant => 'Assistente';

  @override
  String get typeCommand => 'Digite um comando';

  @override
  String get send => 'Enviar';

  @override
  String get consoleEmptyHint =>
      'Os comandos que você envia e a resposta do dispositivo aparecem aqui.';

  @override
  String get backToDevices => 'Voltar aos dispositivos';

  @override
  String get assistantTitle => 'Assistente';

  @override
  String get close => 'Fechar';

  @override
  String get modeExplain => 'Explicar';

  @override
  String get modeBrief => 'Resposta curta';

  @override
  String get modeCommandOnly => 'Só comando';

  @override
  String get assistantEmpty =>
      'Pergunte sobre o Marauder. As últimas linhas do console vão junto com a pergunta para o Gemini.';

  @override
  String get assistantThinking => 'Pensando…';

  @override
  String get useCommand => 'Usar comando';

  @override
  String get cancel => 'Cancelar';

  @override
  String get reportTitle => 'Denunciar resposta';

  @override
  String get reportHelper =>
      'A resposta e o motivo escolhido são enviados ao desenvolvedor.';

  @override
  String get reportReasonOffensive => 'Ofensiva ou de ódio';

  @override
  String get reportReasonDangerous => 'Prejudicial ou ilegal';

  @override
  String get reportReasonIncorrect => 'Errada ou enganosa';

  @override
  String get reportReasonOther => 'Outro motivo';

  @override
  String get reportSubmit => 'Enviar denúncia';

  @override
  String get reportSent => 'Resposta denunciada.';

  @override
  String get assistantFieldHint => 'Faça uma pergunta';

  @override
  String get assistantNeedsApiKey =>
      'Para usar o assistente, adicione sua chave da API do Gemini.';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get apiKeyLabel => 'Chave da API do Gemini';

  @override
  String get apiKeyHelper =>
      'Necessária só para o assistente. Fica salva neste aparelho.';

  @override
  String get apiKeyHint => 'Cole sua chave aqui';

  @override
  String get save => 'Salvar chave';

  @override
  String get remove => 'Remover';

  @override
  String get showApiKey => 'Mostrar chave da API';

  @override
  String get hideApiKey => 'Ocultar chave da API';

  @override
  String get apiKeySaved => 'Chave da API salva.';

  @override
  String get apiKeyRemoved => 'Chave da API removida.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystem => 'Usar o do aparelho';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get languageEnglish => 'English';

  @override
  String get aboutLabel => 'Sobre';

  @override
  String get aboutText =>
      'Ferramenta de código aberto para pentest móvel com ESP32 e firmwares como o Marauder, criada por pesquisadores do CERISE-UFG.';

  @override
  String get responsibleUseLabel => 'Uso responsável';

  @override
  String get responsibleUseText =>
      'Use esta ferramenta apenas em redes e dispositivos seus ou com permissão explícita para teste.';

  @override
  String get failureSerialOpen => 'Não foi possível abrir a porta serial.';

  @override
  String get failureSerialWrite => 'Não foi possível enviar o comando.';

  @override
  String get failureConnectionLost =>
      'A conexão com o dispositivo foi perdida.';

  @override
  String get failureMissingApiKey =>
      'A chave da API do Gemini ainda não foi configurada.';

  @override
  String get failureInvalidApiKey =>
      'A chave da API do Gemini é inválida ou expirou.';

  @override
  String get failureNetwork =>
      'Sem conexão com a internet. Verifique a rede e tente de novo.';

  @override
  String failureAssistantApi(String message) {
    return 'Erro da API do Gemini: $message';
  }

  @override
  String get failureReport =>
      'Não foi possível enviar a denúncia. Tente de novo mais tarde.';

  @override
  String failureUnexpected(String message) {
    return 'Erro inesperado: $message';
  }
}
