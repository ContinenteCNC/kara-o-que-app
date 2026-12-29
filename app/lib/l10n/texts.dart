import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'texts_de.dart';
import 'texts_en.dart';
import 'texts_es.dart';
import 'texts_fr.dart';
import 'texts_it.dart';
import 'texts_nl.dart';
import 'texts_pl.dart';
import 'texts_pt.dart';
import 'texts_ru.dart';
import 'texts_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Texts
/// returned by `Texts.of(context)`.
///
/// Applications need to include `Texts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Texts.localizationsDelegates,
///   supportedLocales: Texts.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Texts.supportedLocales
/// property.
abstract class Texts {
  Texts(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Texts of(BuildContext context) {
    return Localizations.of<Texts>(context, Texts)!;
  }

  static const LocalizationsDelegate<Texts> delegate = _TextsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('uk'),
  ];

  /// No description provided for @sectionLibrary.
  ///
  /// In pt, this message translates to:
  /// **'Músicas'**
  String get sectionLibrary;

  /// No description provided for @sectionRecordings.
  ///
  /// In pt, this message translates to:
  /// **'Gravações'**
  String get sectionRecordings;

  /// No description provided for @sectionScores.
  ///
  /// In pt, this message translates to:
  /// **'Placar'**
  String get sectionScores;

  /// No description provided for @sectionSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get sectionSettings;

  /// No description provided for @currentSinger.
  ///
  /// In pt, this message translates to:
  /// **'Usuário da vez'**
  String get currentSinger;

  /// No description provided for @removedOld.
  ///
  /// In pt, this message translates to:
  /// **'Para caber no limite, apaguei as gravações mais antigas: {count}.'**
  String removedOld(String count);

  /// No description provided for @sessionSaved.
  ///
  /// In pt, this message translates to:
  /// **'Sessão salva.'**
  String get sessionSaved;

  /// No description provided for @space.
  ///
  /// In pt, this message translates to:
  /// **'Espaço'**
  String get space;

  /// No description provided for @keyChoose.
  ///
  /// In pt, this message translates to:
  /// **'escolher'**
  String get keyChoose;

  /// No description provided for @keySinger.
  ///
  /// In pt, this message translates to:
  /// **'usuário'**
  String get keySinger;

  /// No description provided for @keyListen.
  ///
  /// In pt, this message translates to:
  /// **'ouvir'**
  String get keyListen;

  /// No description provided for @keyListenRecording.
  ///
  /// In pt, this message translates to:
  /// **'ouvir a gravação'**
  String get keyListenRecording;

  /// No description provided for @keyDelete.
  ///
  /// In pt, this message translates to:
  /// **'apagar'**
  String get keyDelete;

  /// No description provided for @keyRemove.
  ///
  /// In pt, this message translates to:
  /// **'tirar'**
  String get keyRemove;

  /// No description provided for @keyBack.
  ///
  /// In pt, this message translates to:
  /// **'voltar'**
  String get keyBack;

  /// No description provided for @keyRecords.
  ///
  /// In pt, this message translates to:
  /// **'recordes'**
  String get keyRecords;

  /// No description provided for @keyHistory.
  ///
  /// In pt, this message translates to:
  /// **'histórico'**
  String get keyHistory;

  /// No description provided for @keyPause.
  ///
  /// In pt, this message translates to:
  /// **'pausar'**
  String get keyPause;

  /// No description provided for @keyLine.
  ///
  /// In pt, this message translates to:
  /// **'frase'**
  String get keyLine;

  /// No description provided for @keyYourVoice.
  ///
  /// In pt, this message translates to:
  /// **'sua voz'**
  String get keyYourVoice;

  /// No description provided for @keyMusic.
  ///
  /// In pt, this message translates to:
  /// **'música'**
  String get keyMusic;

  /// No description provided for @keyOriginal.
  ///
  /// In pt, this message translates to:
  /// **'voz original'**
  String get keyOriginal;

  /// No description provided for @keyEffects.
  ///
  /// In pt, this message translates to:
  /// **'efeitos'**
  String get keyEffects;

  /// No description provided for @keyAdjust.
  ///
  /// In pt, this message translates to:
  /// **'ajustar'**
  String get keyAdjust;

  /// No description provided for @keyExport.
  ///
  /// In pt, this message translates to:
  /// **'exportar'**
  String get keyExport;

  /// No description provided for @keyCategory.
  ///
  /// In pt, this message translates to:
  /// **'categoria'**
  String get keyCategory;

  /// No description provided for @keyCategories.
  ///
  /// In pt, this message translates to:
  /// **'categorias'**
  String get keyCategories;

  /// No description provided for @keySetting.
  ///
  /// In pt, this message translates to:
  /// **'ajuste'**
  String get keySetting;

  /// No description provided for @keySettings.
  ///
  /// In pt, this message translates to:
  /// **'ajustes'**
  String get keySettings;

  /// No description provided for @keyCalibrate.
  ///
  /// In pt, this message translates to:
  /// **'calibrar'**
  String get keyCalibrate;

  /// No description provided for @keyNextField.
  ///
  /// In pt, this message translates to:
  /// **'próximo campo'**
  String get keyNextField;

  /// No description provided for @keyRecord.
  ///
  /// In pt, this message translates to:
  /// **'gravar'**
  String get keyRecord;

  /// No description provided for @keyContinue.
  ///
  /// In pt, this message translates to:
  /// **'continuar'**
  String get keyContinue;

  /// No description provided for @keySing.
  ///
  /// In pt, this message translates to:
  /// **'cantar'**
  String get keySing;

  /// No description provided for @keyTone.
  ///
  /// In pt, this message translates to:
  /// **'tom'**
  String get keyTone;

  /// No description provided for @keySpeed.
  ///
  /// In pt, this message translates to:
  /// **'andamento'**
  String get keySpeed;

  /// No description provided for @keyChangeSong.
  ///
  /// In pt, this message translates to:
  /// **'trocar música'**
  String get keyChangeSong;

  /// No description provided for @keyOpen.
  ///
  /// In pt, this message translates to:
  /// **'abrir'**
  String get keyOpen;

  /// No description provided for @keySearch.
  ///
  /// In pt, this message translates to:
  /// **'buscar'**
  String get keySearch;

  /// No description provided for @keySave.
  ///
  /// In pt, this message translates to:
  /// **'salvar'**
  String get keySave;

  /// No description provided for @keySaveOff.
  ///
  /// In pt, this message translates to:
  /// **'salvar fora do placar'**
  String get keySaveOff;

  /// No description provided for @keyDiscard.
  ///
  /// In pt, this message translates to:
  /// **'descartar'**
  String get keyDiscard;

  /// No description provided for @keySingAgain.
  ///
  /// In pt, this message translates to:
  /// **'cantar de novo'**
  String get keySingAgain;

  /// No description provided for @keyToLibrary.
  ///
  /// In pt, this message translates to:
  /// **'voltar às músicas'**
  String get keyToLibrary;

  /// No description provided for @keySaveAndBack.
  ///
  /// In pt, this message translates to:
  /// **'salvar e voltar'**
  String get keySaveAndBack;

  /// No description provided for @keyLouder.
  ///
  /// In pt, this message translates to:
  /// **'aumenta o volume'**
  String get keyLouder;

  /// No description provided for @keyStop.
  ///
  /// In pt, this message translates to:
  /// **'parar'**
  String get keyStop;

  /// No description provided for @keyChooseSinger.
  ///
  /// In pt, this message translates to:
  /// **'escolher usuário'**
  String get keyChooseSinger;

  /// No description provided for @keyNewSinger.
  ///
  /// In pt, this message translates to:
  /// **'novo usuário'**
  String get keyNewSinger;

  /// No description provided for @music.
  ///
  /// In pt, this message translates to:
  /// **'Música'**
  String get music;

  /// No description provided for @originalVoice.
  ///
  /// In pt, this message translates to:
  /// **'Voz original'**
  String get originalVoice;

  /// No description provided for @yourVoice.
  ///
  /// In pt, this message translates to:
  /// **'Sua voz'**
  String get yourVoice;

  /// No description provided for @muted.
  ///
  /// In pt, this message translates to:
  /// **'mudo'**
  String get muted;

  /// No description provided for @pause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get pause;

  /// No description provided for @goOn.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get goOn;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @tryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tryAgain;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar'**
  String get remove;

  /// No description provided for @change.
  ///
  /// In pt, this message translates to:
  /// **'Mudar'**
  String get change;

  /// No description provided for @choose.
  ///
  /// In pt, this message translates to:
  /// **'Escolher'**
  String get choose;

  /// No description provided for @start.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get start;

  /// No description provided for @repeat.
  ///
  /// In pt, this message translates to:
  /// **'Repetir'**
  String get repeat;

  /// No description provided for @everyone.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get everyone;

  /// No description provided for @singerPicked.
  ///
  /// In pt, this message translates to:
  /// **'Usuário: {name} ({count})'**
  String singerPicked(String name, String count);

  /// No description provided for @singerSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar usuário'**
  String get singerSearch;

  /// No description provided for @singerNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum usuário com esse nome'**
  String get singerNotFound;

  /// No description provided for @singersAway.
  ///
  /// In pt, this message translates to:
  /// **'Não estão mais em Usuários'**
  String get singersAway;

  /// No description provided for @keySingerList.
  ///
  /// In pt, this message translates to:
  /// **'lista de usuários'**
  String get keySingerList;

  /// No description provided for @noSinger.
  ///
  /// In pt, this message translates to:
  /// **'Sem usuário'**
  String get noSinger;

  /// No description provided for @toneShort.
  ///
  /// In pt, this message translates to:
  /// **'tom {tone}'**
  String toneShort(String tone);

  /// No description provided for @audioIsBack.
  ///
  /// In pt, this message translates to:
  /// **'O áudio voltou. Espaço continua.'**
  String get audioIsBack;

  /// No description provided for @micLevel.
  ///
  /// In pt, this message translates to:
  /// **'Nível do microfone'**
  String get micLevel;

  /// No description provided for @step1.
  ///
  /// In pt, this message translates to:
  /// **'Quem vai cantar'**
  String get step1;

  /// No description provided for @step2.
  ///
  /// In pt, this message translates to:
  /// **'Música'**
  String get step2;

  /// No description provided for @step3.
  ///
  /// In pt, this message translates to:
  /// **'Antes de cantar'**
  String get step3;

  /// No description provided for @errUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado'**
  String get errUnknown;

  /// No description provided for @errNoMic.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum microfone encontrado'**
  String get errNoMic;

  /// No description provided for @errNoMicDo.
  ///
  /// In pt, this message translates to:
  /// **'Ligue o microfone e tente de novo.'**
  String get errNoMicDo;

  /// No description provided for @errNoOutput.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma saída de som encontrada'**
  String get errNoOutput;

  /// No description provided for @errNoOutputDo.
  ///
  /// In pt, this message translates to:
  /// **'Ligue o fone ou a caixa de som e tente de novo.'**
  String get errNoOutputDo;

  /// No description provided for @errAudio.
  ///
  /// In pt, this message translates to:
  /// **'O microfone ou a saída de som não abriu'**
  String get errAudio;

  /// No description provided for @errAudioDo.
  ///
  /// In pt, this message translates to:
  /// **'Feche outros programas que possam estar usando o áudio e tente de novo. ({detail})'**
  String errAudioDo(String detail);

  /// No description provided for @errSong.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui ler o arquivo desta música'**
  String get errSong;

  /// No description provided for @errSongDo.
  ///
  /// In pt, this message translates to:
  /// **'O .txt dela não abriu ou não está no formato do UltraStar.'**
  String get errSongDo;

  /// No description provided for @errSongLine.
  ///
  /// In pt, this message translates to:
  /// **'Há um erro na linha {line} do .txt dela.'**
  String errSongLine(String line);

  /// No description provided for @errMusicMissing.
  ///
  /// In pt, this message translates to:
  /// **'O áudio desta música não está na pasta'**
  String get errMusicMissing;

  /// No description provided for @errMusicMissingDo.
  ///
  /// In pt, this message translates to:
  /// **'O .txt indica um arquivo que não existe ao lado dele.'**
  String get errMusicMissingDo;

  /// No description provided for @errMusic.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui abrir o áudio desta música'**
  String get errMusic;

  /// No description provided for @errMusicDo.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo pode estar corrompido ou num formato que não conheço. ({detail})'**
  String errMusicDo(String detail);

  /// No description provided for @errName.
  ///
  /// In pt, this message translates to:
  /// **'Falta o nome'**
  String get errName;

  /// No description provided for @errNameDo.
  ///
  /// In pt, this message translates to:
  /// **'Digite um nome para o usuário.'**
  String get errNameDo;

  /// No description provided for @errNewer.
  ///
  /// In pt, this message translates to:
  /// **'Seus dados são de uma versão mais nova'**
  String get errNewer;

  /// No description provided for @errNewerDo.
  ///
  /// In pt, this message translates to:
  /// **'Atualize o Kara-o-que? para abrir.'**
  String get errNewerDo;

  /// No description provided for @errStorage.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui guardar ou ler os dados'**
  String get errStorage;

  /// No description provided for @errStorageDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira o espaço livre no disco. ({detail})'**
  String errStorageDo(String detail);

  /// No description provided for @errTool.
  ///
  /// In pt, this message translates to:
  /// **'Para mudar o tom é preciso o UVR'**
  String get errTool;

  /// No description provided for @errToolDo.
  ///
  /// In pt, this message translates to:
  /// **'Instale o Ultimate Vocal Remover neste computador, ou cante no tom original.'**
  String get errToolDo;

  /// No description provided for @errTone.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui mudar o tom'**
  String get errTone;

  /// No description provided for @errToneDo.
  ///
  /// In pt, this message translates to:
  /// **'Cante no tom original ou tente de novo. ({detail})'**
  String errToneDo(String detail);

  /// No description provided for @errCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Cancelado'**
  String get errCancelled;

  /// No description provided for @errCancelledDo.
  ///
  /// In pt, this message translates to:
  /// **'Nada foi mudado.'**
  String get errCancelledDo;

  /// No description provided for @errVoice.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo da gravação sumiu'**
  String get errVoice;

  /// No description provided for @errVoiceDo.
  ///
  /// In pt, this message translates to:
  /// **'A voz gravada não está mais na pasta. A nota continua no histórico.'**
  String get errVoiceDo;

  /// No description provided for @errExport.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui exportar'**
  String get errExport;

  /// No description provided for @errExportDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira o espaço livre e a pasta de exportação. ({detail})'**
  String errExportDo(String detail);

  /// No description provided for @errNotHeard.
  ///
  /// In pt, this message translates to:
  /// **'O microfone não ouviu os sons'**
  String get errNotHeard;

  /// No description provided for @errNotHeardDo.
  ///
  /// In pt, this message translates to:
  /// **'Encoste o fone no microfone, aumente o volume e tente de novo.'**
  String get errNotHeardDo;

  /// No description provided for @songRecord.
  ///
  /// In pt, this message translates to:
  /// **'Recorde da música'**
  String get songRecord;

  /// No description provided for @goldenNotes.
  ///
  /// In pt, this message translates to:
  /// **'Notas douradas'**
  String get goldenNotes;

  /// No description provided for @openingSong.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo a música…'**
  String get openingSong;

  /// No description provided for @recordMyVoice.
  ///
  /// In pt, this message translates to:
  /// **'Gravar minha voz'**
  String get recordMyVoice;

  /// No description provided for @recordLimit.
  ///
  /// In pt, this message translates to:
  /// **'O limite é de {mb} MB: ao salvar, apago as gravações mais antigas ({count}).'**
  String recordLimit(String mb, String count);

  /// No description provided for @recordHint.
  ///
  /// In pt, this message translates to:
  /// **'Guarda a sua voz, sem a música, para ouvir depois.'**
  String get recordHint;

  /// No description provided for @volumes.
  ///
  /// In pt, this message translates to:
  /// **'VOLUMES'**
  String get volumes;

  /// No description provided for @guideHint.
  ///
  /// In pt, this message translates to:
  /// **'Guia baixinho por trás'**
  String get guideHint;

  /// No description provided for @noVocal.
  ///
  /// In pt, this message translates to:
  /// **'Esta música não tem a voz separada'**
  String get noVocal;

  /// No description provided for @deviceFallback.
  ///
  /// In pt, this message translates to:
  /// **'O dispositivo escolhido nas configurações não está ligado; usei o padrão do Windows.'**
  String get deviceFallback;

  /// No description provided for @changeSong.
  ///
  /// In pt, this message translates to:
  /// **'Trocar música'**
  String get changeSong;

  /// No description provided for @sing.
  ///
  /// In pt, this message translates to:
  /// **'Cantar'**
  String get sing;

  /// No description provided for @tone.
  ///
  /// In pt, this message translates to:
  /// **'Tom'**
  String get tone;

  /// No description provided for @toneOriginal.
  ///
  /// In pt, this message translates to:
  /// **'Original'**
  String get toneOriginal;

  /// No description provided for @toneValue.
  ///
  /// In pt, this message translates to:
  /// **'{tone} semitons'**
  String toneValue(String tone);

  /// No description provided for @toneValueOne.
  ///
  /// In pt, this message translates to:
  /// **'{tone} semitom'**
  String toneValueOne(String tone);

  /// No description provided for @toneHint.
  ///
  /// In pt, this message translates to:
  /// **'Mais grave ou mais agudo; fora do original a nota fica só no histórico'**
  String get toneHint;

  /// No description provided for @toneSlow.
  ///
  /// In pt, this message translates to:
  /// **'Na primeira vez neste tom, leva cerca de um minuto para preparar'**
  String get toneSlow;

  /// No description provided for @toneNoTool.
  ///
  /// In pt, this message translates to:
  /// **'Precisa do Ultimate Vocal Remover instalado'**
  String get toneNoTool;

  /// No description provided for @preparingTone.
  ///
  /// In pt, this message translates to:
  /// **'Preparando a música no tom {tone}…'**
  String preparingTone(String tone);

  /// No description provided for @speed.
  ///
  /// In pt, this message translates to:
  /// **'Andamento'**
  String get speed;

  /// No description provided for @speedOriginal.
  ///
  /// In pt, this message translates to:
  /// **'Original'**
  String get speedOriginal;

  /// No description provided for @speedValue.
  ///
  /// In pt, this message translates to:
  /// **'{percent}%'**
  String speedValue(String percent);

  /// No description provided for @speedHint.
  ///
  /// In pt, this message translates to:
  /// **'Mais lento ou mais rápido; fora do original a nota fica só no histórico'**
  String get speedHint;

  /// No description provided for @speedSlow.
  ///
  /// In pt, this message translates to:
  /// **'Na primeira vez neste andamento, leva cerca de um minuto para preparar'**
  String get speedSlow;

  /// No description provided for @speedShort.
  ///
  /// In pt, this message translates to:
  /// **'andamento {percent}%'**
  String speedShort(String percent);

  /// No description provided for @preparingSpeed.
  ///
  /// In pt, this message translates to:
  /// **'Preparando a música no andamento {percent}%…'**
  String preparingSpeed(String percent);

  /// No description provided for @preparingBoth.
  ///
  /// In pt, this message translates to:
  /// **'Preparando a música no tom {tone} e andamento {percent}%…'**
  String preparingBoth(String tone, String percent);

  /// No description provided for @changedOffBoard.
  ///
  /// In pt, this message translates to:
  /// **'Tom ou andamento mudado: fica só no histórico, fora do placar'**
  String get changedOffBoard;

  /// No description provided for @filterAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get filterAll;

  /// No description provided for @filterReady.
  ///
  /// In pt, this message translates to:
  /// **'Prontas'**
  String get filterReady;

  /// No description provided for @filterDuets.
  ///
  /// In pt, this message translates to:
  /// **'Duetos'**
  String get filterDuets;

  /// No description provided for @filterNever.
  ///
  /// In pt, this message translates to:
  /// **'Nunca cantadas'**
  String get filterNever;

  /// No description provided for @filterRecord.
  ///
  /// In pt, this message translates to:
  /// **'Com recorde'**
  String get filterRecord;

  /// No description provided for @songBroken.
  ///
  /// In pt, this message translates to:
  /// **'O .txt desta música tem um erro e não abre.'**
  String get songBroken;

  /// No description provided for @songNoAudio.
  ///
  /// In pt, this message translates to:
  /// **'O áudio desta música não está na pasta dela.'**
  String get songNoAudio;

  /// No description provided for @searchingSongs.
  ///
  /// In pt, this message translates to:
  /// **'Procurando as músicas…'**
  String get searchingSongs;

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por título, artista ou trecho da letra (Ctrl+F)'**
  String get searchHint;

  /// No description provided for @noSongs.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma música ainda'**
  String get noSongs;

  /// No description provided for @noSongsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Ponha músicas do UltraStar (.txt e áudio) em:\n{folders}'**
  String noSongsDetail(String folders);

  /// No description provided for @searchAgain.
  ///
  /// In pt, this message translates to:
  /// **'Procurar de novo'**
  String get searchAgain;

  /// No description provided for @nothingFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma música encontrada'**
  String get nothingFound;

  /// No description provided for @colSong.
  ///
  /// In pt, this message translates to:
  /// **'MÚSICA'**
  String get colSong;

  /// No description provided for @colLength.
  ///
  /// In pt, this message translates to:
  /// **'DURAÇÃO'**
  String get colLength;

  /// No description provided for @colRecord.
  ///
  /// In pt, this message translates to:
  /// **'RECORDE'**
  String get colRecord;

  /// No description provided for @colState.
  ///
  /// In pt, this message translates to:
  /// **'SITUAÇÃO'**
  String get colState;

  /// No description provided for @stateReady.
  ///
  /// In pt, this message translates to:
  /// **'Pronta'**
  String get stateReady;

  /// No description provided for @stateNoSplit.
  ///
  /// In pt, this message translates to:
  /// **'Sem voz separada'**
  String get stateNoSplit;

  /// No description provided for @stateNoAudio.
  ///
  /// In pt, this message translates to:
  /// **'Sem áudio'**
  String get stateNoAudio;

  /// No description provided for @stateBroken.
  ///
  /// In pt, this message translates to:
  /// **'Erro no .txt'**
  String get stateBroken;

  /// No description provided for @duetBy.
  ///
  /// In pt, this message translates to:
  /// **'{artist} · dueto'**
  String duetBy(String artist);

  /// No description provided for @incompleteSong.
  ///
  /// In pt, this message translates to:
  /// **'Música incompleta'**
  String get incompleteSong;

  /// No description provided for @jumped.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{Você pulou um trecho} other{Você pulou {n} vezes}}'**
  String jumped(int n);

  /// No description provided for @practice.
  ///
  /// In pt, this message translates to:
  /// **'Treino'**
  String get practice;

  /// No description provided for @newRecord.
  ///
  /// In pt, this message translates to:
  /// **'Novo recorde: {name}'**
  String newRecord(String name);

  /// No description provided for @completeSong.
  ///
  /// In pt, this message translates to:
  /// **'Música completa'**
  String get completeSong;

  /// No description provided for @aboveRecord.
  ///
  /// In pt, this message translates to:
  /// **'+{difference} sobre o recorde anterior ({best})'**
  String aboveRecord(String difference, String best);

  /// No description provided for @belowRecord.
  ///
  /// In pt, this message translates to:
  /// **'Faltaram {difference} para o seu recorde ({best})'**
  String belowRecord(String difference, String best);

  /// No description provided for @notesInTune.
  ///
  /// In pt, this message translates to:
  /// **'Notas no tom'**
  String get notesInTune;

  /// No description provided for @golden.
  ///
  /// In pt, this message translates to:
  /// **'Douradas'**
  String get golden;

  /// No description provided for @partSung.
  ///
  /// In pt, this message translates to:
  /// **'Parte cantada'**
  String get partSung;

  /// No description provided for @toLibrary.
  ///
  /// In pt, this message translates to:
  /// **'Voltar às músicas'**
  String get toLibrary;

  /// No description provided for @saveOn.
  ///
  /// In pt, this message translates to:
  /// **'Salvar no placar'**
  String get saveOn;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @saveOff.
  ///
  /// In pt, this message translates to:
  /// **'Salvar fora do placar'**
  String get saveOff;

  /// No description provided for @discard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @singAgain.
  ///
  /// In pt, this message translates to:
  /// **'Cantar de novo'**
  String get singAgain;

  /// No description provided for @saving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando…'**
  String get saving;

  /// No description provided for @savedBoth.
  ///
  /// In pt, this message translates to:
  /// **'Nota e gravação salvas.'**
  String get savedBoth;

  /// No description provided for @savedScore.
  ///
  /// In pt, this message translates to:
  /// **'Nota salva.'**
  String get savedScore;

  /// No description provided for @saveBothHint.
  ///
  /// In pt, this message translates to:
  /// **'Salvar guarda a nota e a gravação da sua voz.'**
  String get saveBothHint;

  /// No description provided for @saveScoreHint.
  ///
  /// In pt, this message translates to:
  /// **'Esta vez não foi gravada; salvar guarda a nota.'**
  String get saveScoreHint;

  /// No description provided for @none.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma'**
  String get none;

  /// No description provided for @ofTotal.
  ///
  /// In pt, this message translates to:
  /// **'{part} de {total}'**
  String ofTotal(String part, String total);

  /// No description provided for @noGolden.
  ///
  /// In pt, this message translates to:
  /// **'Esta música não tem'**
  String get noGolden;

  /// No description provided for @ofYourPoints.
  ///
  /// In pt, this message translates to:
  /// **'{points} dos seus pontos'**
  String ofYourPoints(String points);

  /// No description provided for @averageTuning.
  ///
  /// In pt, this message translates to:
  /// **'Afinação média'**
  String get averageTuning;

  /// No description provided for @noNoteInTune.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma nota no tom'**
  String get noNoteInTune;

  /// No description provided for @wellCentered.
  ///
  /// In pt, this message translates to:
  /// **'Bem centrada'**
  String get wellCentered;

  /// No description provided for @nearCenter.
  ///
  /// In pt, this message translates to:
  /// **'Perto do centro'**
  String get nearCenter;

  /// No description provided for @onTheEdge.
  ///
  /// In pt, this message translates to:
  /// **'Na beirada das notas'**
  String get onTheEdge;

  /// No description provided for @bestLine.
  ///
  /// In pt, this message translates to:
  /// **'Melhor frase'**
  String get bestLine;

  /// No description provided for @noneYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma ainda'**
  String get noneYet;

  /// No description provided for @length.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get length;

  /// No description provided for @wholeSong.
  ///
  /// In pt, this message translates to:
  /// **'Música inteira'**
  String get wholeSong;

  /// No description provided for @stoppedEarly.
  ///
  /// In pt, this message translates to:
  /// **'Parou antes do fim'**
  String get stoppedEarly;

  /// No description provided for @songScores.
  ///
  /// In pt, this message translates to:
  /// **'PLACAR DESTA MÚSICA'**
  String get songScores;

  /// No description provided for @nobodyYet.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém cantou esta música inteira ainda.'**
  String get nobodyYet;

  /// No description provided for @pointsCaps.
  ///
  /// In pt, this message translates to:
  /// **'PONTOS'**
  String get pointsCaps;

  /// No description provided for @recordingNow.
  ///
  /// In pt, this message translates to:
  /// **'gravando'**
  String get recordingNow;

  /// No description provided for @recordingFailed.
  ///
  /// In pt, this message translates to:
  /// **'a gravação falhou'**
  String get recordingFailed;

  /// No description provided for @goldenCount.
  ///
  /// In pt, this message translates to:
  /// **'Douradas {hit} / {total}'**
  String goldenCount(String hit, String total);

  /// No description provided for @perfect.
  ///
  /// In pt, this message translates to:
  /// **'Perfeito!'**
  String get perfect;

  /// No description provided for @great.
  ///
  /// In pt, this message translates to:
  /// **'Ótimo!'**
  String get great;

  /// No description provided for @good.
  ///
  /// In pt, this message translates to:
  /// **'Bom!'**
  String get good;

  /// No description provided for @almost.
  ///
  /// In pt, this message translates to:
  /// **'Quase!'**
  String get almost;

  /// No description provided for @enterShowsResult.
  ///
  /// In pt, this message translates to:
  /// **'Enter mostra o resultado'**
  String get enterShowsResult;

  /// No description provided for @audioOff.
  ///
  /// In pt, this message translates to:
  /// **'O áudio foi desligado'**
  String get audioOff;

  /// No description provided for @paused.
  ///
  /// In pt, this message translates to:
  /// **'Pausado'**
  String get paused;

  /// No description provided for @audioOffDetail.
  ///
  /// In pt, this message translates to:
  /// **'O microfone ou a saída de som foi desligado. Ligue de novo: a música continua do começo da frase.'**
  String get audioOffDetail;

  /// No description provided for @stopDetail.
  ///
  /// In pt, this message translates to:
  /// **'Uma música parada no meio fica no histórico, mas não vale recorde.'**
  String get stopDetail;

  /// No description provided for @nothingSung.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não cantou nada.'**
  String get nothingSung;

  /// No description provided for @discardAndLeave.
  ///
  /// In pt, this message translates to:
  /// **'Descartar e sair'**
  String get discardAndLeave;

  /// No description provided for @leave.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get leave;

  /// No description provided for @saveAndLeave.
  ///
  /// In pt, this message translates to:
  /// **'Salvar e sair'**
  String get saveAndLeave;

  /// No description provided for @restart.
  ///
  /// In pt, this message translates to:
  /// **'Recomeçar'**
  String get restart;

  /// No description provided for @whoSings.
  ///
  /// In pt, this message translates to:
  /// **'Quem vai cantar?'**
  String get whoSings;

  /// No description provided for @toSing.
  ///
  /// In pt, this message translates to:
  /// **'Para cantar {title}, de {artist}.'**
  String toSing(String title, String artist);

  /// No description provided for @sessions.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{Nunca cantou} =1{1 sessão} other{{n} sessões}}'**
  String sessions(int n);

  /// No description provided for @sessionsAndRecord.
  ///
  /// In pt, this message translates to:
  /// **'{sessions} · recorde {record}'**
  String sessionsAndRecord(String sessions, String record);

  /// No description provided for @newSinger.
  ///
  /// In pt, this message translates to:
  /// **'Novo usuário'**
  String get newSinger;

  /// No description provided for @newUserAccount.
  ///
  /// In pt, this message translates to:
  /// **'Cada pessoa canta com a própria conta: as notas ficam guardadas com ela e podem ir para o placar mundial. Lá aparece só o nome de usuário, nunca o email.'**
  String get newUserAccount;

  /// No description provided for @newUserMany.
  ///
  /// In pt, this message translates to:
  /// **'Diferente da maioria dos programas, aqui várias pessoas podem ficar conectadas ao mesmo tempo, cada uma na sua conta. Cada uma entra uma vez; depois é só escolher o seu cartão antes de cantar, sem sair da conta de ninguém.'**
  String get newUserMany;

  /// No description provided for @guest.
  ///
  /// In pt, this message translates to:
  /// **'Convidado'**
  String get guest;

  /// No description provided for @guestHint.
  ///
  /// In pt, this message translates to:
  /// **'Sem conta · só no histórico'**
  String get guestHint;

  /// No description provided for @guestOffBoard.
  ///
  /// In pt, this message translates to:
  /// **'Convidado: a nota fica só no histórico, fora de qualquer placar'**
  String get guestOffBoard;

  /// No description provided for @country.
  ///
  /// In pt, this message translates to:
  /// **'País'**
  String get country;

  /// No description provided for @countryHint.
  ///
  /// In pt, this message translates to:
  /// **'A bandeira aparece ao lado do seu nome no placar mundial'**
  String get countryHint;

  /// No description provided for @countrySearch.
  ///
  /// In pt, this message translates to:
  /// **'Procurar país'**
  String get countrySearch;

  /// No description provided for @countryNone.
  ///
  /// In pt, this message translates to:
  /// **'Sem país'**
  String get countryNone;

  /// No description provided for @accountTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conta {name}'**
  String accountTitle(String name);

  /// No description provided for @accountHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome de usuário, email, senha, país ou excluir a conta'**
  String get accountHint;

  /// No description provided for @accountEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar conta'**
  String get accountEdit;

  /// No description provided for @accountUsername.
  ///
  /// In pt, this message translates to:
  /// **'Trocar o nome de usuário'**
  String get accountUsername;

  /// No description provided for @accountUsernameDone.
  ///
  /// In pt, this message translates to:
  /// **'Agora você é {name} no placar mundial, também nas notas antigas.'**
  String accountUsernameDone(String name);

  /// No description provided for @accountEmail.
  ///
  /// In pt, this message translates to:
  /// **'Trocar o email'**
  String get accountEmail;

  /// No description provided for @accountEmailIntro.
  ///
  /// In pt, this message translates to:
  /// **'Hoje: {email}. Mandamos um link para o email novo (e outro para o atual); a troca só vale depois de confirmar.'**
  String accountEmailIntro(String email);

  /// No description provided for @accountNewEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email novo'**
  String get accountNewEmail;

  /// No description provided for @accountEmailSend.
  ///
  /// In pt, this message translates to:
  /// **'Mandar o link'**
  String get accountEmailSend;

  /// No description provided for @accountEmailSent.
  ///
  /// In pt, this message translates to:
  /// **'Link mandado para {email}. Até confirmar, a conta continua no email atual.'**
  String accountEmailSent(String email);

  /// No description provided for @accountPassword.
  ///
  /// In pt, this message translates to:
  /// **'Trocar a senha'**
  String get accountPassword;

  /// No description provided for @accountCurrentPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha atual'**
  String get accountCurrentPassword;

  /// No description provided for @accountNewPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha nova'**
  String get accountNewPassword;

  /// No description provided for @accountPasswordDone.
  ///
  /// In pt, this message translates to:
  /// **'Senha trocada.'**
  String get accountPasswordDone;

  /// No description provided for @accountSamePassword.
  ///
  /// In pt, this message translates to:
  /// **'A senha nova é igual à atual.'**
  String get accountSamePassword;

  /// No description provided for @accountDelete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a conta'**
  String get accountDelete;

  /// No description provided for @accountDeleteHint.
  ///
  /// In pt, this message translates to:
  /// **'Apaga a conta e todas as suas notas do placar mundial. Não tem volta'**
  String get accountDeleteHint;

  /// No description provided for @accountDeleteGo.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get accountDeleteGo;

  /// No description provided for @accountDeleteAsk.
  ///
  /// In pt, this message translates to:
  /// **'Excluir a conta {name}?'**
  String accountDeleteAsk(String name);

  /// No description provided for @accountDeleteDetail.
  ///
  /// In pt, this message translates to:
  /// **'A conta, o nome de usuário e todas as notas e vozes enviadas ao placar mundial são apagados para sempre. Neste computador o usuário continua, com o histórico e as gravações, mas sem conta.'**
  String get accountDeleteDetail;

  /// No description provided for @accountDeletePassword.
  ///
  /// In pt, this message translates to:
  /// **'Digite a senha para confirmar.'**
  String get accountDeletePassword;

  /// No description provided for @accountDeleted.
  ///
  /// In pt, this message translates to:
  /// **'Conta excluída. O usuário continua neste computador, sem conta.'**
  String get accountDeleted;

  /// No description provided for @forgotPassword.
  ///
  /// In pt, this message translates to:
  /// **'Esqueci a senha'**
  String get forgotPassword;

  /// No description provided for @forgotIntro.
  ///
  /// In pt, this message translates to:
  /// **'Digite o email da conta. Mandamos um código para você criar uma senha nova aqui mesmo.'**
  String get forgotIntro;

  /// No description provided for @forgotSend.
  ///
  /// In pt, this message translates to:
  /// **'Mandar o código'**
  String get forgotSend;

  /// No description provided for @forgotSent.
  ///
  /// In pt, this message translates to:
  /// **'Se {email} tiver conta, o código chega em instantes (olhe também o spam). Digite o código e a senha nova.'**
  String forgotSent(String email);

  /// No description provided for @forgotCode.
  ///
  /// In pt, this message translates to:
  /// **'Código do email'**
  String get forgotCode;

  /// No description provided for @forgotResend.
  ///
  /// In pt, this message translates to:
  /// **'Mandar de novo'**
  String get forgotResend;

  /// No description provided for @forgotWrongCode.
  ///
  /// In pt, this message translates to:
  /// **'Código errado ou vencido. Confira ou peça outro.'**
  String get forgotWrongCode;

  /// No description provided for @forgotDone.
  ///
  /// In pt, this message translates to:
  /// **'Senha trocada. Entre com a senha nova.'**
  String get forgotDone;

  /// No description provided for @support.
  ///
  /// In pt, this message translates to:
  /// **'Apoiar o projeto'**
  String get support;

  /// No description provided for @supportHint.
  ///
  /// In pt, this message translates to:
  /// **'O Kara-o-que? é gratuito. Se quiser ajudar, abre a página do Ko-fi no navegador'**
  String get supportHint;

  /// No description provided for @name.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get name;

  /// No description provided for @register.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar'**
  String get register;

  /// No description provided for @noRecordings.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma gravação ainda'**
  String get noRecordings;

  /// No description provided for @noRecordingsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Ligue “Gravar minha voz” antes de cantar.'**
  String get noRecordingsDetail;

  /// No description provided for @deleteRecording.
  ///
  /// In pt, this message translates to:
  /// **'Apagar a gravação?'**
  String get deleteRecording;

  /// No description provided for @deleteRecordingDetail.
  ///
  /// In pt, this message translates to:
  /// **'{title}, {when}. O arquivo é apagado de vez; a nota continua no histórico.'**
  String deleteRecordingDetail(String title, String when);

  /// No description provided for @sungFor.
  ///
  /// In pt, this message translates to:
  /// **'{time} cantados'**
  String sungFor(String time);

  /// No description provided for @lostSong.
  ///
  /// In pt, this message translates to:
  /// **'Sem a música'**
  String get lostSong;

  /// No description provided for @lostTip.
  ///
  /// In pt, this message translates to:
  /// **'A música não está mais neste computador. Abra para trazê-la de volta ou ouvir só a voz.'**
  String get lostTip;

  /// No description provided for @lostUnknown.
  ///
  /// In pt, this message translates to:
  /// **'O programa não sabe de qual versão do USDB esta música veio, então não pode baixá-la. Você pode ouvir só a voz.'**
  String get lostUnknown;

  /// No description provided for @cantOpen.
  ///
  /// In pt, this message translates to:
  /// **'Não abre'**
  String get cantOpen;

  /// No description provided for @openingRecording.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo a gravação…'**
  String get openingRecording;

  /// No description provided for @escGoesBack.
  ///
  /// In pt, this message translates to:
  /// **'Esc volta à lista'**
  String get escGoesBack;

  /// No description provided for @effectsOn.
  ///
  /// In pt, this message translates to:
  /// **'Efeitos ligados'**
  String get effectsOn;

  /// No description provided for @effectsOff.
  ///
  /// In pt, this message translates to:
  /// **'Efeitos desligados'**
  String get effectsOff;

  /// No description provided for @gainNow.
  ///
  /// In pt, this message translates to:
  /// **'Volume da voz gravada: {db} dB'**
  String gainNow(String db);

  /// No description provided for @songGainNow.
  ///
  /// In pt, this message translates to:
  /// **'Só nesta música: {db} dB'**
  String songGainNow(String db);

  /// No description provided for @outputLost.
  ///
  /// In pt, this message translates to:
  /// **'A saída de som foi desligada. Ligue de novo para continuar.'**
  String get outputLost;

  /// No description provided for @musicChanged.
  ///
  /// In pt, this message translates to:
  /// **'O áudio da música mudou depois da gravação: a voz pode estar fora do lugar.'**
  String get musicChanged;

  /// No description provided for @voiceEffects.
  ///
  /// In pt, this message translates to:
  /// **'Efeitos na voz'**
  String get voiceEffects;

  /// No description provided for @voiceEffectsHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale ao ouvir e ao exportar. O arquivo gravado não muda.'**
  String get voiceEffectsHint;

  /// No description provided for @voiceGain.
  ///
  /// In pt, this message translates to:
  /// **'Volume da voz gravada'**
  String get voiceGain;

  /// No description provided for @voiceGainHint.
  ///
  /// In pt, this message translates to:
  /// **'Para todas as gravações'**
  String get voiceGainHint;

  /// No description provided for @songGain.
  ///
  /// In pt, this message translates to:
  /// **'Volume só nesta música'**
  String get songGain;

  /// No description provided for @songGainHint.
  ///
  /// In pt, this message translates to:
  /// **'Soma com o volume geral, para este usuário'**
  String get songGainHint;

  /// No description provided for @reverb.
  ///
  /// In pt, this message translates to:
  /// **'Reverberação'**
  String get reverb;

  /// No description provided for @reverbHint.
  ///
  /// In pt, this message translates to:
  /// **'Eco de um ambiente'**
  String get reverbHint;

  /// No description provided for @room.
  ///
  /// In pt, this message translates to:
  /// **'Ambiente'**
  String get room;

  /// No description provided for @roomSmall.
  ///
  /// In pt, this message translates to:
  /// **'Sala'**
  String get roomSmall;

  /// No description provided for @roomStage.
  ///
  /// In pt, this message translates to:
  /// **'Palco'**
  String get roomStage;

  /// No description provided for @roomChurch.
  ///
  /// In pt, this message translates to:
  /// **'Igreja'**
  String get roomChurch;

  /// No description provided for @compression.
  ///
  /// In pt, this message translates to:
  /// **'Compressão'**
  String get compression;

  /// No description provided for @compressionHint.
  ///
  /// In pt, this message translates to:
  /// **'Aproxima os trechos fracos dos fortes'**
  String get compressionHint;

  /// No description provided for @low.
  ///
  /// In pt, this message translates to:
  /// **'Graves'**
  String get low;

  /// No description provided for @mid.
  ///
  /// In pt, this message translates to:
  /// **'Médios'**
  String get mid;

  /// No description provided for @high.
  ///
  /// In pt, this message translates to:
  /// **'Agudos'**
  String get high;

  /// No description provided for @lowCut.
  ///
  /// In pt, this message translates to:
  /// **'Cortar ruído grave'**
  String get lowCut;

  /// No description provided for @lowCutHint.
  ///
  /// In pt, this message translates to:
  /// **'Tira batidas no microfone e vibração'**
  String get lowCutHint;

  /// No description provided for @export.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get export;

  /// No description provided for @exported.
  ///
  /// In pt, this message translates to:
  /// **'Exportado'**
  String get exported;

  /// No description provided for @exportWhat.
  ///
  /// In pt, this message translates to:
  /// **'O que exportar'**
  String get exportWhat;

  /// No description provided for @exportFormat.
  ///
  /// In pt, this message translates to:
  /// **'Formato'**
  String get exportFormat;

  /// No description provided for @voiceAndMusic.
  ///
  /// In pt, this message translates to:
  /// **'Voz e música'**
  String get voiceAndMusic;

  /// No description provided for @voiceOnly.
  ///
  /// In pt, this message translates to:
  /// **'Só a voz'**
  String get voiceOnly;

  /// No description provided for @fileVoiceAndMusic.
  ///
  /// In pt, this message translates to:
  /// **'voz e música'**
  String get fileVoiceAndMusic;

  /// No description provided for @fileVoiceOnly.
  ///
  /// In pt, this message translates to:
  /// **'só a voz'**
  String get fileVoiceOnly;

  /// No description provided for @exportHint.
  ///
  /// In pt, this message translates to:
  /// **'Sai como está tocando, com os volumes e efeitos de agora.'**
  String get exportHint;

  /// No description provided for @video.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo'**
  String get video;

  /// No description provided for @fileVideo.
  ///
  /// In pt, this message translates to:
  /// **'vídeo'**
  String get fileVideo;

  /// No description provided for @videoFps.
  ///
  /// In pt, this message translates to:
  /// **'Quadros por segundo'**
  String get videoFps;

  /// No description provided for @videoFpsHint.
  ///
  /// In pt, this message translates to:
  /// **'30: arquivo menor e pronto mais cedo; 60: movimento mais suave'**
  String get videoFpsHint;

  /// No description provided for @videoHint.
  ///
  /// In pt, this message translates to:
  /// **'A curva, a letra e a nota, com os volumes e efeitos de agora. Leva alguns minutos.'**
  String get videoHint;

  /// No description provided for @errVideoTool.
  ///
  /// In pt, this message translates to:
  /// **'Para exportar vídeo é preciso o UVR'**
  String get errVideoTool;

  /// No description provided for @errVideoToolDo.
  ///
  /// In pt, this message translates to:
  /// **'O programa que faz o MP4 vem com o Ultimate Vocal Remover. Instale o UVR 6 neste computador.'**
  String get errVideoToolDo;

  /// No description provided for @timeLeft.
  ///
  /// In pt, this message translates to:
  /// **'faltam {time}'**
  String timeLeft(String time);

  /// No description provided for @showInFolder.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar na pasta'**
  String get showInFolder;

  /// No description provided for @records.
  ///
  /// In pt, this message translates to:
  /// **'Recordes'**
  String get records;

  /// No description provided for @history.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get history;

  /// No description provided for @noRecords.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum recorde ainda'**
  String get noRecords;

  /// No description provided for @noRecordsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Cante uma música inteira para entrar no placar.'**
  String get noRecordsDetail;

  /// No description provided for @noSessions.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma sessão ainda'**
  String get noSessions;

  /// No description provided for @noSessionsDetail.
  ///
  /// In pt, this message translates to:
  /// **'Cada vez que você canta e salva aparece aqui.'**
  String get noSessionsDetail;

  /// No description provided for @recordingWasDeleted.
  ///
  /// In pt, this message translates to:
  /// **'A gravação desta sessão foi apagada.'**
  String get recordingWasDeleted;

  /// No description provided for @sessionNotRecorded.
  ///
  /// In pt, this message translates to:
  /// **'Esta sessão não foi gravada.'**
  String get sessionNotRecorded;

  /// No description provided for @incomplete.
  ///
  /// In pt, this message translates to:
  /// **'Incompleta'**
  String get incomplete;

  /// No description provided for @offScores.
  ///
  /// In pt, this message translates to:
  /// **'Fora do placar'**
  String get offScores;

  /// No description provided for @oldCount.
  ///
  /// In pt, this message translates to:
  /// **'Cálculo antigo'**
  String get oldCount;

  /// No description provided for @hasRecording.
  ///
  /// In pt, this message translates to:
  /// **'Tem gravação'**
  String get hasRecording;

  /// No description provided for @catAudio.
  ///
  /// In pt, this message translates to:
  /// **'Áudio'**
  String get catAudio;

  /// No description provided for @catMicrophone.
  ///
  /// In pt, this message translates to:
  /// **'Microfone e detecção'**
  String get catMicrophone;

  /// No description provided for @catVoice.
  ///
  /// In pt, this message translates to:
  /// **'Voz e efeitos'**
  String get catVoice;

  /// No description provided for @catVolumes.
  ///
  /// In pt, this message translates to:
  /// **'Volumes ao abrir'**
  String get catVolumes;

  /// No description provided for @catRecordings.
  ///
  /// In pt, this message translates to:
  /// **'Gravações'**
  String get catRecordings;

  /// No description provided for @catSongs.
  ///
  /// In pt, this message translates to:
  /// **'Músicas e separação'**
  String get catSongs;

  /// No description provided for @catLook.
  ///
  /// In pt, this message translates to:
  /// **'Aparência e idioma'**
  String get catLook;

  /// No description provided for @catSingers.
  ///
  /// In pt, this message translates to:
  /// **'Usuários'**
  String get catSingers;

  /// No description provided for @noSingers.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum usuário ainda'**
  String get noSingers;

  /// No description provided for @microphone.
  ///
  /// In pt, this message translates to:
  /// **'Microfone'**
  String get microphone;

  /// No description provided for @output.
  ///
  /// In pt, this message translates to:
  /// **'Saída de som'**
  String get output;

  /// No description provided for @systemDefault.
  ///
  /// In pt, this message translates to:
  /// **'Padrão do Windows'**
  String get systemDefault;

  /// No description provided for @deviceOff.
  ///
  /// In pt, this message translates to:
  /// **'Não está ligado agora; uso o padrão do Windows'**
  String get deviceOff;

  /// No description provided for @delay.
  ///
  /// In pt, this message translates to:
  /// **'Compensação de atraso'**
  String get delay;

  /// No description provided for @delayHint.
  ///
  /// In pt, this message translates to:
  /// **'Tempo entre o som sair e a sua voz voltar ao programa. Meça com “Calibrar áudio”.'**
  String get delayHint;

  /// No description provided for @delayMeasured.
  ///
  /// In pt, this message translates to:
  /// **'Medido em {when}'**
  String delayMeasured(String when);

  /// No description provided for @calibrate.
  ///
  /// In pt, this message translates to:
  /// **'Calibrar áudio'**
  String get calibrate;

  /// No description provided for @calibrateHint.
  ///
  /// In pt, this message translates to:
  /// **'Mede o atraso com o fone encostado no microfone'**
  String get calibrateHint;

  /// No description provided for @calibrateSteps.
  ///
  /// In pt, this message translates to:
  /// **'Encoste um lado do fone no microfone e deixe o volume do Windows num nível normal. Vou tocar sons curtos por 14 segundos. Fique em silêncio.'**
  String get calibrateSteps;

  /// No description provided for @calibrating.
  ///
  /// In pt, this message translates to:
  /// **'Medindo. Fique em silêncio e não mexa no fone.'**
  String get calibrating;

  /// No description provided for @calibrated.
  ///
  /// In pt, this message translates to:
  /// **'O microfone ouviu {heard} de {played} sons, e o atraso ficou firme.'**
  String calibrated(String heard, String played);

  /// No description provided for @calibrationShaky.
  ///
  /// In pt, this message translates to:
  /// **'O microfone ouviu {heard} de {played} sons, mas o atraso variou. Encoste melhor o fone e repita.'**
  String calibrationShaky(String heard, String played);

  /// No description provided for @useThis.
  ///
  /// In pt, this message translates to:
  /// **'Usar este valor'**
  String get useThis;

  /// No description provided for @sameVolume.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo volume em todas as músicas'**
  String get sameVolume;

  /// No description provided for @sameVolumeHint.
  ///
  /// In pt, this message translates to:
  /// **'Compensa músicas gravadas mais altas ou mais baixas'**
  String get sameVolumeHint;

  /// No description provided for @micHeard.
  ///
  /// In pt, this message translates to:
  /// **'Ouvindo a sua voz'**
  String get micHeard;

  /// No description provided for @micQuiet.
  ///
  /// In pt, this message translates to:
  /// **'Abaixo do volume mínimo: conta como silêncio'**
  String get micQuiet;

  /// No description provided for @sensitivity.
  ///
  /// In pt, this message translates to:
  /// **'Sensibilidade do microfone'**
  String get sensitivity;

  /// No description provided for @sensitivityHint.
  ///
  /// In pt, this message translates to:
  /// **'Volume mínimo para contar como voz. Mais baixo ouve sons mais fracos.'**
  String get sensitivityHint;

  /// No description provided for @anyOctave.
  ///
  /// In pt, this message translates to:
  /// **'Aceitar qualquer oitava'**
  String get anyOctave;

  /// No description provided for @anyOctaveHint.
  ///
  /// In pt, this message translates to:
  /// **'Cantar a mesma nota mais grave ou mais aguda também vale'**
  String get anyOctaveHint;

  /// No description provided for @whenSinging.
  ///
  /// In pt, this message translates to:
  /// **'AO CANTAR'**
  String get whenSinging;

  /// No description provided for @whenListening.
  ///
  /// In pt, this message translates to:
  /// **'AO OUVIR GRAVAÇÕES'**
  String get whenListening;

  /// No description provided for @recordByDefault.
  ///
  /// In pt, this message translates to:
  /// **'Começar com a gravação ligada'**
  String get recordByDefault;

  /// No description provided for @recordByDefaultHint.
  ///
  /// In pt, this message translates to:
  /// **'Dá para mudar antes de cada música'**
  String get recordByDefaultHint;

  /// No description provided for @spaceLimit.
  ///
  /// In pt, this message translates to:
  /// **'Espaço para gravações'**
  String get spaceLimit;

  /// No description provided for @spaceLimitHint.
  ///
  /// In pt, this message translates to:
  /// **'Usando {mb} MB. Ao passar do limite, as mais antigas são apagadas.'**
  String spaceLimitHint(String mb);

  /// No description provided for @recordingsFolder.
  ///
  /// In pt, this message translates to:
  /// **'Pasta das gravações'**
  String get recordingsFolder;

  /// No description provided for @exportFolder.
  ///
  /// In pt, this message translates to:
  /// **'Pasta das exportações'**
  String get exportFolder;

  /// No description provided for @songFolders.
  ///
  /// In pt, this message translates to:
  /// **'Pasta de músicas'**
  String get songFolders;

  /// No description provided for @songFolder.
  ///
  /// In pt, this message translates to:
  /// **'Pasta de músicas'**
  String get songFolder;

  /// No description provided for @addFolder.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar pasta'**
  String get addFolder;

  /// No description provided for @addFolderHint.
  ///
  /// In pt, this message translates to:
  /// **'Uma pasta com músicas do UltraStar; as subpastas também entram'**
  String get addFolderHint;

  /// No description provided for @lastFolder.
  ///
  /// In pt, this message translates to:
  /// **'É preciso ter pelo menos uma pasta de músicas.'**
  String get lastFolder;

  /// No description provided for @removeFolder.
  ///
  /// In pt, this message translates to:
  /// **'Tirar esta pasta da lista?'**
  String get removeFolder;

  /// No description provided for @removeFolderDetail.
  ///
  /// In pt, this message translates to:
  /// **'{path}\nNada é apagado do disco.'**
  String removeFolderDetail(String path);

  /// No description provided for @uvrMissing.
  ///
  /// In pt, this message translates to:
  /// **'Separa a voz da música e muda o tom'**
  String get uvrMissing;

  /// No description provided for @installed.
  ///
  /// In pt, this message translates to:
  /// **'Instalado'**
  String get installed;

  /// No description provided for @notInstalled.
  ///
  /// In pt, this message translates to:
  /// **'Não instalado'**
  String get notInstalled;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In pt, this message translates to:
  /// **'O do Windows'**
  String get systemLanguage;

  /// No description provided for @fullScreen.
  ///
  /// In pt, this message translates to:
  /// **'Tela cheia'**
  String get fullScreen;

  /// No description provided for @fullScreenHint.
  ///
  /// In pt, this message translates to:
  /// **'F11 muda em qualquer tela'**
  String get fullScreenHint;

  /// No description provided for @version.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get version;

  /// No description provided for @removeSinger.
  ///
  /// In pt, this message translates to:
  /// **'Sair e tirar {name} da lista?'**
  String removeSinger(String name);

  /// No description provided for @removeSingerDetail.
  ///
  /// In pt, this message translates to:
  /// **'As notas e gravações ficam guardadas. Cadastrar o mesmo nome traz tudo de volta.'**
  String get removeSingerDetail;

  /// No description provided for @removeAccountDetail.
  ///
  /// In pt, this message translates to:
  /// **'Sai da conta neste PC e o usuário sai da lista. As notas e gravações ficam guardadas e voltam quando você entrar de novo nessa conta.'**
  String get removeAccountDetail;

  /// No description provided for @deviceOn.
  ///
  /// In pt, this message translates to:
  /// **'Ligado: {name}'**
  String deviceOn(String name);

  /// No description provided for @deviceGone.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: {name}'**
  String deviceGone(String name);

  /// No description provided for @keyOriginalCurve.
  ///
  /// In pt, this message translates to:
  /// **'curva original'**
  String get keyOriginalCurve;

  /// No description provided for @keyDiagnostics.
  ///
  /// In pt, this message translates to:
  /// **'diagnóstico'**
  String get keyDiagnostics;

  /// No description provided for @originalShown.
  ///
  /// In pt, this message translates to:
  /// **'Curva da voz original à mostra'**
  String get originalShown;

  /// No description provided for @originalHidden.
  ///
  /// In pt, this message translates to:
  /// **'Curva da voz original escondida'**
  String get originalHidden;

  /// No description provided for @showOriginal.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar a curva da voz original'**
  String get showOriginal;

  /// No description provided for @showOriginalHint.
  ///
  /// In pt, this message translates to:
  /// **'C muda durante a música; vale também nas gravações'**
  String get showOriginalHint;

  /// No description provided for @cover.
  ///
  /// In pt, this message translates to:
  /// **'Cobertura'**
  String get cover;

  /// No description provided for @showMomentum.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar os mostradores de embalo e cobertura'**
  String get showMomentum;

  /// No description provided for @showMomentumHint.
  ///
  /// In pt, this message translates to:
  /// **'Embalo sobe a cada caixa acertada e cai a cada erro. Cobertura é quanto das últimas caixas você cantou no tom. Não mudam a nota'**
  String get showMomentumHint;

  /// No description provided for @difficulty.
  ///
  /// In pt, this message translates to:
  /// **'Dificuldade dos mostradores'**
  String get difficulty;

  /// No description provided for @difficultyEasy.
  ///
  /// In pt, this message translates to:
  /// **'Fácil'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In pt, this message translates to:
  /// **'Médio'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In pt, this message translates to:
  /// **'Difícil'**
  String get difficultyHard;

  /// No description provided for @difficultyHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale a partir da próxima música e fica guardada com a sessão. Quanto mais difícil, mais afinação para subir e mais se perde num erro. Não muda a nota'**
  String get difficultyHint;

  /// No description provided for @gaugeSize.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho dos mostradores'**
  String get gaugeSize;

  /// No description provided for @gaugeSizeHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale ao cantar e ao ouvir gravações'**
  String get gaugeSizeHint;

  /// No description provided for @gaugeSmall.
  ///
  /// In pt, this message translates to:
  /// **'Pequeno'**
  String get gaugeSmall;

  /// No description provided for @gaugeMedium.
  ///
  /// In pt, this message translates to:
  /// **'Médio'**
  String get gaugeMedium;

  /// No description provided for @gaugeLarge.
  ///
  /// In pt, this message translates to:
  /// **'Grande'**
  String get gaugeLarge;

  /// No description provided for @momentumCold.
  ///
  /// In pt, this message translates to:
  /// **'Frio'**
  String get momentumCold;

  /// No description provided for @momentumWarm.
  ///
  /// In pt, this message translates to:
  /// **'Aquecendo'**
  String get momentumWarm;

  /// No description provided for @momentumHot.
  ///
  /// In pt, this message translates to:
  /// **'Embalado'**
  String get momentumHot;

  /// No description provided for @momentumFire.
  ///
  /// In pt, this message translates to:
  /// **'Pegando fogo!'**
  String get momentumFire;

  /// No description provided for @bestMomentum.
  ///
  /// In pt, this message translates to:
  /// **'Maior embalo: {count} ({level})'**
  String bestMomentum(String count, String level);

  /// No description provided for @momentumRecord.
  ///
  /// In pt, this message translates to:
  /// **'Recorde pessoal!'**
  String get momentumRecord;

  /// No description provided for @perfectRun.
  ///
  /// In pt, this message translates to:
  /// **'Sem errar nenhuma caixa!'**
  String get perfectRun;

  /// No description provided for @diagQuiet.
  ///
  /// In pt, this message translates to:
  /// **'Volume baixo'**
  String get diagQuiet;

  /// No description provided for @diagNoise.
  ///
  /// In pt, this message translates to:
  /// **'Pouco periódico'**
  String get diagNoise;

  /// No description provided for @diagVoice.
  ///
  /// In pt, this message translates to:
  /// **'Com tom'**
  String get diagVoice;

  /// No description provided for @diagTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Trecho curto demais'**
  String get diagTooShort;

  /// No description provided for @diagLevel.
  ///
  /// In pt, this message translates to:
  /// **'Volume'**
  String get diagLevel;

  /// No description provided for @diagPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Periodicidade'**
  String get diagPeriod;

  /// No description provided for @diagLimit.
  ///
  /// In pt, this message translates to:
  /// **'{value} (limiar {limit})'**
  String diagLimit(String value, String limit);

  /// No description provided for @diagAnalyzing.
  ///
  /// In pt, this message translates to:
  /// **'Voz original: analisando…'**
  String get diagAnalyzing;

  /// No description provided for @diagNoOriginal.
  ///
  /// In pt, this message translates to:
  /// **'Voz original: esta música não tem vocal separado'**
  String get diagNoOriginal;

  /// No description provided for @diagCoverage.
  ///
  /// In pt, this message translates to:
  /// **'{part} do vocal tem tom com esses limiares'**
  String diagCoverage(String part);

  /// No description provided for @diagLatency.
  ///
  /// In pt, this message translates to:
  /// **'Windows: entrada {input} ms, saída {output} ms · atraso {delay} ms'**
  String diagLatency(String input, String output, String delay);

  /// No description provided for @diagFaults.
  ///
  /// In pt, this message translates to:
  /// **'Falhas: {output} na saída, {mic} no microfone'**
  String diagFaults(String output, String mic);

  /// No description provided for @diagNoFaults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma falha de áudio'**
  String get diagNoFaults;

  /// No description provided for @diagStalls.
  ///
  /// In pt, this message translates to:
  /// **'Travadas da tela (mais de 0,1 s): {count}'**
  String diagStalls(String count);

  /// No description provided for @diagNoStalls.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma travada da tela'**
  String get diagNoStalls;

  /// No description provided for @diagPeak.
  ///
  /// In pt, this message translates to:
  /// **'Pico nesta música: {db} dB (0 = estoura)'**
  String diagPeak(String db);

  /// No description provided for @diagClipped.
  ///
  /// In pt, this message translates to:
  /// **'Estourou: diminua o ganho do microfone'**
  String get diagClipped;

  /// No description provided for @addSongs.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar músicas'**
  String get addSongs;

  /// No description provided for @keyAddSongs.
  ///
  /// In pt, this message translates to:
  /// **'adicionar músicas'**
  String get keyAddSongs;

  /// No description provided for @addStep1.
  ///
  /// In pt, this message translates to:
  /// **'Ache a música no USDB'**
  String get addStep1;

  /// No description provided for @addStep1Do.
  ///
  /// In pt, this message translates to:
  /// **'O site do UltraStar tem as notas e a letra. Baixe o .txt (é preciso uma conta grátis).'**
  String get addStep1Do;

  /// No description provided for @addStep2.
  ///
  /// In pt, this message translates to:
  /// **'Ponha o .txt na pasta de entrada'**
  String get addStep2;

  /// No description provided for @addStep3.
  ///
  /// In pt, this message translates to:
  /// **'Prepare'**
  String get addStep3;

  /// No description provided for @addStep3Do.
  ///
  /// In pt, this message translates to:
  /// **'O programa baixa o áudio do YouTube indicado no .txt e separa a voz do instrumental.'**
  String get addStep3Do;

  /// No description provided for @openUsdb.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o USDB'**
  String get openUsdb;

  /// No description provided for @openInbox.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a pasta'**
  String get openInbox;

  /// No description provided for @prepareN.
  ///
  /// In pt, this message translates to:
  /// **'Preparar {count}'**
  String prepareN(String count);

  /// No description provided for @prepareNone.
  ///
  /// In pt, this message translates to:
  /// **'Nada para preparar'**
  String get prepareNone;

  /// No description provided for @stopPreparing.
  ///
  /// In pt, this message translates to:
  /// **'Parar'**
  String get stopPreparing;

  /// No description provided for @haveFolder.
  ///
  /// In pt, this message translates to:
  /// **'Já tem músicas do UltraStar no computador?'**
  String get haveFolder;

  /// No description provided for @addSongFolder.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar a pasta'**
  String get addSongFolder;

  /// No description provided for @inboxEmpty.
  ///
  /// In pt, this message translates to:
  /// **'A pasta de entrada está vazia'**
  String get inboxEmpty;

  /// No description provided for @inboxEmptyDo.
  ///
  /// In pt, this message translates to:
  /// **'Os .txt que você puser nela aparecem aqui.'**
  String get inboxEmptyDo;

  /// No description provided for @issueNotASong.
  ///
  /// In pt, this message translates to:
  /// **'Não é uma música do UltraStar'**
  String get issueNotASong;

  /// No description provided for @issueNoVideo.
  ///
  /// In pt, this message translates to:
  /// **'Sem link do YouTube na tag #VIDEO'**
  String get issueNoVideo;

  /// No description provided for @issueFolderExists.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma pasta com este nome'**
  String get issueFolderExists;

  /// No description provided for @prepWaiting.
  ///
  /// In pt, this message translates to:
  /// **'Na fila'**
  String get prepWaiting;

  /// No description provided for @prepReady.
  ///
  /// In pt, this message translates to:
  /// **'Pronta para preparar'**
  String get prepReady;

  /// No description provided for @prepDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronta para cantar'**
  String get prepDone;

  /// No description provided for @stepStarting.
  ///
  /// In pt, this message translates to:
  /// **'Começando'**
  String get stepStarting;

  /// No description provided for @stepDownloader.
  ///
  /// In pt, this message translates to:
  /// **'Baixando o yt-dlp (24 MB)'**
  String get stepDownloader;

  /// No description provided for @stepJsEngine.
  ///
  /// In pt, this message translates to:
  /// **'Baixando o Deno (44 MB)'**
  String get stepJsEngine;

  /// No description provided for @stepModel.
  ///
  /// In pt, this message translates to:
  /// **'Baixando o modelo de separação (913 MB)'**
  String get stepModel;

  /// No description provided for @stepDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando do YouTube'**
  String get stepDownloading;

  /// No description provided for @stepConverting.
  ///
  /// In pt, this message translates to:
  /// **'Convertendo o áudio'**
  String get stepConverting;

  /// No description provided for @stepUpdating.
  ///
  /// In pt, this message translates to:
  /// **'Atualizando o yt-dlp'**
  String get stepUpdating;

  /// No description provided for @stepLoadingModel.
  ///
  /// In pt, this message translates to:
  /// **'Carregando o modelo de separação'**
  String get stepLoadingModel;

  /// No description provided for @stepSeparating.
  ///
  /// In pt, this message translates to:
  /// **'Separando a voz'**
  String get stepSeparating;

  /// No description provided for @stepSaving.
  ///
  /// In pt, this message translates to:
  /// **'Salvando voz e instrumental'**
  String get stepSaving;

  /// No description provided for @leftMinutes.
  ///
  /// In pt, this message translates to:
  /// **'faltam uns {n} min'**
  String leftMinutes(String n);

  /// No description provided for @leftSeconds.
  ///
  /// In pt, this message translates to:
  /// **'faltam uns {n} s'**
  String leftSeconds(String n);

  /// No description provided for @uvrNeeded.
  ///
  /// In pt, this message translates to:
  /// **'Falta o Ultimate Vocal Remover'**
  String get uvrNeeded;

  /// No description provided for @uvrNeededDo.
  ///
  /// In pt, this message translates to:
  /// **'É ele que separa a voz da música. Instale a versão 6 e volte aqui.'**
  String get uvrNeededDo;

  /// No description provided for @uvrDownload.
  ///
  /// In pt, this message translates to:
  /// **'Página do UVR'**
  String get uvrDownload;

  /// No description provided for @searchAgainShort.
  ///
  /// In pt, this message translates to:
  /// **'Procurar de novo'**
  String get searchAgainShort;

  /// No description provided for @noticeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Antes de baixar'**
  String get noticeTitle;

  /// No description provided for @noticeText.
  ///
  /// In pt, this message translates to:
  /// **'Baixe só músicas que você tem o direito de usar. O áudio vem do YouTube e fica só neste computador.'**
  String get noticeText;

  /// No description provided for @firstTimeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Na primeira vez'**
  String get firstTimeTitle;

  /// No description provided for @firstTimeText.
  ///
  /// In pt, this message translates to:
  /// **'O programa vai baixar dos sites oficiais, conferindo cada arquivo:\n{list}'**
  String firstTimeText(String list);

  /// No description provided for @firstTimeTools.
  ///
  /// In pt, this message translates to:
  /// **'• yt-dlp e Deno, para ler o YouTube (68 MB)'**
  String get firstTimeTools;

  /// No description provided for @firstTimeModel.
  ///
  /// In pt, this message translates to:
  /// **'• o modelo que separa a voz (913 MB, fica na pasta do UVR)'**
  String get firstTimeModel;

  /// No description provided for @continueAction.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continueAction;

  /// No description provided for @prepFinished.
  ///
  /// In pt, this message translates to:
  /// **'Preparo terminado: {done} prontas, {failed} com problema.'**
  String prepFinished(String done, String failed);

  /// No description provided for @prepRunningExit.
  ///
  /// In pt, this message translates to:
  /// **'Há músicas sendo preparadas'**
  String get prepRunningExit;

  /// No description provided for @prepRunningExitDo.
  ///
  /// In pt, this message translates to:
  /// **'Fechar agora para o preparo. A música em andamento volta para a fila.'**
  String get prepRunningExitDo;

  /// No description provided for @closeAnyway.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get closeAnyway;

  /// No description provided for @closeProgram.
  ///
  /// In pt, this message translates to:
  /// **'Fechar o programa'**
  String get closeProgram;

  /// No description provided for @separationModel.
  ///
  /// In pt, this message translates to:
  /// **'Modelo de separação'**
  String get separationModel;

  /// No description provided for @separationModelHint.
  ///
  /// In pt, this message translates to:
  /// **'O padrão é o MB-Roformer-Kim. Outros modelos se instalam pelo próprio UVR.'**
  String get separationModelHint;

  /// No description provided for @loadingModels.
  ///
  /// In pt, this message translates to:
  /// **'Lendo os modelos do UVR…'**
  String get loadingModels;

  /// No description provided for @defaultModel.
  ///
  /// In pt, this message translates to:
  /// **'{name} (padrão)'**
  String defaultModel(String name);

  /// No description provided for @errNoUvr.
  ///
  /// In pt, this message translates to:
  /// **'Falta o Ultimate Vocal Remover'**
  String get errNoUvr;

  /// No description provided for @errNoUvrDo.
  ///
  /// In pt, this message translates to:
  /// **'Instale o UVR 6 para separar a voz das músicas.'**
  String get errNoUvrDo;

  /// No description provided for @errFolderExists.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma pasta com este nome'**
  String get errFolderExists;

  /// No description provided for @errFolderExistsDo.
  ///
  /// In pt, this message translates to:
  /// **'Renomeie o .txt ou a pasta que já existe.'**
  String get errFolderExistsDo;

  /// No description provided for @errDownload.
  ///
  /// In pt, this message translates to:
  /// **'Não baixou do YouTube'**
  String get errDownload;

  /// No description provided for @errDownloadDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira o link na tag #VIDEO. ({detail})'**
  String errDownloadDo(String detail);

  /// No description provided for @errSeparation.
  ///
  /// In pt, this message translates to:
  /// **'O UVR não separou a voz'**
  String get errSeparation;

  /// No description provided for @errSeparationDo.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo ou escolha outro modelo. ({detail})'**
  String errSeparationDo(String detail);

  /// No description provided for @errNoStems.
  ///
  /// In pt, this message translates to:
  /// **'Este modelo não separa a voz'**
  String get errNoStems;

  /// No description provided for @errNoStemsDo.
  ///
  /// In pt, this message translates to:
  /// **'Escolha outro modelo em Configurações > Músicas. ({detail})'**
  String errNoStemsDo(String detail);

  /// No description provided for @errNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui baixar'**
  String get errNetwork;

  /// No description provided for @errNetworkDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira a internet e tente de novo; o que já veio não se perde. ({detail})'**
  String errNetworkDo(String detail);

  /// No description provided for @errCorrupted.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo baixado não confere com o do site oficial'**
  String get errCorrupted;

  /// No description provided for @errCorruptedDo.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo. ({detail})'**
  String errCorruptedDo(String detail);

  /// No description provided for @errDiskFull.
  ///
  /// In pt, this message translates to:
  /// **'Falta espaço no disco'**
  String get errDiskFull;

  /// No description provided for @errDiskFullDo.
  ///
  /// In pt, this message translates to:
  /// **'Libere 1,1 GB em {detail}.'**
  String errDiskFullDo(String detail);

  /// No description provided for @voiceHeard.
  ///
  /// In pt, this message translates to:
  /// **'Verde: o detector ouve sua voz (volume e rigor). Vermelho: algum dos dois barrou.'**
  String get voiceHeard;

  /// No description provided for @liveMonitor.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir minha voz na caixa'**
  String get liveMonitor;

  /// No description provided for @liveMonitorHint.
  ///
  /// In pt, this message translates to:
  /// **'Retorno ao vivo pela saída do programa, com os efeitos de Voz e efeitos. Desligue se o microfone já tem retorno próprio'**
  String get liveMonitorHint;

  /// No description provided for @liveMonitorVolume.
  ///
  /// In pt, this message translates to:
  /// **'Volume do retorno'**
  String get liveMonitorVolume;

  /// No description provided for @listenMic.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir o microfone no fone'**
  String get listenMic;

  /// No description provided for @listenMicHint.
  ///
  /// In pt, this message translates to:
  /// **'Voz limpa, sem efeitos, só enquanto esta tela estiver aberta. Use fone de ouvido: na caixa de som a voz volta para o microfone e apita'**
  String get listenMicHint;

  /// No description provided for @listenWithFx.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir minha voz com os efeitos'**
  String get listenWithFx;

  /// No description provided for @listenWithFxHint.
  ///
  /// In pt, this message translates to:
  /// **'Cante e ajuste os efeitos abaixo ouvindo o resultado, só enquanto esta tela estiver aberta. Use fone de ouvido. O volume da voz gravada não muda o que você ouve aqui'**
  String get listenWithFxHint;

  /// No description provided for @uvrReminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'O Ultimate Vocal Remover 6 não foi instalado'**
  String get uvrReminderTitle;

  /// No description provided for @dontRemind.
  ///
  /// In pt, this message translates to:
  /// **'Não lembrar mais'**
  String get dontRemind;

  /// No description provided for @keyMonitor.
  ///
  /// In pt, this message translates to:
  /// **'voz na caixa'**
  String get keyMonitor;

  /// No description provided for @monitorName.
  ///
  /// In pt, this message translates to:
  /// **'Sua voz na caixa'**
  String get monitorName;

  /// No description provided for @voiceFile.
  ///
  /// In pt, this message translates to:
  /// **'Voz de um arquivo no lugar do microfone (teste)'**
  String get voiceFile;

  /// No description provided for @voiceFileHint.
  ///
  /// In pt, this message translates to:
  /// **'Para comparar versões: a música toca e a voz do arquivo é medida como se viesse do microfone. Use uma voz exportada sem efeitos, que começa junto com a música. Não grava nem salva.'**
  String get voiceFileHint;

  /// No description provided for @voiceFilePick.
  ///
  /// In pt, this message translates to:
  /// **'Escolher arquivo'**
  String get voiceFilePick;

  /// No description provided for @voiceFileBadge.
  ///
  /// In pt, this message translates to:
  /// **'Teste: voz de {name} (não salva)'**
  String voiceFileBadge(String name);

  /// No description provided for @voiceFileLoading.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o arquivo...'**
  String get voiceFileLoading;

  /// No description provided for @voiceFileVolume.
  ///
  /// In pt, this message translates to:
  /// **'Voz do arquivo'**
  String get voiceFileVolume;

  /// No description provided for @keyGreenHits.
  ///
  /// In pt, this message translates to:
  /// **'cores do acerto'**
  String get keyGreenHits;

  /// No description provided for @greenHitsOn.
  ///
  /// In pt, this message translates to:
  /// **'Cores do acerto: ligadas'**
  String get greenHitsOn;

  /// No description provided for @greenHitsOff.
  ///
  /// In pt, this message translates to:
  /// **'Cores do acerto: desligadas'**
  String get greenHitsOff;

  /// No description provided for @greenHits.
  ///
  /// In pt, this message translates to:
  /// **'Cores do acerto'**
  String get greenHits;

  /// No description provided for @greenHitsHint.
  ///
  /// In pt, this message translates to:
  /// **'Onde você acerta, a caixa e a curva vão do laranja (a meio semitom da nota) ao verde (a 0,1 ou menos). Desligado, a caixa fica verde e a curva é branca. A pontuação não muda. L muda durante a música'**
  String get greenHitsHint;

  /// No description provided for @curveGap.
  ///
  /// In pt, this message translates to:
  /// **'Ligar falhas curtas da curva'**
  String get curveGap;

  /// No description provided for @curveGapHint.
  ///
  /// In pt, this message translates to:
  /// **'Falha da detecção até este tamanho é ligada por cima; 0 = a curva quebra em toda falha. Não muda a nota'**
  String get curveGapHint;

  /// No description provided for @detectionParams.
  ///
  /// In pt, this message translates to:
  /// **'SwiftF0 {yin} · volume mínimo {gate} dB · janela {window} · {low}–{high} Hz · {rate}/s · acerto ±{tol} · atraso {delay} ms · dobra de oitava {fold}'**
  String detectionParams(
    String yin,
    String gate,
    String window,
    String low,
    String high,
    String rate,
    String tol,
    String delay,
    String fold,
  );

  /// No description provided for @foldOn.
  ///
  /// In pt, this message translates to:
  /// **'ligada'**
  String get foldOn;

  /// No description provided for @foldOff.
  ///
  /// In pt, this message translates to:
  /// **'desligada'**
  String get foldOff;

  /// No description provided for @catOnline.
  ///
  /// In pt, this message translates to:
  /// **'Placar mundial'**
  String get catOnline;

  /// No description provided for @onlineIntro.
  ///
  /// In pt, this message translates to:
  /// **'Cada usuário entra na sua conta, na tela \"Quem vai cantar?\" (E entra, C cria uma conta), e várias pessoas podem estar cada uma na sua conta neste PC. As notas que valem vão ao placar mundial, sempre com a voz gravada, quando você escolhe (no resultado ou no Histórico) ou todas sozinhas. Lá aparece só o nome de usuário, nunca o email, e quem tem conta pode ouvir. Para editar uma conta ou sair dela, use Configurações > Usuários.'**
  String get onlineIntro;

  /// No description provided for @onlineSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get onlineSignIn;

  /// No description provided for @onlineSignInHint.
  ///
  /// In pt, this message translates to:
  /// **'Já tenho uma conta'**
  String get onlineSignInHint;

  /// No description provided for @onlineSignUp.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta'**
  String get onlineSignUp;

  /// No description provided for @onlineSignUpHint.
  ///
  /// In pt, this message translates to:
  /// **'Email, senha e um nome de usuário público'**
  String get onlineSignUpHint;

  /// No description provided for @onlineAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta: {name}'**
  String onlineAccount(String name);

  /// No description provided for @onlineSignOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get onlineSignOut;

  /// No description provided for @onlineSinger.
  ///
  /// In pt, this message translates to:
  /// **'Cantor desta conta'**
  String get onlineSinger;

  /// No description provided for @onlineSingerHint.
  ///
  /// In pt, this message translates to:
  /// **'As notas dele que valem recorde podem ir para o placar mundial'**
  String get onlineSingerHint;

  /// No description provided for @onlineNobody.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum'**
  String get onlineNobody;

  /// No description provided for @onlineQueue.
  ///
  /// In pt, this message translates to:
  /// **'Fila de envio'**
  String get onlineQueue;

  /// No description provided for @onlineQueueHint.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =0{Nada esperando} =1{1 nota esperando envio} other{{n} notas esperando envio}}'**
  String onlineQueueHint(int n);

  /// No description provided for @onlineSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar agora'**
  String get onlineSend;

  /// No description provided for @onlineEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get onlineEmail;

  /// No description provided for @onlineEmailHint.
  ///
  /// In pt, this message translates to:
  /// **'Só para entrar e recuperar a senha; nunca aparece no placar'**
  String get onlineEmailHint;

  /// No description provided for @onlinePassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get onlinePassword;

  /// No description provided for @onlinePasswordHint.
  ///
  /// In pt, this message translates to:
  /// **'Pelo menos 8 caracteres'**
  String get onlinePasswordHint;

  /// No description provided for @onlineUsername.
  ///
  /// In pt, this message translates to:
  /// **'Nome de usuário'**
  String get onlineUsername;

  /// No description provided for @onlineUsernameRule.
  ///
  /// In pt, this message translates to:
  /// **'De 3 a 20 letras sem acento, números, _ . ou -; aparece no placar'**
  String get onlineUsernameRule;

  /// No description provided for @onlineCheckEmail.
  ///
  /// In pt, this message translates to:
  /// **'Conta criada. Abra o email de confirmação que chegou e depois entre aqui.'**
  String get onlineCheckEmail;

  /// No description provided for @onlineSignedIn.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou como {name}.'**
  String onlineSignedIn(String name);

  /// No description provided for @onlineOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com o placar. Tente mais tarde.'**
  String get onlineOffline;

  /// No description provided for @onlineWrongLogin.
  ///
  /// In pt, this message translates to:
  /// **'Email ou senha errados.'**
  String get onlineWrongLogin;

  /// No description provided for @onlineEmailNotConfirmed.
  ///
  /// In pt, this message translates to:
  /// **'Falta confirmar o email: abra a mensagem que chegou.'**
  String get onlineEmailNotConfirmed;

  /// No description provided for @onlineUsernameTaken.
  ///
  /// In pt, this message translates to:
  /// **'Esse nome de usuário já existe.'**
  String get onlineUsernameTaken;

  /// No description provided for @onlineWeakPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha fraca: use pelo menos 8 caracteres.'**
  String get onlineWeakPassword;

  /// No description provided for @onlineEmailTaken.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma conta com esse email.'**
  String get onlineEmailTaken;

  /// No description provided for @onlineBadEmail.
  ///
  /// In pt, this message translates to:
  /// **'Esse email não parece válido.'**
  String get onlineBadEmail;

  /// No description provided for @onlineTooMany.
  ///
  /// In pt, this message translates to:
  /// **'Tentativas demais. Espere alguns minutos.'**
  String get onlineTooMany;

  /// No description provided for @onlineOther.
  ///
  /// In pt, this message translates to:
  /// **'O placar não aceitou agora. Tente mais tarde.'**
  String get onlineOther;

  /// No description provided for @onlineAutoSend.
  ///
  /// In pt, this message translates to:
  /// **'Enviar todas as notas sozinho'**
  String get onlineAutoSend;

  /// No description provided for @onlineAutoSendHint.
  ///
  /// In pt, this message translates to:
  /// **'Desligado: só vão as sessões que você escolher, no resultado ou no Histórico. Ligado: toda nota nova que vale recorde vai sozinha, com a voz.'**
  String get onlineAutoSendHint;

  /// No description provided for @onlineSendThis.
  ///
  /// In pt, this message translates to:
  /// **'Enviar ao placar mundial'**
  String get onlineSendThis;

  /// No description provided for @keySendOnline.
  ///
  /// In pt, this message translates to:
  /// **'enviar ao placar mundial'**
  String get keySendOnline;

  /// No description provided for @uploadPending.
  ///
  /// In pt, this message translates to:
  /// **'Na fila do placar mundial: vai quando houver internet'**
  String get uploadPending;

  /// No description provided for @uploadSent.
  ///
  /// In pt, this message translates to:
  /// **'Enviada ao placar mundial'**
  String get uploadSent;

  /// No description provided for @uploadRefused.
  ///
  /// In pt, this message translates to:
  /// **'O placar mundial não aceitou esta nota'**
  String get uploadRefused;

  /// No description provided for @uploadNoAccount.
  ///
  /// In pt, this message translates to:
  /// **'Para mandar ao placar mundial, este usuário precisa entrar numa conta (tela \"Quem vai cantar?\", tecla E)'**
  String get uploadNoAccount;

  /// No description provided for @jumpedShort.
  ///
  /// In pt, this message translates to:
  /// **'Com pulos'**
  String get jumpedShort;

  /// No description provided for @whyIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Não vai ao placar: a música não foi até o fim'**
  String get whyIncomplete;

  /// No description provided for @whyOff.
  ///
  /// In pt, this message translates to:
  /// **'Não vai ao placar: foi guardada fora dele, ou é do convidado'**
  String get whyOff;

  /// No description provided for @whyOld.
  ///
  /// In pt, this message translates to:
  /// **'Não vai ao placar: a nota é de um cálculo antigo'**
  String get whyOld;

  /// No description provided for @whyPractice.
  ///
  /// In pt, this message translates to:
  /// **'Não vai ao placar mundial: menos de 80% da música foi cantada'**
  String get whyPractice;

  /// No description provided for @whyJumped.
  ///
  /// In pt, this message translates to:
  /// **'Não vai ao placar mundial: um pulo passou por cima de notas, para a frente ou para trás'**
  String get whyJumped;

  /// No description provided for @uploadNotEligible.
  ///
  /// In pt, this message translates to:
  /// **'Só vão ao placar mundial notas completas, sem pulos e que não são treino'**
  String get uploadNotEligible;

  /// No description provided for @showPassword.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar a senha'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In pt, this message translates to:
  /// **'Esconder a senha'**
  String get hidePassword;

  /// No description provided for @uploadNoSummary.
  ///
  /// In pt, this message translates to:
  /// **'Esta sessão é de antes da versão 0.11 e não tem o resumo nota por nota que o placar mundial confere: não dá para enviá-la'**
  String get uploadNoSummary;

  /// No description provided for @tabOnline.
  ///
  /// In pt, this message translates to:
  /// **'Mundial'**
  String get tabOnline;

  /// No description provided for @tabLocal.
  ///
  /// In pt, this message translates to:
  /// **'Local'**
  String get tabLocal;

  /// No description provided for @keyLocal.
  ///
  /// In pt, this message translates to:
  /// **'local'**
  String get keyLocal;

  /// No description provided for @keyOnline.
  ///
  /// In pt, this message translates to:
  /// **'mundial'**
  String get keyOnline;

  /// No description provided for @keyFilter.
  ///
  /// In pt, this message translates to:
  /// **'filtro'**
  String get keyFilter;

  /// No description provided for @boardAll.
  ///
  /// In pt, this message translates to:
  /// **'Todas'**
  String get boardAll;

  /// No description provided for @boardMine.
  ///
  /// In pt, this message translates to:
  /// **'Só as que tenho'**
  String get boardMine;

  /// No description provided for @boardEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há notas no placar mundial'**
  String get boardEmpty;

  /// No description provided for @boardEmptyDetail.
  ///
  /// In pt, this message translates to:
  /// **'Cante uma música inteira e envie a nota para ela aparecer aqui.'**
  String get boardEmptyDetail;

  /// No description provided for @boardMineEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma das suas músicas está no placar mundial'**
  String get boardMineEmpty;

  /// No description provided for @boardSingers.
  ///
  /// In pt, this message translates to:
  /// **'{n, plural, =1{1 pessoa} other{{n} pessoas}}'**
  String boardSingers(int n);

  /// No description provided for @keyOnlineSong.
  ///
  /// In pt, this message translates to:
  /// **'ver no placar mundial'**
  String get keyOnlineSong;

  /// No description provided for @boardNoSong.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém enviou nota desta música ao placar mundial ainda'**
  String get boardNoSong;

  /// No description provided for @boardLoading.
  ///
  /// In pt, this message translates to:
  /// **'Buscando o placar mundial…'**
  String get boardLoading;

  /// No description provided for @errNameTaken.
  ///
  /// In pt, this message translates to:
  /// **'Esse nome já está em uso'**
  String get errNameTaken;

  /// No description provided for @errNameTakenDo.
  ///
  /// In pt, this message translates to:
  /// **'Outro usuário deste PC já se chama assim. Troque o nome dele antes (clique direito > Renomear).'**
  String get errNameTakenDo;

  /// No description provided for @linkAsk.
  ///
  /// In pt, this message translates to:
  /// **'Ligar {user} à conta {account}?'**
  String linkAsk(String user, String account);

  /// No description provided for @linkAskDetail.
  ///
  /// In pt, this message translates to:
  /// **'As notas de {user} neste PC passam a ser da conta {account}, e o nome vira {account}. Nada do histórico se perde.'**
  String linkAskDetail(String user, String account);

  /// No description provided for @link.
  ///
  /// In pt, this message translates to:
  /// **'Ligar'**
  String get link;

  /// No description provided for @userSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar numa conta'**
  String get userSignIn;

  /// No description provided for @userSignInAgain.
  ///
  /// In pt, this message translates to:
  /// **'Entrar de novo na conta'**
  String get userSignInAgain;

  /// No description provided for @rename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear'**
  String get rename;

  /// No description provided for @keySignIn.
  ///
  /// In pt, this message translates to:
  /// **'entrar com conta'**
  String get keySignIn;

  /// No description provided for @keySignUp.
  ///
  /// In pt, this message translates to:
  /// **'criar conta'**
  String get keySignUp;

  /// No description provided for @keyUserMenu.
  ///
  /// In pt, this message translates to:
  /// **'opções do usuário'**
  String get keyUserMenu;

  /// No description provided for @signInWithAccount.
  ///
  /// In pt, this message translates to:
  /// **'Entrar com uma conta'**
  String get signInWithAccount;

  /// No description provided for @userOnline.
  ///
  /// In pt, this message translates to:
  /// **'Conectado ao placar mundial'**
  String get userOnline;

  /// No description provided for @onlineNoLogin.
  ///
  /// In pt, this message translates to:
  /// **'Sem login neste PC: as notas esperam na fila'**
  String get onlineNoLogin;

  /// No description provided for @youtubeAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta do YouTube'**
  String get youtubeAccount;

  /// No description provided for @youtubeAccountHint.
  ///
  /// In pt, this message translates to:
  /// **'Para vídeos com restrição de idade. O yt-dlp usa o login do navegador só na hora de baixar; o programa não guarda nem envia nada.'**
  String get youtubeAccountHint;

  /// No description provided for @youtubeChromiumHint.
  ///
  /// In pt, this message translates to:
  /// **'No Windows, Chrome, Edge e parecidos costumam bloquear a leitura. Se falhar, use o Firefox ou um arquivo de cookies.'**
  String get youtubeChromiumHint;

  /// No description provided for @youtubeAccountOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligada'**
  String get youtubeAccountOff;

  /// No description provided for @youtubeAccountFile.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo de cookies'**
  String get youtubeAccountFile;

  /// No description provided for @cookiesFile.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo de cookies'**
  String get cookiesFile;

  /// No description provided for @cookiesFileHint.
  ///
  /// In pt, this message translates to:
  /// **'cookies.txt exportado do navegador por uma extensão (formato Netscape). Nenhum arquivo escolhido.'**
  String get cookiesFileHint;

  /// No description provided for @youtubeWarnTitle.
  ///
  /// In pt, this message translates to:
  /// **'Usar sua conta do YouTube?'**
  String get youtubeWarnTitle;

  /// No description provided for @youtubeWarnText.
  ///
  /// In pt, this message translates to:
  /// **'Para baixar vídeos com restrição de idade, o yt-dlp vai ler os cookies do YouTube do navegador escolhido (ou do arquivo) a cada música baixada, e entrar como você. Você precisa estar logado no YouTube nesse navegador, numa conta de maior de idade.\n\nO Kara-o-que não guarda, não mostra e não envia esses cookies: eles só passam para o yt-dlp, no seu computador. Mesmo assim, eles dão acesso à sua conta: não compartilhe o arquivo de cookies.\n\nO Google não gosta de downloads automáticos e, em casos raros, pode pedir verificação ou limitar a conta. Se preferir, use uma conta secundária.'**
  String get youtubeWarnText;

  /// No description provided for @useAccount.
  ///
  /// In pt, this message translates to:
  /// **'Usar minha conta'**
  String get useAccount;

  /// No description provided for @errAgeRestricted.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo com restrição de idade'**
  String get errAgeRestricted;

  /// No description provided for @errAgeRestrictedDo.
  ///
  /// In pt, this message translates to:
  /// **'O YouTube só libera este vídeo para contas de maior de idade. Ligue “Conta do YouTube” em {where} e tente de novo.'**
  String errAgeRestrictedDo(String where);

  /// No description provided for @errAgeAccount.
  ///
  /// In pt, this message translates to:
  /// **'O YouTube não liberou nem com a sua conta'**
  String get errAgeAccount;

  /// No description provided for @errAgeAccountDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira se você está logado no YouTube nesse navegador, numa conta de maior de idade, e tente de novo. ({detail})'**
  String errAgeAccountDo(String detail);

  /// No description provided for @errCookies.
  ///
  /// In pt, this message translates to:
  /// **'Não consegui ler sua conta do YouTube'**
  String get errCookies;

  /// No description provided for @errCookiesDo.
  ///
  /// In pt, this message translates to:
  /// **'Feche o navegador e tente de novo. Chrome e Edge no Windows costumam bloquear: use o Firefox ou um arquivo de cookies em {where}. ({detail})'**
  String errCookiesDo(String where, String detail);

  /// No description provided for @createScale.
  ///
  /// In pt, this message translates to:
  /// **'Criar escala'**
  String get createScale;

  /// No description provided for @keyCreateScale.
  ///
  /// In pt, this message translates to:
  /// **'criar escala'**
  String get keyCreateScale;

  /// No description provided for @scaleScreen.
  ///
  /// In pt, this message translates to:
  /// **'Escala de treino'**
  String get scaleScreen;

  /// No description provided for @scaleIntro.
  ///
  /// In pt, this message translates to:
  /// **'O programa toca a escala com um piano e ela entra na lista de músicas. As notas valem nos placares, como as de qualquer música.'**
  String get scaleIntro;

  /// No description provided for @scaleKind.
  ///
  /// In pt, this message translates to:
  /// **'Escala'**
  String get scaleKind;

  /// No description provided for @scaleMajor.
  ///
  /// In pt, this message translates to:
  /// **'Maior'**
  String get scaleMajor;

  /// No description provided for @scaleNaturalMinor.
  ///
  /// In pt, this message translates to:
  /// **'Menor natural'**
  String get scaleNaturalMinor;

  /// No description provided for @scaleHarmonicMinor.
  ///
  /// In pt, this message translates to:
  /// **'Menor harmônica'**
  String get scaleHarmonicMinor;

  /// No description provided for @scaleMelodicMinor.
  ///
  /// In pt, this message translates to:
  /// **'Menor melódica'**
  String get scaleMelodicMinor;

  /// No description provided for @scaleMelodicHint.
  ///
  /// In pt, this message translates to:
  /// **'Sobe com a 6ª e a 7ª maiores e desce como a menor natural'**
  String get scaleMelodicHint;

  /// No description provided for @scaleMajorPentatonic.
  ///
  /// In pt, this message translates to:
  /// **'Pentatônica maior'**
  String get scaleMajorPentatonic;

  /// No description provided for @scaleMinorPentatonic.
  ///
  /// In pt, this message translates to:
  /// **'Pentatônica menor'**
  String get scaleMinorPentatonic;

  /// No description provided for @scaleChromatic.
  ///
  /// In pt, this message translates to:
  /// **'Cromática'**
  String get scaleChromatic;

  /// No description provided for @scaleDorian.
  ///
  /// In pt, this message translates to:
  /// **'Modo dórico'**
  String get scaleDorian;

  /// No description provided for @scalePhrygian.
  ///
  /// In pt, this message translates to:
  /// **'Modo frígio'**
  String get scalePhrygian;

  /// No description provided for @scaleLydian.
  ///
  /// In pt, this message translates to:
  /// **'Modo lídio'**
  String get scaleLydian;

  /// No description provided for @scaleMixolydian.
  ///
  /// In pt, this message translates to:
  /// **'Modo mixolídio'**
  String get scaleMixolydian;

  /// No description provided for @scaleLocrian.
  ///
  /// In pt, this message translates to:
  /// **'Modo lócrio'**
  String get scaleLocrian;

  /// No description provided for @scaleTonic.
  ///
  /// In pt, this message translates to:
  /// **'Tom'**
  String get scaleTonic;

  /// No description provided for @scaleTonicHint.
  ///
  /// In pt, this message translates to:
  /// **'A nota em que a escala começa e termina'**
  String get scaleTonicHint;

  /// No description provided for @scaleOctave.
  ///
  /// In pt, this message translates to:
  /// **'Oitava'**
  String get scaleOctave;

  /// No description provided for @scaleOctaveHint.
  ///
  /// In pt, this message translates to:
  /// **'A 4 é a do dó central do piano. Vozes graves costumam ir bem na 2 e na 3; agudas, na 3 e na 4'**
  String get scaleOctaveHint;

  /// No description provided for @scaleSpan.
  ///
  /// In pt, this message translates to:
  /// **'Extensão'**
  String get scaleSpan;

  /// No description provided for @scaleSpanOne.
  ///
  /// In pt, this message translates to:
  /// **'1 oitava'**
  String get scaleSpanOne;

  /// No description provided for @scaleSpanTwo.
  ///
  /// In pt, this message translates to:
  /// **'2 oitavas'**
  String get scaleSpanTwo;

  /// No description provided for @scaleDirection.
  ///
  /// In pt, this message translates to:
  /// **'Sentido'**
  String get scaleDirection;

  /// No description provided for @scaleUp.
  ///
  /// In pt, this message translates to:
  /// **'Sobe'**
  String get scaleUp;

  /// No description provided for @scaleDown.
  ///
  /// In pt, this message translates to:
  /// **'Desce'**
  String get scaleDown;

  /// No description provided for @scaleUpDown.
  ///
  /// In pt, this message translates to:
  /// **'Sobe e desce'**
  String get scaleUpDown;

  /// No description provided for @scaleNoteLength.
  ///
  /// In pt, this message translates to:
  /// **'Duração de cada nota'**
  String get scaleNoteLength;

  /// No description provided for @scaleGap.
  ///
  /// In pt, this message translates to:
  /// **'Espaço entre as notas'**
  String get scaleGap;

  /// No description provided for @scaleGapHint.
  ///
  /// In pt, this message translates to:
  /// **'Silêncio para respirar ou se preparar para a próxima nota'**
  String get scaleGapHint;

  /// No description provided for @scaleRepeats.
  ///
  /// In pt, this message translates to:
  /// **'Repetições'**
  String get scaleRepeats;

  /// No description provided for @scaleSeconds.
  ///
  /// In pt, this message translates to:
  /// **'{s} s'**
  String scaleSeconds(String s);

  /// No description provided for @scaleNotes.
  ///
  /// In pt, this message translates to:
  /// **'Notas'**
  String get scaleNotes;

  /// No description provided for @scaleTotal.
  ///
  /// In pt, this message translates to:
  /// **'Duração total: {time}'**
  String scaleTotal(String time);

  /// No description provided for @scaleCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar e abrir'**
  String get scaleCreate;

  /// No description provided for @scaleCreating.
  ///
  /// In pt, this message translates to:
  /// **'Criando a escala...'**
  String get scaleCreating;

  /// No description provided for @scaleCreated.
  ///
  /// In pt, this message translates to:
  /// **'Escala criada, já está em Músicas'**
  String get scaleCreated;

  /// No description provided for @scaleExisted.
  ///
  /// In pt, this message translates to:
  /// **'Essa escala já existia: é ela que vai abrir'**
  String get scaleExisted;

  /// No description provided for @scaleFolder.
  ///
  /// In pt, this message translates to:
  /// **'Escalas de treino'**
  String get scaleFolder;

  /// No description provided for @scaleNoteNames.
  ///
  /// In pt, this message translates to:
  /// **'Dó,Dó#,Ré,Ré#,Mi,Fá,Fá#,Sol,Sol#,Lá,Lá#,Si'**
  String get scaleNoteNames;

  /// No description provided for @stateExercise.
  ///
  /// In pt, this message translates to:
  /// **'Escala de treino'**
  String get stateExercise;

  /// No description provided for @filterExercises.
  ///
  /// In pt, this message translates to:
  /// **'Escalas'**
  String get filterExercises;

  /// No description provided for @scaleTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escala {note} {scale}'**
  String scaleTitle(String note, String scale);

  /// No description provided for @scaleSound.
  ///
  /// In pt, this message translates to:
  /// **'Som'**
  String get scaleSound;

  /// No description provided for @scaleSoundPiano.
  ///
  /// In pt, this message translates to:
  /// **'Piano'**
  String get scaleSoundPiano;

  /// No description provided for @scaleSoundSynth.
  ///
  /// In pt, this message translates to:
  /// **'Sintetizado'**
  String get scaleSoundSynth;

  /// No description provided for @scaleSoundPianoHint.
  ///
  /// In pt, this message translates to:
  /// **'Piano de cauda gravado (Salamander Grand Piano, de Alexander Holm, licença CC-BY 3.0)'**
  String get scaleSoundPianoHint;

  /// No description provided for @usdbSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar no USDB'**
  String get usdbSearch;

  /// No description provided for @usdbIntro.
  ///
  /// In pt, this message translates to:
  /// **'Entre com sua conta do USDB para buscar músicas e baixar o .txt direto para a pasta de entrada.'**
  String get usdbIntro;

  /// No description provided for @usdbUser.
  ///
  /// In pt, this message translates to:
  /// **'Usuário do USDB'**
  String get usdbUser;

  /// No description provided for @usdbPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha'**
  String get usdbPassword;

  /// No description provided for @usdbRemember.
  ///
  /// In pt, this message translates to:
  /// **'Lembrar neste PC'**
  String get usdbRemember;

  /// No description provided for @usdbRememberHint.
  ///
  /// In pt, this message translates to:
  /// **'A senha fica no Gerenciador de Credenciais do Windows.'**
  String get usdbRememberHint;

  /// No description provided for @usdbSignIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrar'**
  String get usdbSignIn;

  /// No description provided for @usdbSignOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get usdbSignOut;

  /// No description provided for @usdbForget.
  ///
  /// In pt, this message translates to:
  /// **'Sair e esquecer a senha'**
  String get usdbForget;

  /// No description provided for @usdbSignedIn.
  ///
  /// In pt, this message translates to:
  /// **'Conectado como {name}'**
  String usdbSignedIn(String name);

  /// No description provided for @usdbCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar conta no USDB'**
  String get usdbCreate;

  /// No description provided for @usdbOpenRegister.
  ///
  /// In pt, this message translates to:
  /// **'Cadastrar pelo site'**
  String get usdbOpenRegister;

  /// No description provided for @usdbArtist.
  ///
  /// In pt, this message translates to:
  /// **'Artista'**
  String get usdbArtist;

  /// No description provided for @usdbTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get usdbTitle;

  /// No description provided for @usdbFind.
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get usdbFind;

  /// No description provided for @usdbSearching.
  ///
  /// In pt, this message translates to:
  /// **'Buscando no USDB...'**
  String get usdbSearching;

  /// No description provided for @usdbNoResults.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma música encontrada.'**
  String get usdbNoResults;

  /// No description provided for @usdbResults.
  ///
  /// In pt, this message translates to:
  /// **'{count} músicas encontradas'**
  String usdbResults(String count);

  /// No description provided for @usdbDownload.
  ///
  /// In pt, this message translates to:
  /// **'Baixar'**
  String get usdbDownload;

  /// No description provided for @usdbDownloaded.
  ///
  /// In pt, this message translates to:
  /// **'Salvo na pasta de entrada: {file}'**
  String usdbDownloaded(String file);

  /// No description provided for @usdbDownloadedMark.
  ///
  /// In pt, this message translates to:
  /// **'baixada'**
  String get usdbDownloadedMark;

  /// No description provided for @usdbHave.
  ///
  /// In pt, this message translates to:
  /// **'já baixada'**
  String get usdbHave;

  /// No description provided for @usdbSameName.
  ///
  /// In pt, this message translates to:
  /// **'Mesmo nome nas suas músicas'**
  String get usdbSameName;

  /// No description provided for @usdbSameNameTip.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem uma música com este artista e título, mas não dá para saber se é esta mesma versão do USDB. Se for outra, o download avisa que a pasta já existe.'**
  String get usdbSameNameTip;

  /// No description provided for @usdbDemo.
  ///
  /// In pt, this message translates to:
  /// **'Modo de demonstração: um USDB de mentira, nada sai deste PC.'**
  String get usdbDemo;

  /// No description provided for @usdbLicenseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Termo de licença do USDB'**
  String get usdbLicenseTitle;

  /// No description provided for @usdbLicenseText.
  ///
  /// In pt, this message translates to:
  /// **'Ao criar a conta, você aceita o termo de licença do USDB: o site guarda e confere os seus dados, e oferece só os arquivos .txt (nunca áudio nem vídeo). Leia o termo completo no site antes de aceitar.'**
  String get usdbLicenseText;

  /// No description provided for @usdbLicenseRead.
  ///
  /// In pt, this message translates to:
  /// **'Ler o termo no site'**
  String get usdbLicenseRead;

  /// No description provided for @usdbAccept.
  ///
  /// In pt, this message translates to:
  /// **'Aceito'**
  String get usdbAccept;

  /// No description provided for @usdbAcceptWait.
  ///
  /// In pt, this message translates to:
  /// **'Aceito ({seconds})'**
  String usdbAcceptWait(String seconds);

  /// No description provided for @usdbEmail.
  ///
  /// In pt, this message translates to:
  /// **'E-mail'**
  String get usdbEmail;

  /// No description provided for @usdbRepeat.
  ///
  /// In pt, this message translates to:
  /// **'Repetir a senha'**
  String get usdbRepeat;

  /// No description provided for @usdbPasswordsDiffer.
  ///
  /// In pt, this message translates to:
  /// **'As senhas não são iguais.'**
  String get usdbPasswordsDiffer;

  /// No description provided for @usdbCheckMail.
  ///
  /// In pt, this message translates to:
  /// **'Conta criada. Se o USDB mandar um e-mail, confirme e depois entre aqui.'**
  String get usdbCheckMail;

  /// No description provided for @usdbAccountCreated.
  ///
  /// In pt, this message translates to:
  /// **'Conta criada e conectada.'**
  String get usdbAccountCreated;

  /// No description provided for @usdbSigningIn.
  ///
  /// In pt, this message translates to:
  /// **'Entrando no USDB...'**
  String get usdbSigningIn;

  /// No description provided for @usdbFillSearch.
  ///
  /// In pt, this message translates to:
  /// **'Preencha pelo menos um campo da busca.'**
  String get usdbFillSearch;

  /// No description provided for @errUsdbOff.
  ///
  /// In pt, this message translates to:
  /// **'A busca no USDB está desligada'**
  String get errUsdbOff;

  /// No description provided for @errUsdbOffDo.
  ///
  /// In pt, this message translates to:
  /// **'Ela foi desligada no config.json (\"usdb\": \"enabled\").'**
  String get errUsdbOffDo;

  /// No description provided for @errUsdbLogin.
  ///
  /// In pt, this message translates to:
  /// **'Usuário ou senha do USDB errados'**
  String get errUsdbLogin;

  /// No description provided for @errUsdbLoginDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira o que digitou. A conta é a do site do USDB, não a do placar mundial.'**
  String get errUsdbLoginDo;

  /// No description provided for @errUsdbRegister.
  ///
  /// In pt, this message translates to:
  /// **'O USDB não aceitou o cadastro'**
  String get errUsdbRegister;

  /// No description provided for @errUsdbRegisterDo.
  ///
  /// In pt, this message translates to:
  /// **'O nome pode estar em uso ou o e-mail pode ser inválido. Tente outro nome, ou cadastre pelo site.'**
  String get errUsdbRegisterDo;

  /// No description provided for @errUsdbSession.
  ///
  /// In pt, this message translates to:
  /// **'A sessão do USDB caiu'**
  String get errUsdbSession;

  /// No description provided for @errUsdbSessionDo.
  ///
  /// In pt, this message translates to:
  /// **'Entre de novo na sua conta do USDB.'**
  String get errUsdbSessionDo;

  /// No description provided for @errUsdbSite.
  ///
  /// In pt, this message translates to:
  /// **'O site do USDB mudou'**
  String get errUsdbSite;

  /// No description provided for @errUsdbSiteDo.
  ///
  /// In pt, this message translates to:
  /// **'O programa não entendeu a página do site e precisa de uma atualização. A página ficou guardada na pasta de dados (usdb-paginas).'**
  String get errUsdbSiteDo;

  /// No description provided for @errUsdbBusy.
  ///
  /// In pt, this message translates to:
  /// **'O USDB pediu para esperar'**
  String get errUsdbBusy;

  /// No description provided for @errUsdbBusyDo.
  ///
  /// In pt, this message translates to:
  /// **'Foram pedidos demais. Espere alguns minutos e tente de novo.'**
  String get errUsdbBusyDo;

  /// No description provided for @errUsdbOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem resposta do USDB'**
  String get errUsdbOffline;

  /// No description provided for @errUsdbOfflineDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira a internet ou tente mais tarde. ({detail})'**
  String errUsdbOfflineDo(String detail);

  /// No description provided for @usdbPrepareNow.
  ///
  /// In pt, this message translates to:
  /// **'Preparar agora'**
  String get usdbPrepareNow;

  /// No description provided for @usdbAutoPrepare.
  ///
  /// In pt, this message translates to:
  /// **'Preparar músicas novas automaticamente'**
  String get usdbAutoPrepare;

  /// No description provided for @usdbAutoPrepareHint.
  ///
  /// In pt, this message translates to:
  /// **'Vale para as baixadas do USDB e para os .txt postos na pasta \"Para baixar\": o programa baixa o áudio do YouTube, separa a voz e põe a música na lista, uma de cada vez. Música que falhou não é tentada de novo sozinha.'**
  String get usdbAutoPrepareHint;

  /// No description provided for @usdbSingReady.
  ///
  /// In pt, this message translates to:
  /// **'Pronta para cantar'**
  String get usdbSingReady;

  /// No description provided for @usdbSingReadyTell.
  ///
  /// In pt, this message translates to:
  /// **'{title} está pronta para cantar, em Músicas.'**
  String usdbSingReadyTell(String title);

  /// No description provided for @usdbQueueTitle.
  ///
  /// In pt, this message translates to:
  /// **'Fila de músicas novas'**
  String get usdbQueueTitle;

  /// No description provided for @usdbQueueContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get usdbQueueContinue;

  /// No description provided for @usdbQueueShow.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar a fila'**
  String get usdbQueueShow;

  /// No description provided for @usdbQueueHide.
  ///
  /// In pt, this message translates to:
  /// **'Recolher a fila'**
  String get usdbQueueHide;

  /// No description provided for @usdbQueueReady.
  ///
  /// In pt, this message translates to:
  /// **'{ready} de {total} prontas'**
  String usdbQueueReady(String ready, String total);

  /// No description provided for @usdbQueueFailed.
  ///
  /// In pt, this message translates to:
  /// **'{count} com problema'**
  String usdbQueueFailed(String count);

  /// No description provided for @usdbQueueClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar a lista'**
  String get usdbQueueClear;

  /// No description provided for @usdbQueuePaused.
  ///
  /// In pt, this message translates to:
  /// **'Fila parada.'**
  String get usdbQueuePaused;

  /// No description provided for @usdbQueued.
  ///
  /// In pt, this message translates to:
  /// **'Na fila'**
  String get usdbQueued;

  /// No description provided for @usdbTxtDownloading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando o .txt'**
  String get usdbTxtDownloading;

  /// No description provided for @usdbDownloadedOnly.
  ///
  /// In pt, this message translates to:
  /// **'Baixada (falta preparar)'**
  String get usdbDownloadedOnly;

  /// No description provided for @usdbQueueMore.
  ///
  /// In pt, this message translates to:
  /// **'+{count} na fila'**
  String usdbQueueMore(String count);

  /// No description provided for @usdbSiteWait.
  ///
  /// In pt, this message translates to:
  /// **'Aguardando o site ({seconds} s)'**
  String usdbSiteWait(String seconds);

  /// No description provided for @autoManyTitle.
  ///
  /// In pt, this message translates to:
  /// **'{count} músicas esperando na pasta de entrada'**
  String autoManyTitle(String count);

  /// No description provided for @autoManyText.
  ///
  /// In pt, this message translates to:
  /// **'Preparar todas agora leva um bom tempo (áudio do YouTube e separação da voz de cada uma). Se preferir, deixe para depois e use o botão Preparar quando quiser.'**
  String get autoManyText;

  /// No description provided for @autoManyYes.
  ///
  /// In pt, this message translates to:
  /// **'Preparar todas'**
  String get autoManyYes;

  /// No description provided for @usdbWaitHint.
  ///
  /// In pt, this message translates to:
  /// **'O USDB pede essa espera antes de cada download. Ela pode ser reduzida enviando algumas músicas suas ao banco de dados do site:'**
  String get usdbWaitHint;

  /// No description provided for @prepDownloaded.
  ///
  /// In pt, this message translates to:
  /// **'Áudio baixado, aguardando a separação'**
  String get prepDownloaded;

  /// No description provided for @youtubeParallel.
  ///
  /// In pt, this message translates to:
  /// **'Downloads do YouTube ao mesmo tempo'**
  String get youtubeParallel;

  /// No description provided for @youtubeParallelHint.
  ///
  /// In pt, this message translates to:
  /// **'Enquanto a voz de uma música é separada (sempre uma por vez), os áudios das próximas já vão baixando.'**
  String get youtubeParallelHint;

  /// No description provided for @addStep2Usdb.
  ///
  /// In pt, this message translates to:
  /// **'As músicas baixadas pelo \"Buscar no USDB\" já vão sozinhas para esta pasta.'**
  String get addStep2Usdb;

  /// No description provided for @addStep3AutoOn.
  ///
  /// In pt, this message translates to:
  /// **'Novas músicas são preparadas sozinhas. Para desligar, vá em Configurações > Músicas e separação.'**
  String get addStep3AutoOn;

  /// No description provided for @addStep3AutoOff.
  ///
  /// In pt, this message translates to:
  /// **'O preparo automático está desligado. Para ligar, vá em Configurações > Músicas e separação.'**
  String get addStep3AutoOff;

  /// No description provided for @usdbMoreOptions.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções de busca'**
  String get usdbMoreOptions;

  /// No description provided for @usdbFewerOptions.
  ///
  /// In pt, this message translates to:
  /// **'Menos opções'**
  String get usdbFewerOptions;

  /// No description provided for @usdbEdition.
  ///
  /// In pt, this message translates to:
  /// **'Edição'**
  String get usdbEdition;

  /// No description provided for @usdbLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get usdbLanguage;

  /// No description provided for @usdbGenre.
  ///
  /// In pt, this message translates to:
  /// **'Gênero'**
  String get usdbGenre;

  /// No description provided for @usdbYear.
  ///
  /// In pt, this message translates to:
  /// **'Ano'**
  String get usdbYear;

  /// No description provided for @usdbCreator.
  ///
  /// In pt, this message translates to:
  /// **'Criador'**
  String get usdbCreator;

  /// No description provided for @usdbSortBy.
  ///
  /// In pt, this message translates to:
  /// **'Ordenar por'**
  String get usdbSortBy;

  /// No description provided for @usdbOrderDefault.
  ///
  /// In pt, this message translates to:
  /// **'Padrão do site'**
  String get usdbOrderDefault;

  /// No description provided for @usdbOrderDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get usdbOrderDate;

  /// No description provided for @usdbOrderGolden.
  ///
  /// In pt, this message translates to:
  /// **'Notas douradas'**
  String get usdbOrderGolden;

  /// No description provided for @usdbOrderRating.
  ///
  /// In pt, this message translates to:
  /// **'Avaliação'**
  String get usdbOrderRating;

  /// No description provided for @usdbOrderViews.
  ///
  /// In pt, this message translates to:
  /// **'Visualizações'**
  String get usdbOrderViews;

  /// No description provided for @usdbOrderLastChange.
  ///
  /// In pt, this message translates to:
  /// **'Última alteração'**
  String get usdbOrderLastChange;

  /// No description provided for @usdbAscending.
  ///
  /// In pt, this message translates to:
  /// **'Crescente'**
  String get usdbAscending;

  /// No description provided for @usdbDescending.
  ///
  /// In pt, this message translates to:
  /// **'Decrescente'**
  String get usdbDescending;

  /// No description provided for @usdbPerPage.
  ///
  /// In pt, this message translates to:
  /// **'Por página'**
  String get usdbPerPage;

  /// No description provided for @usdbOnlyGolden.
  ///
  /// In pt, this message translates to:
  /// **'Só com notas douradas'**
  String get usdbOnlyGolden;

  /// No description provided for @usdbOnlyChecked.
  ///
  /// In pt, this message translates to:
  /// **'Só músicas conferidas [SC]'**
  String get usdbOnlyChecked;

  /// No description provided for @usdbPrevPage.
  ///
  /// In pt, this message translates to:
  /// **'Anterior'**
  String get usdbPrevPage;

  /// No description provided for @usdbNextPage.
  ///
  /// In pt, this message translates to:
  /// **'Próxima'**
  String get usdbNextPage;

  /// No description provided for @usdbPage.
  ///
  /// In pt, this message translates to:
  /// **'Página {n}'**
  String usdbPage(String n);

  /// No description provided for @usdbSavedPassword.
  ///
  /// In pt, this message translates to:
  /// **'Senha guardada no Gerenciador de Credenciais do Windows.'**
  String get usdbSavedPassword;

  /// No description provided for @usdbForgetSaved.
  ///
  /// In pt, this message translates to:
  /// **'Esquecer senha guardada'**
  String get usdbForgetSaved;

  /// No description provided for @usdbSavedNoReveal.
  ///
  /// In pt, this message translates to:
  /// **'A senha guardada não é mostrada. Apague e digite para trocar.'**
  String get usdbSavedNoReveal;

  /// No description provided for @keyHear.
  ///
  /// In pt, this message translates to:
  /// **'ouvir a sessão'**
  String get keyHear;

  /// No description provided for @shareAsk.
  ///
  /// In pt, this message translates to:
  /// **'Enviar esta sessão ao placar mundial?'**
  String get shareAsk;

  /// No description provided for @shareDetail.
  ///
  /// In pt, this message translates to:
  /// **'A nota vai junto com a sua voz gravada e a curva do que você cantou. Quem tiver uma conta poderá ouvir. A música não é enviada. Sem a voz, a nota não vai. Fica no placar só a sua melhor sessão em cada música, e você pode tirá-la quando quiser, em Placar > Mundial; quem já ouviu pode ter ficado com uma cópia.'**
  String get shareDetail;

  /// No description provided for @shareWorking.
  ///
  /// In pt, this message translates to:
  /// **'Enviando a nota e a voz…'**
  String get shareWorking;

  /// No description provided for @shareNotBest.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem no placar mundial uma nota igual ou melhor nesta música'**
  String get shareNotBest;

  /// No description provided for @shareBetter.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem {points} pontos nesta música no placar mundial. Só entra uma nota maior.'**
  String shareBetter(Object points);

  /// No description provided for @shareFull.
  ///
  /// In pt, this message translates to:
  /// **'Acabou o espaço do placar mundial. A sessão fica na fila e tenta de novo depois.'**
  String get shareFull;

  /// No description provided for @hearThis.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir esta sessão'**
  String get hearThis;

  /// No description provided for @hearNoLogin.
  ///
  /// In pt, this message translates to:
  /// **'Entre numa conta para usar isto (Configurações > Usuários)'**
  String get hearNoLogin;

  /// No description provided for @hearGone.
  ///
  /// In pt, this message translates to:
  /// **'Quem cantou não deixa mais ouvir esta sessão'**
  String get hearGone;

  /// No description provided for @hearNone.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém deixou ouvir uma sessão desta música ainda'**
  String get hearNone;

  /// No description provided for @hearWho.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir quem?'**
  String get hearWho;

  /// No description provided for @hearLoading.
  ///
  /// In pt, this message translates to:
  /// **'Baixando a sessão…'**
  String get hearLoading;

  /// No description provided for @hearScale.
  ///
  /// In pt, this message translates to:
  /// **'Criando esta escala nas suas músicas…'**
  String get hearScale;

  /// No description provided for @hearMissing.
  ///
  /// In pt, this message translates to:
  /// **'Você não tem esta música'**
  String get hearMissing;

  /// No description provided for @hearMissingDownload.
  ///
  /// In pt, this message translates to:
  /// **'O programa pode baixá-la do USDB e do YouTube e separar a voz agora. A sessão abre sozinha no fim. Ou ouça já só a voz, com a curva.'**
  String get hearMissingDownload;

  /// No description provided for @hearMissingUnknown.
  ///
  /// In pt, this message translates to:
  /// **'O programa não sabe de onde baixar esta música: a sessão não diz qual versão do USDB foi cantada, e ninguém compartilhou as notas e a letra. Você pode ouvir só a voz, com a curva.'**
  String get hearMissingUnknown;

  /// No description provided for @hearDownload.
  ///
  /// In pt, this message translates to:
  /// **'Baixar a música'**
  String get hearDownload;

  /// No description provided for @hearOnlyVoice.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir só a voz'**
  String get hearOnlyVoice;

  /// No description provided for @fetchTitle.
  ///
  /// In pt, this message translates to:
  /// **'Preparando a música'**
  String get fetchTitle;

  /// No description provided for @fetchHint.
  ///
  /// In pt, this message translates to:
  /// **'A sessão abre sozinha quando a música ficar pronta. Se você fechar, ela continua sendo preparada e vai para Músicas.'**
  String get fetchHint;

  /// No description provided for @fetchOther.
  ///
  /// In pt, this message translates to:
  /// **'A música que está neste computador não é a mesma versão que a pessoa cantou, ou está sem o áudio. Você pode ouvir só a voz.'**
  String get fetchOther;

  /// No description provided for @fetchLogin.
  ///
  /// In pt, this message translates to:
  /// **'Entre no USDB para baixar a música'**
  String get fetchLogin;

  /// No description provided for @fetchLoginHint.
  ///
  /// In pt, this message translates to:
  /// **'A música é baixada com a sua conta do USDB. A senha fica guardada no cofre do Windows.'**
  String get fetchLoginHint;

  /// No description provided for @hearVoiceOnly.
  ///
  /// In pt, this message translates to:
  /// **'Só a voz: a música não está neste computador'**
  String get hearVoiceOnly;

  /// No description provided for @keyWithdraw.
  ///
  /// In pt, this message translates to:
  /// **'tirar do placar mundial'**
  String get keyWithdraw;

  /// No description provided for @txtHead.
  ///
  /// In pt, this message translates to:
  /// **'Notas e letra'**
  String get txtHead;

  /// No description provided for @txtAsk.
  ///
  /// In pt, this message translates to:
  /// **'Deixar outras pessoas cantarem esta música?'**
  String get txtAsk;

  /// No description provided for @txtDetail.
  ///
  /// In pt, this message translates to:
  /// **'Você criou esta música aqui. Se compartilhar o .txt dela, quem ouvir uma sessão desta música no placar mundial poderá montá-la no próprio computador. Vão as notas, a letra com os tempos, o título, o artista e o link do YouTube. O áudio não vai: o programa de cada pessoa o baixa do YouTube. Compartilhe só se puder divulgar essa letra. Você pode tirar do ar quando quiser, em Placar > Mundial; quem já baixou fica com a cópia.'**
  String get txtDetail;

  /// No description provided for @txtYes.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar'**
  String get txtYes;

  /// No description provided for @txtNo.
  ///
  /// In pt, this message translates to:
  /// **'Não compartilhar'**
  String get txtNo;

  /// No description provided for @txtDone.
  ///
  /// In pt, this message translates to:
  /// **'As notas e a letra foram compartilhadas'**
  String get txtDone;

  /// No description provided for @txtStop.
  ///
  /// In pt, this message translates to:
  /// **'Parar de compartilhar'**
  String get txtStop;

  /// No description provided for @txtStopAsk.
  ///
  /// In pt, this message translates to:
  /// **'Parar de compartilhar as notas e a letra?'**
  String get txtStopAsk;

  /// No description provided for @txtStopDetail.
  ///
  /// In pt, this message translates to:
  /// **'Ninguém mais poderá baixar as notas e a letra que você compartilhou. Quem já baixou fica com a cópia. A sua nota e a sua voz continuam no placar.'**
  String get txtStopDetail;

  /// No description provided for @txtStopped.
  ///
  /// In pt, this message translates to:
  /// **'As notas e a letra saíram do ar'**
  String get txtStopped;

  /// No description provided for @hearMissingMade.
  ///
  /// In pt, this message translates to:
  /// **'Quem criou esta música compartilhou as notas e a letra. O programa pode baixar o som do YouTube e separar a voz agora. A sessão abre sozinha no fim. Ou ouça já só a voz, com a curva.'**
  String get hearMissingMade;

  /// No description provided for @saveSend.
  ///
  /// In pt, this message translates to:
  /// **'Salvar e enviar ao placar mundial'**
  String get saveSend;

  /// No description provided for @saveOnly.
  ///
  /// In pt, this message translates to:
  /// **'Só salvar'**
  String get saveOnly;

  /// No description provided for @keySaveSend.
  ///
  /// In pt, this message translates to:
  /// **'salvar e enviar'**
  String get keySaveSend;

  /// No description provided for @keySaveOnly.
  ///
  /// In pt, this message translates to:
  /// **'só salvar'**
  String get keySaveOnly;

  /// No description provided for @shareTxtToo.
  ///
  /// In pt, this message translates to:
  /// **'Compartilhar também as notas e a letra'**
  String get shareTxtToo;

  /// No description provided for @shareTxtWhy.
  ///
  /// In pt, this message translates to:
  /// **'Você criou esta música aqui: assim outras pessoas podem cantá-la. Vão as notas, a letra, o título, o artista e o link do YouTube; o áudio, não. Marque só se puder divulgar essa letra.'**
  String get shareTxtWhy;

  /// No description provided for @shareNoAsk.
  ///
  /// In pt, this message translates to:
  /// **'Não perguntar de novo'**
  String get shareNoAsk;

  /// No description provided for @shareNoAskHint.
  ///
  /// In pt, this message translates to:
  /// **'Lembra esta resposta para a conta {name}. Para mudar: Configurações > Placar mundial.'**
  String shareNoAskHint(String name);

  /// No description provided for @shareNoAskLine.
  ///
  /// In pt, this message translates to:
  /// **'Vai ao placar mundial com a sua voz, sem perguntar.'**
  String get shareNoAskLine;

  /// No description provided for @shareSettings.
  ///
  /// In pt, this message translates to:
  /// **'Ajustar'**
  String get shareSettings;

  /// No description provided for @shareKeptVoice.
  ///
  /// In pt, this message translates to:
  /// **'\"Salvar e enviar\" manda a nota e a voz sem perguntar.'**
  String get shareKeptVoice;

  /// No description provided for @shareKeptTxt.
  ///
  /// In pt, this message translates to:
  /// **'As notas e a letra das músicas criadas aqui vão junto.'**
  String get shareKeptTxt;

  /// No description provided for @shareKeptNoTxt.
  ///
  /// In pt, this message translates to:
  /// **'As notas e a letra das músicas criadas aqui não vão.'**
  String get shareKeptNoTxt;

  /// No description provided for @shareAskAgain.
  ///
  /// In pt, this message translates to:
  /// **'Voltar a perguntar'**
  String get shareAskAgain;

  /// No description provided for @sentWithTxt.
  ///
  /// In pt, this message translates to:
  /// **'Enviada ao placar mundial, com as notas e a letra'**
  String get sentWithTxt;

  /// No description provided for @txtLater.
  ///
  /// In pt, this message translates to:
  /// **'As notas e a letra não foram: compartilhe depois em Placar > Mundial'**
  String get txtLater;

  /// No description provided for @withdrawThis.
  ///
  /// In pt, this message translates to:
  /// **'Tirar do placar mundial'**
  String get withdrawThis;

  /// No description provided for @withdrawAsk.
  ///
  /// In pt, this message translates to:
  /// **'Tirar esta sessão do placar mundial?'**
  String get withdrawAsk;

  /// No description provided for @withdrawDetail.
  ///
  /// In pt, this message translates to:
  /// **'A nota, a voz e a curva saem do placar mundial. No computador em que foi cantada a sessão continua, e pode ser enviada de novo. Se você compartilhou as notas e a letra desta música, elas também saem.'**
  String get withdrawDetail;

  /// No description provided for @withdrawYes.
  ///
  /// In pt, this message translates to:
  /// **'Tirar'**
  String get withdrawYes;

  /// No description provided for @withdrawWorking.
  ///
  /// In pt, this message translates to:
  /// **'Tirando…'**
  String get withdrawWorking;

  /// No description provided for @withdrawDone.
  ///
  /// In pt, this message translates to:
  /// **'A sessão saiu do placar mundial'**
  String get withdrawDone;

  /// No description provided for @uploadNoRecording.
  ///
  /// In pt, this message translates to:
  /// **'Sem gravação: a nota só vai ao placar mundial junto com a voz. Ligue \"Gravar minha voz\" antes de cantar'**
  String get uploadNoRecording;

  /// No description provided for @uploadNoCurve.
  ///
  /// In pt, this message translates to:
  /// **'Gravada antes da versão 0.20, sem a curva que vai com a voz: não dá para enviá-la'**
  String get uploadNoCurve;

  /// No description provided for @recordNeeded.
  ///
  /// In pt, this message translates to:
  /// **'Sem gravar, a nota não pode ir ao placar mundial'**
  String get recordNeeded;

  /// No description provided for @autoVoiceAskAll.
  ///
  /// In pt, this message translates to:
  /// **'Enviar sozinho as sessões de todas as contas, com a voz?'**
  String get autoVoiceAskAll;

  /// No description provided for @autoVoiceDetailAll.
  ///
  /// In pt, this message translates to:
  /// **'Vale para todas as contas deste computador, inclusive as que entrarem depois. Toda nota nova que vale recorde vai ao placar mundial junto com a voz gravada, sem perguntar de novo. Quem tiver uma conta poderá ouvir. Só ligue se todos que cantam aqui concordam. Você pode desligar em Configurações > Placar mundial e tirar uma sessão em Placar > Mundial.'**
  String get autoVoiceDetailAll;

  /// No description provided for @autoVoiceYes.
  ///
  /// In pt, this message translates to:
  /// **'Autorizar'**
  String get autoVoiceYes;

  /// No description provided for @withdrawWho.
  ///
  /// In pt, this message translates to:
  /// **'Tirar qual sessão?'**
  String get withdrawWho;

  /// No description provided for @withdrawNone.
  ///
  /// In pt, this message translates to:
  /// **'Você não tem sessão desta música no placar mundial'**
  String get withdrawNone;

  /// No description provided for @uvrInstall.
  ///
  /// In pt, this message translates to:
  /// **'Instalar o UVR'**
  String get uvrInstall;

  /// No description provided for @uvrInstallTitle.
  ///
  /// In pt, this message translates to:
  /// **'Instalar o Ultimate Vocal Remover 6'**
  String get uvrInstallTitle;

  /// No description provided for @uvrInstallWhy.
  ///
  /// In pt, this message translates to:
  /// **'É um programa gratuito, à parte do Kara-o-que, que separa a voz da música e muda o tom.'**
  String get uvrInstallWhy;

  /// No description provided for @uvrCards.
  ///
  /// In pt, this message translates to:
  /// **'Placa de vídeo deste computador: {cards}. A versão indicada já está marcada.'**
  String uvrCards(String cards);

  /// No description provided for @uvrNoCard.
  ///
  /// In pt, this message translates to:
  /// **'não identificada'**
  String get uvrNoCard;

  /// No description provided for @uvrPackStandard.
  ///
  /// In pt, this message translates to:
  /// **'NVIDIA GTX 900 até RTX 40, ou sem placa compatível (1,7 GB)'**
  String get uvrPackStandard;

  /// No description provided for @uvrPackRtx50.
  ///
  /// In pt, this message translates to:
  /// **'NVIDIA RTX 50 (1,9 GB)'**
  String get uvrPackRtx50;

  /// No description provided for @uvrPackAmd.
  ///
  /// In pt, this message translates to:
  /// **'AMD Radeon RX 7000 ou RX 9000 (3 GB)'**
  String get uvrPackAmd;

  /// No description provided for @uvrPackDirectMl.
  ///
  /// In pt, this message translates to:
  /// **'AMD Radeon RX 400 até RX 6000, ou Intel Arc (0,3 GB)'**
  String get uvrPackDirectMl;

  /// No description provided for @uvrDoubt.
  ///
  /// In pt, this message translates to:
  /// **'Na dúvida, use a primeira: sem placa compatível ela usa o processador, bem mais devagar. Depois de instalado, o UVR ocupa vários GB.'**
  String get uvrDoubt;

  /// No description provided for @uvrStart.
  ///
  /// In pt, this message translates to:
  /// **'Baixar e instalar'**
  String get uvrStart;

  /// No description provided for @uvrStop.
  ///
  /// In pt, this message translates to:
  /// **'Parar o download'**
  String get uvrStop;

  /// No description provided for @uvrHide.
  ///
  /// In pt, this message translates to:
  /// **'Esconder'**
  String get uvrHide;

  /// No description provided for @uvrDownloadingHint.
  ///
  /// In pt, this message translates to:
  /// **'Você pode esconder esta janela e continuar usando o programa. No fim, o instalador do UVR abre sozinho, mas nunca enquanto alguém canta.'**
  String get uvrDownloadingHint;

  /// No description provided for @uvrReady.
  ///
  /// In pt, this message translates to:
  /// **'Baixado. O instalador do UVR já vai abrir.'**
  String get uvrReady;

  /// No description provided for @uvrOpening.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o instalador do UVR. A janela dele pode levar até um minuto para aparecer.'**
  String get uvrOpening;

  /// No description provided for @uvrInstalling.
  ///
  /// In pt, this message translates to:
  /// **'Siga a janela do instalador do UVR.'**
  String get uvrInstalling;

  /// No description provided for @uvrInstallingShow.
  ///
  /// In pt, this message translates to:
  /// **'Clique aqui se ela não estiver à vista.'**
  String get uvrInstallingShow;

  /// No description provided for @uvrShow.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar o instalador'**
  String get uvrShow;

  /// No description provided for @uvrDone.
  ///
  /// In pt, this message translates to:
  /// **'O Ultimate Vocal Remover 6 foi instalado.'**
  String get uvrDone;

  /// No description provided for @uvrLine.
  ///
  /// In pt, this message translates to:
  /// **'Instalação do UVR'**
  String get uvrLine;

  /// No description provided for @errUvrUnfinished.
  ///
  /// In pt, this message translates to:
  /// **'O UVR não foi instalado'**
  String get errUvrUnfinished;

  /// No description provided for @errUvrUnfinishedDo.
  ///
  /// In pt, this message translates to:
  /// **'O instalador dele fechou antes do fim. O download ficou guardado: tente de novo.'**
  String get errUvrUnfinishedDo;

  /// No description provided for @uvrReminderWhat.
  ///
  /// In pt, this message translates to:
  /// **'Ele só é preciso para adicionar músicas e mudar o tom. O programa escolhe a versão certa para a sua placa de vídeo, baixa e abre o instalador.'**
  String get uvrReminderWhat;

  /// No description provided for @updateTitle.
  ///
  /// In pt, this message translates to:
  /// **'Há uma versão nova: {version}'**
  String updateTitle(String version);

  /// No description provided for @updateWhat.
  ///
  /// In pt, this message translates to:
  /// **'Você tem a {current}. A nova tem {size} MB e entra no lugar dela: as suas músicas, notas, gravações e configurações ficam como estão. O Kara-o-que? fecha quando o instalador abrir.'**
  String updateWhat(String current, String size);

  /// No description provided for @updateNews.
  ///
  /// In pt, this message translates to:
  /// **'O que mudou'**
  String get updateNews;

  /// No description provided for @updateLater.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get updateLater;

  /// No description provided for @updateDownloadingHint.
  ///
  /// In pt, this message translates to:
  /// **'No fim, o instalador abre e o Kara-o-que? fecha. Se você esconder esta janela, ele espera você clicar em “Versão {version}” na barra lateral.'**
  String updateDownloadingHint(String version);

  /// No description provided for @updateWait.
  ///
  /// In pt, this message translates to:
  /// **'Baixada. O instalador abre quando terminar {what}.'**
  String updateWait(String what);

  /// No description provided for @updateWaitSongs.
  ///
  /// In pt, this message translates to:
  /// **'o preparo das músicas'**
  String get updateWaitSongs;

  /// No description provided for @updateWaitUvr.
  ///
  /// In pt, this message translates to:
  /// **'a instalação do UVR'**
  String get updateWaitUvr;

  /// No description provided for @updateOpening.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o instalador. O Kara-o-que? fecha quando ele aparecer.'**
  String get updateOpening;

  /// No description provided for @updateLine.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version}'**
  String updateLine(String version);

  /// No description provided for @updateAvailable.
  ///
  /// In pt, this message translates to:
  /// **'Disponível. Clique para instalar.'**
  String get updateAvailable;

  /// No description provided for @updateReady.
  ///
  /// In pt, this message translates to:
  /// **'Baixada. Clique para instalar.'**
  String get updateReady;

  /// No description provided for @updateFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi instalada. Clique para tentar de novo.'**
  String get updateFailed;

  /// No description provided for @errUpdateUnfinished.
  ///
  /// In pt, this message translates to:
  /// **'A versão nova não foi instalada'**
  String get errUpdateUnfinished;

  /// No description provided for @errUpdateUnfinishedDo.
  ///
  /// In pt, this message translates to:
  /// **'O instalador fechou antes do fim. O download ficou guardado: tente de novo.'**
  String get errUpdateUnfinishedDo;

  /// No description provided for @sectionSing.
  ///
  /// In pt, this message translates to:
  /// **'Cantar'**
  String get sectionSing;

  /// No description provided for @evolution.
  ///
  /// In pt, this message translates to:
  /// **'Evolução'**
  String get evolution;

  /// No description provided for @keyEvolution.
  ///
  /// In pt, this message translates to:
  /// **'evolução'**
  String get keyEvolution;

  /// No description provided for @keyMeasure.
  ///
  /// In pt, this message translates to:
  /// **'medida'**
  String get keyMeasure;

  /// No description provided for @measurePoints.
  ///
  /// In pt, this message translates to:
  /// **'Nota'**
  String get measurePoints;

  /// No description provided for @measureTuning.
  ///
  /// In pt, this message translates to:
  /// **'Afinação'**
  String get measureTuning;

  /// No description provided for @measureSung.
  ///
  /// In pt, this message translates to:
  /// **'Notas cantadas'**
  String get measureSung;

  /// No description provided for @measurePointsHint.
  ///
  /// In pt, this message translates to:
  /// **'A nota de cada vez que você cantou, de 0 a 10.000. A linha mostra a tendência.'**
  String get measurePointsHint;

  /// No description provided for @measureTuningHint.
  ///
  /// In pt, this message translates to:
  /// **'Distância típica entre a sua voz e a nota, em cents (100 = 1 semitom). Quanto mais alto no gráfico, mais perto da nota.'**
  String get measureTuningHint;

  /// No description provided for @measureSungHint.
  ///
  /// In pt, this message translates to:
  /// **'Em quantas notas da música a sua voz foi ouvida, afinada ou não.'**
  String get measureSungHint;

  /// No description provided for @evolutionNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora, ainda não salva'**
  String get evolutionNow;

  /// No description provided for @evolutionUnsaved.
  ///
  /// In pt, this message translates to:
  /// **'Salve a sessão para guardar a gravação.'**
  String get evolutionUnsaved;

  /// No description provided for @evolutionCounts.
  ///
  /// In pt, this message translates to:
  /// **'Entra na linha da tendência'**
  String get evolutionCounts;

  /// No description provided for @evolutionHear.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir a gravação'**
  String get evolutionHear;

  /// No description provided for @evolutionEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nada para mostrar ainda'**
  String get evolutionEmpty;

  /// No description provided for @evolutionEmptyDo.
  ///
  /// In pt, this message translates to:
  /// **'Cante esta música e salve a sessão para começar o gráfico.'**
  String get evolutionEmptyDo;

  /// No description provided for @evolutionNoData.
  ///
  /// In pt, this message translates to:
  /// **'As sessões desta pessoa são antigas e não guardaram esta medida.'**
  String get evolutionNoData;

  /// No description provided for @apartIncomplete.
  ///
  /// In pt, this message translates to:
  /// **'Fora da linha: a música não foi até o fim'**
  String get apartIncomplete;

  /// No description provided for @apartChanged.
  ///
  /// In pt, this message translates to:
  /// **'Fora da linha: outro tom ou andamento'**
  String get apartChanged;

  /// No description provided for @apartOffBoard.
  ///
  /// In pt, this message translates to:
  /// **'Fora da linha: teve pulos e ficou fora do placar'**
  String get apartOffBoard;

  /// No description provided for @apartOldCount.
  ///
  /// In pt, this message translates to:
  /// **'Fora da linha: a nota era calculada de outro jeito'**
  String get apartOldCount;

  /// No description provided for @oddNoVoice.
  ///
  /// In pt, this message translates to:
  /// **'Fora da linha: quase não se ouviu voz'**
  String get oddNoVoice;

  /// No description provided for @oddFarBelow.
  ///
  /// In pt, this message translates to:
  /// **'Fora da linha: muito abaixo das sessões vizinhas'**
  String get oddFarBelow;

  /// No description provided for @scaleRest.
  ///
  /// In pt, this message translates to:
  /// **'Pausa para respirar'**
  String get scaleRest;

  /// No description provided for @scaleRestHint.
  ///
  /// In pt, this message translates to:
  /// **'Entre uma repetição e outra. Escalas que só mudam nisso ficam no mesmo placar'**
  String get scaleRestHint;

  /// No description provided for @scaleRestTitle.
  ///
  /// In pt, this message translates to:
  /// **'pausa {s}'**
  String scaleRestTitle(String s);

  /// No description provided for @soundMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo de som'**
  String get soundMode;

  /// No description provided for @soundShared.
  ///
  /// In pt, this message translates to:
  /// **'Windows comum'**
  String get soundShared;

  /// No description provided for @soundExclusive.
  ///
  /// In pt, this message translates to:
  /// **'Windows exclusivo'**
  String get soundExclusive;

  /// No description provided for @soundSharedHint.
  ///
  /// In pt, this message translates to:
  /// **'O som passa pelo Windows junto com os outros programas. É o que mais atrasa a sua voz no fone'**
  String get soundSharedHint;

  /// No description provided for @soundExclusiveHint.
  ///
  /// In pt, this message translates to:
  /// **'O indicado para ouvir a sua voz no fone com pouco atraso. Enquanto estiver em uso, os outros programas ficam sem som'**
  String get soundExclusiveHint;

  /// No description provided for @soundAsioHint.
  ///
  /// In pt, this message translates to:
  /// **'Para placas com driver ASIO próprio. Com microfone e fone em placas diferentes, pode chiar depois de um tempo: nesse caso, use o exclusivo'**
  String get soundAsioHint;

  /// No description provided for @soundRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get soundRetry;

  /// No description provided for @soundFallback.
  ///
  /// In pt, this message translates to:
  /// **'O modo de som escolhido nas configurações não abriu; usei o Windows comum.'**
  String get soundFallback;

  /// No description provided for @soundBlock.
  ///
  /// In pt, this message translates to:
  /// **'Tamanho do bloco'**
  String get soundBlock;

  /// No description provided for @soundBlockHint.
  ///
  /// In pt, this message translates to:
  /// **'Menor atrasa menos. Se ouvir chiado ou estalos, aumente. Depois de trocar, calibre o áudio'**
  String get soundBlockHint;

  /// No description provided for @soundSamples.
  ///
  /// In pt, this message translates to:
  /// **'{n} amostras'**
  String soundSamples(String n);

  /// No description provided for @asioDriver.
  ///
  /// In pt, this message translates to:
  /// **'Driver ASIO'**
  String get asioDriver;

  /// No description provided for @asioPanel.
  ///
  /// In pt, this message translates to:
  /// **'Painel do driver'**
  String get asioPanel;

  /// No description provided for @asioPanelHint.
  ///
  /// In pt, this message translates to:
  /// **'É nele que se escolhem o microfone e a saída usados ao cantar. Ligue só um de cada'**
  String get asioPanelHint;

  /// No description provided for @asioPanelOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get asioPanelOpen;

  /// No description provided for @asioPanelFailed.
  ///
  /// In pt, this message translates to:
  /// **'O driver não está carregado. Escolha o modo ASIO de novo e tente outra vez.'**
  String get asioPanelFailed;

  /// No description provided for @asioMissing.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum driver ASIO instalado'**
  String get asioMissing;

  /// No description provided for @asioMissingHint.
  ///
  /// In pt, this message translates to:
  /// **'O ASIO4ALL é gratuito e funciona com quase toda placa. Depois de instalar, esta tela o reconhece sozinha'**
  String get asioMissingHint;

  /// No description provided for @asioDownload.
  ///
  /// In pt, this message translates to:
  /// **'Baixar o ASIO4ALL'**
  String get asioDownload;

  /// No description provided for @outputPlaybackOnly.
  ///
  /// In pt, this message translates to:
  /// **'Só para ouvir gravações. Ao cantar, vale a saída escolhida no painel do driver'**
  String get outputPlaybackOnly;

  /// No description provided for @soundAsio.
  ///
  /// In pt, this message translates to:
  /// **'ASIO (avançado)'**
  String get soundAsio;

  /// No description provided for @errSoundMode.
  ///
  /// In pt, this message translates to:
  /// **'O modo de som não abriu'**
  String get errSoundMode;

  /// No description provided for @errSoundModeDo.
  ///
  /// In pt, this message translates to:
  /// **'Feche outros programas que usem o microfone ou a saída. Enquanto esta tela estiver aberta, tento de novo sozinho; ao cantar, uso o Windows comum. ({detail})'**
  String errSoundModeDo(String detail);

  /// No description provided for @sectionCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar músicas'**
  String get sectionCreate;

  /// No description provided for @addReady.
  ///
  /// In pt, this message translates to:
  /// **'Já tenho ou quero baixar pronta'**
  String get addReady;

  /// No description provided for @addReadyWhat.
  ///
  /// In pt, this message translates to:
  /// **'Músicas do UltraStar já feitas: buscar no USDB, preparar os arquivos baixados ou juntar uma pasta sua.'**
  String get addReadyWhat;

  /// No description provided for @addCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar do zero'**
  String get addCreate;

  /// No description provided for @addCreateWhat.
  ///
  /// In pt, this message translates to:
  /// **'Do link do YouTube ou de um arquivo, mais a letra. O programa separa a voz e faz as notas.'**
  String get addCreateWhat;

  /// No description provided for @addGoOn.
  ///
  /// In pt, this message translates to:
  /// **'Continuar de onde parou'**
  String get addGoOn;

  /// No description provided for @addDraft.
  ///
  /// In pt, this message translates to:
  /// **'Música nova, ainda não criada'**
  String get addDraft;

  /// No description provided for @crEditNotes.
  ///
  /// In pt, this message translates to:
  /// **'Editar notas'**
  String get crEditNotes;

  /// No description provided for @crModelOnceLang.
  ///
  /// In pt, this message translates to:
  /// **'Este download só acontece na primeira música de cada idioma. O modelo fica guardado no PC para as próximas.'**
  String get crModelOnceLang;

  /// No description provided for @crIntro.
  ///
  /// In pt, this message translates to:
  /// **'Transforma uma gravação e a letra numa música para cantar. O programa separa a voz, encaixa cada sílaba e ouve a altura; depois você pode corrigir as notas.'**
  String get crIntro;

  /// No description provided for @crNew.
  ///
  /// In pt, this message translates to:
  /// **'Criar uma música'**
  String get crNew;

  /// No description provided for @crEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma música criada ainda'**
  String get crEmpty;

  /// No description provided for @crEmptyDo.
  ///
  /// In pt, this message translates to:
  /// **'Clique em Criar uma música para começar.'**
  String get crEmptyDo;

  /// No description provided for @crOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get crOpen;

  /// No description provided for @criteria.
  ///
  /// In pt, this message translates to:
  /// **'Critérios da análise'**
  String get criteria;

  /// No description provided for @crCriteriaChanged.
  ///
  /// In pt, this message translates to:
  /// **'Critérios da análise ({n} fora do padrão)'**
  String crCriteriaChanged(String n);

  /// No description provided for @crStageNew.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem letra conferida'**
  String get crStageNew;

  /// No description provided for @crStageLyrics.
  ///
  /// In pt, this message translates to:
  /// **'Conferir a letra'**
  String get crStageLyrics;

  /// No description provided for @crStageReady.
  ///
  /// In pt, this message translates to:
  /// **'Pronta para cantar'**
  String get crStageReady;

  /// No description provided for @crCorrected.
  ///
  /// In pt, this message translates to:
  /// **'Corrigida à mão'**
  String get crCorrected;

  /// No description provided for @crOutdated.
  ///
  /// In pt, this message translates to:
  /// **'Desatualizada'**
  String get crOutdated;

  /// No description provided for @crRedoAll.
  ///
  /// In pt, this message translates to:
  /// **'Refazer as desatualizadas ({n})'**
  String crRedoAll(String n);

  /// No description provided for @crRedoing.
  ///
  /// In pt, this message translates to:
  /// **'Músicas na fila para refazer: {n}'**
  String crRedoing(String n);

  /// No description provided for @crQueued.
  ///
  /// In pt, this message translates to:
  /// **'Na fila'**
  String get crQueued;

  /// No description provided for @crModelFit.
  ///
  /// In pt, this message translates to:
  /// **'Baixando o modelo que encaixa a letra'**
  String get crModelFit;

  /// No description provided for @crModelListen.
  ///
  /// In pt, this message translates to:
  /// **'Baixando o modelo que ouve a voz'**
  String get crModelListen;

  /// No description provided for @crModelOnce.
  ///
  /// In pt, this message translates to:
  /// **'Este download só acontece na primeira vez. O modelo fica guardado no PC para as próximas músicas.'**
  String get crModelOnce;

  /// No description provided for @crClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar tudo'**
  String get crClear;

  /// No description provided for @crOpening.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o modelo'**
  String get crOpening;

  /// No description provided for @crLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Reconhecendo o idioma'**
  String get crLanguage;

  /// No description provided for @crListening.
  ///
  /// In pt, this message translates to:
  /// **'Ouvindo a letra'**
  String get crListening;

  /// No description provided for @crAligning.
  ///
  /// In pt, this message translates to:
  /// **'Encaixando as sílabas'**
  String get crAligning;

  /// No description provided for @crPitch.
  ///
  /// In pt, this message translates to:
  /// **'Medindo a altura da voz'**
  String get crPitch;

  /// No description provided for @crNotes.
  ///
  /// In pt, this message translates to:
  /// **'Fazendo as notas'**
  String get crNotes;

  /// No description provided for @crEnded.
  ///
  /// In pt, this message translates to:
  /// **'Análises terminadas: {n}. Estão em Adicionar músicas, Criar do zero'**
  String crEnded(String n);

  /// No description provided for @crExitDo.
  ///
  /// In pt, this message translates to:
  /// **'Fechando agora, a análise da música que está sendo criada para. Ao abrir de novo, ela pode ser refeita em Adicionar músicas, Criar do zero.'**
  String get crExitDo;

  /// No description provided for @updateWaitCreate.
  ///
  /// In pt, this message translates to:
  /// **'Termine a análise da música que está sendo criada antes de atualizar.'**
  String get updateWaitCreate;

  /// No description provided for @crStop.
  ///
  /// In pt, this message translates to:
  /// **'Parar'**
  String get crStop;

  /// No description provided for @crReading.
  ///
  /// In pt, this message translates to:
  /// **'Lendo os dados do vídeo…'**
  String get crReading;

  /// No description provided for @crRead.
  ///
  /// In pt, this message translates to:
  /// **'Vídeo: {title} ({length}). Confira o título e o artista.'**
  String crRead(String title, String length);

  /// No description provided for @crReadVideo.
  ///
  /// In pt, this message translates to:
  /// **'Ler o vídeo'**
  String get crReadVideo;

  /// No description provided for @crSearching.
  ///
  /// In pt, this message translates to:
  /// **'Procurando a letra…'**
  String get crSearching;

  /// No description provided for @crNoLyrics.
  ///
  /// In pt, this message translates to:
  /// **'Não encontrei a letra na base de dados (LRCLIB). Cole a letra aqui, uma frase por linha. Se o título ou o artista estiver errado, corrija e clique em Buscar a letra.'**
  String get crNoLyrics;

  /// No description provided for @crFoundLyrics.
  ///
  /// In pt, this message translates to:
  /// **'Letra achada no LRCLIB: {song} ({album}).'**
  String crFoundLyrics(String song, String album);

  /// No description provided for @crOtherLength.
  ///
  /// In pt, this message translates to:
  /// **'Atenção: a gravação de lá tem {theirs} e a sua tem {yours}; pode ser outra versão.'**
  String crOtherLength(String theirs, String yours);

  /// No description provided for @crCreating.
  ///
  /// In pt, this message translates to:
  /// **'Copiando os arquivos…'**
  String get crCreating;

  /// No description provided for @crCreate.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get crCreate;

  /// No description provided for @crTitle.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get crTitle;

  /// No description provided for @crArtist.
  ///
  /// In pt, this message translates to:
  /// **'Artista'**
  String get crArtist;

  /// No description provided for @crLink.
  ///
  /// In pt, this message translates to:
  /// **'Link do YouTube'**
  String get crLink;

  /// No description provided for @crOrFiles.
  ///
  /// In pt, this message translates to:
  /// **'Ou escolha arquivos deste computador:'**
  String get crOrFiles;

  /// No description provided for @crMusicFile.
  ///
  /// In pt, this message translates to:
  /// **'Música completa'**
  String get crMusicFile;

  /// No description provided for @crVoiceFile.
  ///
  /// In pt, this message translates to:
  /// **'Só a voz, se já tiver separada'**
  String get crVoiceFile;

  /// No description provided for @crBandFile.
  ///
  /// In pt, this message translates to:
  /// **'Só os instrumentos'**
  String get crBandFile;

  /// No description provided for @crTakeOff.
  ///
  /// In pt, this message translates to:
  /// **'Tirar o arquivo'**
  String get crTakeOff;

  /// No description provided for @crNextField.
  ///
  /// In pt, this message translates to:
  /// **'próximo campo'**
  String get crNextField;

  /// No description provided for @crSongLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma da música'**
  String get crSongLanguage;

  /// No description provided for @crLangAuto.
  ///
  /// In pt, this message translates to:
  /// **'Descobrir'**
  String get crLangAuto;

  /// No description provided for @crLangPt.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get crLangPt;

  /// No description provided for @crLangEn.
  ///
  /// In pt, this message translates to:
  /// **'Inglês'**
  String get crLangEn;

  /// No description provided for @crOrder.
  ///
  /// In pt, this message translates to:
  /// **'Conferir a ordem da letra pela voz'**
  String get crOrder;

  /// No description provided for @crOrderHint.
  ///
  /// In pt, this message translates to:
  /// **'O programa ouve a voz e propõe a letra completa, com os refrões repetidos, para você conferir antes das notas'**
  String get crOrderHint;

  /// No description provided for @crLyrics.
  ///
  /// In pt, this message translates to:
  /// **'Letra'**
  String get crLyrics;

  /// No description provided for @crFindLyrics.
  ///
  /// In pt, this message translates to:
  /// **'Buscar a letra'**
  String get crFindLyrics;

  /// No description provided for @crLyricsHint.
  ///
  /// In pt, this message translates to:
  /// **'Ao ler o vídeo, o programa já busca a letra. Também dá para colar aqui, uma frase por linha, ou clicar em Buscar a letra. A busca manda só o artista e o título ao LRCLIB.'**
  String get crLyricsHint;

  /// No description provided for @crNeedsUvr.
  ///
  /// In pt, this message translates to:
  /// **'Para separar a voz da música é preciso o UVR. Com a voz já separada, escolha o arquivo dela.'**
  String get crNeedsUvr;

  /// No description provided for @crDownload.
  ///
  /// In pt, this message translates to:
  /// **'Só na primeira vez o programa baixa os modelos de análise: {size}. Eles ficam guardados no PC.'**
  String crDownload(String size);

  /// No description provided for @crStart.
  ///
  /// In pt, this message translates to:
  /// **'Analisar'**
  String get crStart;

  /// No description provided for @crChange.
  ///
  /// In pt, this message translates to:
  /// **'Mudar a letra ou o idioma'**
  String get crChange;

  /// No description provided for @crListen.
  ///
  /// In pt, this message translates to:
  /// **'Propor a letra pela voz'**
  String get crListen;

  /// No description provided for @crListenWhat.
  ///
  /// In pt, this message translates to:
  /// **'O programa ouve a voz de novo e propõe a letra completa. Você confere antes de refazer as notas.'**
  String get crListenWhat;

  /// No description provided for @crListenCorrected.
  ///
  /// In pt, this message translates to:
  /// **'O programa ouve a voz de novo e propõe a letra completa. Você confere antes de refazer as notas, e as suas correções à mão são mantidas onde ainda couberem.'**
  String get crListenCorrected;

  /// No description provided for @crDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get crDiscard;

  /// No description provided for @crDiscardWhat.
  ///
  /// In pt, this message translates to:
  /// **'Apaga esta música ainda sem notas, com os arquivos que o programa baixou ou copiou para ela.'**
  String get crDiscardWhat;

  /// No description provided for @crGoOn.
  ///
  /// In pt, this message translates to:
  /// **'Pode continuar usando o programa: a análise segue sozinha.'**
  String get crGoOn;

  /// No description provided for @crCheckWhat.
  ///
  /// In pt, this message translates to:
  /// **'Confira a letra completa que o programa ouviu: cada frase numa linha, na ordem em que é cantada. Corrija o que precisar e faça as notas.'**
  String get crCheckWhat;

  /// No description provided for @crChangeWhat.
  ///
  /// In pt, this message translates to:
  /// **'Mude a letra ou o idioma e faça as notas de novo. As correções à mão são mantidas onde ainda couberem.'**
  String get crChangeWhat;

  /// No description provided for @crFull.
  ///
  /// In pt, this message translates to:
  /// **'Letra completa, como é cantada'**
  String get crFull;

  /// No description provided for @crWritten.
  ///
  /// In pt, this message translates to:
  /// **'Letra colada por você'**
  String get crWritten;

  /// No description provided for @crMakeNotes.
  ///
  /// In pt, this message translates to:
  /// **'Fazer as notas'**
  String get crMakeNotes;

  /// No description provided for @crOtherLanguage.
  ///
  /// In pt, this message translates to:
  /// **'A voz parece estar em outro idioma: {language}. Confira o idioma da música.'**
  String crOtherLanguage(String language);

  /// No description provided for @crEdit.
  ///
  /// In pt, this message translates to:
  /// **'Editar as notas'**
  String get crEdit;

  /// No description provided for @crFolder.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a pasta'**
  String get crFolder;

  /// No description provided for @crKept.
  ///
  /// In pt, this message translates to:
  /// **'Análise refeita mantendo as notas corrigidas à mão: {kept}. Notas novas que saíram porque encostavam nelas: {dropped}.'**
  String crKept(String kept, String dropped);

  /// No description provided for @crLyricsFrom.
  ///
  /// In pt, this message translates to:
  /// **'Letra do LRCLIB: {song}'**
  String crLyricsFrom(String song);

  /// No description provided for @crUpToDate.
  ///
  /// In pt, this message translates to:
  /// **'Feita com os critérios de hoje'**
  String get crUpToDate;

  /// No description provided for @crOutdatedWhat.
  ///
  /// In pt, this message translates to:
  /// **'Feita com outros critérios. O que mudou:'**
  String get crOutdatedWhat;

  /// No description provided for @crWas.
  ///
  /// In pt, this message translates to:
  /// **'{name}: era {was}, agora {now}'**
  String crWas(String name, String was, String now);

  /// No description provided for @crModelName.
  ///
  /// In pt, this message translates to:
  /// **'Modelo que separa a voz'**
  String get crModelName;

  /// No description provided for @crRules.
  ///
  /// In pt, this message translates to:
  /// **'Regras do programa: versão nova'**
  String get crRules;

  /// No description provided for @crAgain.
  ///
  /// In pt, this message translates to:
  /// **'Refazer as notas'**
  String get crAgain;

  /// No description provided for @crSeparate.
  ///
  /// In pt, this message translates to:
  /// **'Separar a voz de novo'**
  String get crSeparate;

  /// No description provided for @crAgainWhat.
  ///
  /// In pt, this message translates to:
  /// **'Refazer usa os critérios de hoje e mantém as notas corrigidas à mão.'**
  String get crAgainWhat;

  /// No description provided for @critIntro.
  ///
  /// In pt, this message translates to:
  /// **'Os números que o programa usa para fazer as notas. Mudar aqui não mexe nas músicas prontas: elas aparecem como desatualizadas e só mudam se você refizer.'**
  String get critIntro;

  /// No description provided for @critReset.
  ///
  /// In pt, this message translates to:
  /// **'Voltar tudo ao padrão'**
  String get critReset;

  /// No description provided for @critUsual.
  ///
  /// In pt, this message translates to:
  /// **'Padrão: {value}'**
  String critUsual(String value);

  /// No description provided for @critOn.
  ///
  /// In pt, this message translates to:
  /// **'ligado'**
  String get critOn;

  /// No description provided for @critOff.
  ///
  /// In pt, this message translates to:
  /// **'desligado'**
  String get critOff;

  /// No description provided for @updateSongs.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar a lista de músicas'**
  String get updateSongs;

  /// No description provided for @noNewSongs.
  ///
  /// In pt, this message translates to:
  /// **'Lista atualizada. Nenhuma música nova.'**
  String get noNewSongs;

  /// No description provided for @newSongs.
  ///
  /// In pt, this message translates to:
  /// **'Lista atualizada. Músicas novas: {n}.'**
  String newSongs(String n);

  /// No description provided for @edMark.
  ///
  /// In pt, this message translates to:
  /// **'(editada)'**
  String get edMark;

  /// No description provided for @edOutsideWhat.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo original não muda. A versão editada aparece na lista como outra música, com placar próprio.'**
  String get edOutsideWhat;

  /// No description provided for @edNoVoice.
  ///
  /// In pt, this message translates to:
  /// **'Sem a voz separada, não há a curva da voz para comparar.'**
  String get edNoVoice;

  /// No description provided for @edResetOriginal.
  ///
  /// In pt, this message translates to:
  /// **'Voltar às notas originais'**
  String get edResetOriginal;

  /// No description provided for @edResetOriginalWhat.
  ///
  /// In pt, this message translates to:
  /// **'Tira a versão editada da lista de músicas. Ela fica guardada na pasta .editadas da música.'**
  String get edResetOriginalWhat;

  /// No description provided for @edRestoreOriginal.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar a nota original'**
  String get edRestoreOriginal;

  /// No description provided for @edWhole.
  ///
  /// In pt, this message translates to:
  /// **'Música'**
  String get edWhole;

  /// No description provided for @edOpening.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o editor…'**
  String get edOpening;

  /// No description provided for @edSaved.
  ///
  /// In pt, this message translates to:
  /// **'Correções salvas'**
  String get edSaved;

  /// No description provided for @edUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get edUndo;

  /// No description provided for @edRedo.
  ///
  /// In pt, this message translates to:
  /// **'Refazer'**
  String get edRedo;

  /// No description provided for @edReset.
  ///
  /// In pt, this message translates to:
  /// **'Voltar às notas do programa'**
  String get edReset;

  /// No description provided for @edResetWhat.
  ///
  /// In pt, this message translates to:
  /// **'Descarta todas as correções à mão desta música. A versão corrigida fica guardada na pasta .studio da música.'**
  String get edResetWhat;

  /// No description provided for @edHelp.
  ///
  /// In pt, this message translates to:
  /// **'Como usar o editor'**
  String get edHelp;

  /// No description provided for @edIntro.
  ///
  /// In pt, this message translates to:
  /// **'Clique numa nota para corrigir. Arraste-a para mudar a altura ou o lugar, e as pontas para mudar o começo e o fim. Dois cliques num espaço vazio criam uma nota.'**
  String get edIntro;

  /// No description provided for @edHelpText.
  ///
  /// In pt, this message translates to:
  /// **'Clique numa nota para escolher. Arraste a nota para mudar a altura ou o lugar; arraste as pontas para mudar o começo e o fim. Dois cliques num espaço vazio criam uma nota; um clique leva a agulha até ali.\n\nPara andar na música, segure Shift e arraste, ou use Shift com a roda do mouse. A barra de cima mostra a música inteira.\n\nBotão direito numa nota: apagar. No contorno pontilhado, que mostra onde estava a nota do programa: restaurar a original.\n\nMáscara, para repetir um trecho igual: arraste num espaço vazio em volta das notas, clique com o botão direito numa delas e copie. Depois clique com o botão direito na nota de destino e cole. A máscara é só um desenho até você clicar nela com o botão direito e aplicar.\n\n“~” no lugar da sílaba continua a sílaba anterior. As faixas amarelas são trechos para conferir; quando há opções de altura, elas aparecem embaixo ao escolher a nota. A área verde embaixo da letra é o volume da voz.'**
  String get edHelpText;

  /// No description provided for @edLegendSure.
  ///
  /// In pt, this message translates to:
  /// **'curva: altura confiável'**
  String get edLegendSure;

  /// No description provided for @edLegendUnsure.
  ///
  /// In pt, this message translates to:
  /// **'curva: altura incerta'**
  String get edLegendUnsure;

  /// No description provided for @edLegendHand.
  ///
  /// In pt, this message translates to:
  /// **'nota corrigida à mão'**
  String get edLegendHand;

  /// No description provided for @edLegendGolden.
  ///
  /// In pt, this message translates to:
  /// **'nota dourada'**
  String get edLegendGolden;

  /// No description provided for @edVibrato.
  ///
  /// In pt, this message translates to:
  /// **'vibrato'**
  String get edVibrato;

  /// No description provided for @edSlideIn.
  ///
  /// In pt, this message translates to:
  /// **'entrada deslizando'**
  String get edSlideIn;

  /// No description provided for @edSlideOut.
  ///
  /// In pt, this message translates to:
  /// **'saída deslizando'**
  String get edSlideOut;

  /// No description provided for @edSlide.
  ///
  /// In pt, this message translates to:
  /// **'deslize entre notas'**
  String get edSlide;

  /// No description provided for @edMelisma.
  ///
  /// In pt, this message translates to:
  /// **'melisma'**
  String get edMelisma;

  /// No description provided for @edSteady.
  ///
  /// In pt, this message translates to:
  /// **'patamar'**
  String get edSteady;

  /// No description provided for @edRamp.
  ///
  /// In pt, this message translates to:
  /// **'rampa'**
  String get edRamp;

  /// No description provided for @edOutside.
  ///
  /// In pt, this message translates to:
  /// **'consoante, ataque ou cauda'**
  String get edOutside;

  /// No description provided for @edNoPitch.
  ///
  /// In pt, this message translates to:
  /// **'sem afinação'**
  String get edNoPitch;

  /// No description provided for @edGap.
  ///
  /// In pt, this message translates to:
  /// **'falha na vogal'**
  String get edGap;

  /// No description provided for @edBorrowed.
  ///
  /// In pt, this message translates to:
  /// **'altura emprestada'**
  String get edBorrowed;

  /// No description provided for @edMelody.
  ///
  /// In pt, this message translates to:
  /// **'melodia {name}'**
  String edMelody(String name);

  /// No description provided for @edVoted.
  ///
  /// In pt, this message translates to:
  /// **'notas pela votação: {n}'**
  String edVoted(String n);

  /// No description provided for @edPlay.
  ///
  /// In pt, this message translates to:
  /// **'Tocar'**
  String get edPlay;

  /// No description provided for @edSpeed.
  ///
  /// In pt, this message translates to:
  /// **'Velocidade {value}'**
  String edSpeed(String value);

  /// No description provided for @edNextDoubt.
  ///
  /// In pt, this message translates to:
  /// **'Próximo ponto a conferir'**
  String get edNextDoubt;

  /// No description provided for @edNoDoubts.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum ponto a conferir nesta música.'**
  String get edNoDoubts;

  /// No description provided for @edVoice.
  ///
  /// In pt, this message translates to:
  /// **'Voz'**
  String get edVoice;

  /// No description provided for @edNotes.
  ///
  /// In pt, this message translates to:
  /// **'Notas'**
  String get edNotes;

  /// No description provided for @edMusic.
  ///
  /// In pt, this message translates to:
  /// **'Instrumentos'**
  String get edMusic;

  /// No description provided for @edDoubts.
  ///
  /// In pt, this message translates to:
  /// **'A conferir'**
  String get edDoubts;

  /// No description provided for @edRecognised.
  ///
  /// In pt, this message translates to:
  /// **'Reconhecido'**
  String get edRecognised;

  /// No description provided for @edVolume.
  ///
  /// In pt, this message translates to:
  /// **'Volume da voz'**
  String get edVolume;

  /// No description provided for @edScale.
  ///
  /// In pt, this message translates to:
  /// **'Notas da escala'**
  String get edScale;

  /// No description provided for @edScaleOf.
  ///
  /// In pt, this message translates to:
  /// **'Escala de {key}'**
  String edScaleOf(String key);

  /// No description provided for @edMajor.
  ///
  /// In pt, this message translates to:
  /// **'maior'**
  String get edMajor;

  /// No description provided for @edMinor.
  ///
  /// In pt, this message translates to:
  /// **'menor'**
  String get edMinor;

  /// No description provided for @edSyllable.
  ///
  /// In pt, this message translates to:
  /// **'Sílaba'**
  String get edSyllable;

  /// No description provided for @edWordEnd.
  ///
  /// In pt, this message translates to:
  /// **'fim de palavra'**
  String get edWordEnd;

  /// No description provided for @edLineStart.
  ///
  /// In pt, this message translates to:
  /// **'começa frase'**
  String get edLineStart;

  /// No description provided for @edNormal.
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get edNormal;

  /// No description provided for @edGolden.
  ///
  /// In pt, this message translates to:
  /// **'Dourada'**
  String get edGolden;

  /// No description provided for @edFreestyle.
  ///
  /// In pt, this message translates to:
  /// **'Livre'**
  String get edFreestyle;

  /// No description provided for @edRap.
  ///
  /// In pt, this message translates to:
  /// **'Rap'**
  String get edRap;

  /// No description provided for @edHear.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir a nota'**
  String get edHear;

  /// No description provided for @edSemitoneDown.
  ///
  /// In pt, this message translates to:
  /// **'− semitom'**
  String get edSemitoneDown;

  /// No description provided for @edSemitoneUp.
  ///
  /// In pt, this message translates to:
  /// **'+ semitom'**
  String get edSemitoneUp;

  /// No description provided for @edOctaveDown.
  ///
  /// In pt, this message translates to:
  /// **'− oitava'**
  String get edOctaveDown;

  /// No description provided for @edOctaveUp.
  ///
  /// In pt, this message translates to:
  /// **'+ oitava'**
  String get edOctaveUp;

  /// No description provided for @edOptions.
  ///
  /// In pt, this message translates to:
  /// **'Altura em dúvida. Opções:'**
  String get edOptions;

  /// No description provided for @edOwn.
  ///
  /// In pt, this message translates to:
  /// **'A do programa'**
  String get edOwn;

  /// No description provided for @edCheck.
  ///
  /// In pt, this message translates to:
  /// **'Para conferir: {why}.'**
  String edCheck(String why);

  /// No description provided for @edGuessed.
  ///
  /// In pt, this message translates to:
  /// **'altura emprestada de outra nota'**
  String get edGuessed;

  /// No description provided for @edPlacement.
  ///
  /// In pt, this message translates to:
  /// **'encaixe incerto da sílaba'**
  String get edPlacement;

  /// No description provided for @edOctave.
  ///
  /// In pt, this message translates to:
  /// **'a oitava pode estar errada'**
  String get edOctave;

  /// No description provided for @edUnsure.
  ///
  /// In pt, this message translates to:
  /// **'pouca afinação neste trecho'**
  String get edUnsure;

  /// No description provided for @edGroup.
  ///
  /// In pt, this message translates to:
  /// **'Notas na seleção: {n}. Clique com o botão direito numa delas para copiar como máscara.'**
  String edGroup(String n);

  /// No description provided for @edMaskCopy.
  ///
  /// In pt, this message translates to:
  /// **'Copiar como máscara ({n})'**
  String edMaskCopy(String n);

  /// No description provided for @edMaskCopied.
  ///
  /// In pt, this message translates to:
  /// **'Notas na máscara: {n}. Clique com o botão direito na nota de destino para colar.'**
  String edMaskCopied(String n);

  /// No description provided for @edMaskPaste.
  ///
  /// In pt, this message translates to:
  /// **'Colar máscara aqui'**
  String get edMaskPaste;

  /// No description provided for @edMaskPitches.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar alturas'**
  String get edMaskPitches;

  /// No description provided for @edMaskAll.
  ///
  /// In pt, this message translates to:
  /// **'Aplicar alturas e durações'**
  String get edMaskAll;

  /// No description provided for @edMaskKeep.
  ///
  /// In pt, this message translates to:
  /// **'Manter as alturas originais'**
  String get edMaskKeep;

  /// No description provided for @edMaskFollow.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhar a altura do destino'**
  String get edMaskFollow;

  /// No description provided for @edMaskRemove.
  ///
  /// In pt, this message translates to:
  /// **'Tirar a máscara'**
  String get edMaskRemove;

  /// No description provided for @edMaskApplied.
  ///
  /// In pt, this message translates to:
  /// **'Máscara aplicada. Notas: {n}.'**
  String edMaskApplied(String n);

  /// No description provided for @edRestore.
  ///
  /// In pt, this message translates to:
  /// **'Restaurar a original do programa'**
  String get edRestore;

  /// No description provided for @edTooShort.
  ///
  /// In pt, this message translates to:
  /// **'Nota curta demais para dividir.'**
  String get edTooShort;

  /// No description provided for @edIsLast.
  ///
  /// In pt, this message translates to:
  /// **'Esta é a última nota.'**
  String get edIsLast;

  /// No description provided for @edIsFirst.
  ///
  /// In pt, this message translates to:
  /// **'Esta é a primeira nota.'**
  String get edIsFirst;

  /// No description provided for @edNextPhrase.
  ///
  /// In pt, this message translates to:
  /// **'A próxima nota começa outra frase. Desmarque “começa frase” nela antes.'**
  String get edNextPhrase;

  /// No description provided for @edThisPhrase.
  ///
  /// In pt, this message translates to:
  /// **'Esta nota começa outra frase. Desmarque “começa frase” nela antes.'**
  String get edThisPhrase;

  /// No description provided for @edNeedsOne.
  ///
  /// In pt, this message translates to:
  /// **'A música precisa de pelo menos uma nota.'**
  String get edNeedsOne;

  /// No description provided for @edNoRoom.
  ///
  /// In pt, this message translates to:
  /// **'Não há espaço livre aqui para uma nota.'**
  String get edNoRoom;

  /// No description provided for @edSplit.
  ///
  /// In pt, this message translates to:
  /// **'dividir'**
  String get edSplit;

  /// No description provided for @edKeyPlay.
  ///
  /// In pt, this message translates to:
  /// **'tocar'**
  String get edKeyPlay;

  /// No description provided for @edKeyPhrase.
  ///
  /// In pt, this message translates to:
  /// **'frase'**
  String get edKeyPhrase;

  /// No description provided for @edKeyNote.
  ///
  /// In pt, this message translates to:
  /// **'nota'**
  String get edKeyNote;

  /// No description provided for @edKeyPitch.
  ///
  /// In pt, this message translates to:
  /// **'altura'**
  String get edKeyPitch;

  /// No description provided for @edKeyPrevious.
  ///
  /// In pt, this message translates to:
  /// **'juntar antes'**
  String get edKeyPrevious;

  /// No description provided for @edKeyNext.
  ///
  /// In pt, this message translates to:
  /// **'juntar depois'**
  String get edKeyNext;

  /// No description provided for @edKeyDoubt.
  ///
  /// In pt, this message translates to:
  /// **'conferir'**
  String get edKeyDoubt;

  /// No description provided for @edKeyHear.
  ///
  /// In pt, this message translates to:
  /// **'ouvir'**
  String get edKeyHear;

  /// No description provided for @errCreateText.
  ///
  /// In pt, this message translates to:
  /// **'Faltam dados da música'**
  String get errCreateText;

  /// No description provided for @errCreateTextDo.
  ///
  /// In pt, this message translates to:
  /// **'Preencha o título, o artista e a letra.'**
  String get errCreateTextDo;

  /// No description provided for @errCreateAudio.
  ///
  /// In pt, this message translates to:
  /// **'Falta o áudio'**
  String get errCreateAudio;

  /// No description provided for @errCreateAudioDo.
  ///
  /// In pt, this message translates to:
  /// **'Cole o link do YouTube ou escolha um arquivo de áudio.'**
  String get errCreateAudioDo;

  /// No description provided for @errNotAVideo.
  ///
  /// In pt, this message translates to:
  /// **'Link não reconhecido'**
  String get errNotAVideo;

  /// No description provided for @errNotAVideoDo.
  ///
  /// In pt, this message translates to:
  /// **'Use o link de um vídeo do YouTube.'**
  String get errNotAVideoDo;

  /// No description provided for @errLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Não reconheci o idioma'**
  String get errLanguage;

  /// No description provided for @errLanguageDo.
  ///
  /// In pt, this message translates to:
  /// **'Escolha português ou inglês e tente de novo.'**
  String get errLanguageDo;

  /// No description provided for @errNoNotes.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma nota encontrada'**
  String get errNoNotes;

  /// No description provided for @errNoNotesDo.
  ///
  /// In pt, this message translates to:
  /// **'Confira se a letra é a desta gravação e se há voz cantada no áudio.'**
  String get errNoNotesDo;

  /// No description provided for @errBadNotes.
  ///
  /// In pt, this message translates to:
  /// **'As notas não podem ser salvas assim'**
  String get errBadNotes;

  /// No description provided for @errBadNotesDo.
  ///
  /// In pt, this message translates to:
  /// **'Desfaça a última mudança e tente de novo. ({detail})'**
  String errBadNotesDo(String detail);

  /// No description provided for @errSongBusy.
  ///
  /// In pt, this message translates to:
  /// **'O programa já está trabalhando numa música'**
  String get errSongBusy;

  /// No description provided for @errSongBusyDo.
  ///
  /// In pt, this message translates to:
  /// **'Espere terminar, ou pare, e tente de novo.'**
  String get errSongBusyDo;

  /// No description provided for @errAnalysis.
  ///
  /// In pt, this message translates to:
  /// **'A análise falhou'**
  String get errAnalysis;

  /// No description provided for @errAnalysisDo.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo. ({detail})'**
  String errAnalysisDo(String detail);

  /// No description provided for @critOrder.
  ///
  /// In pt, this message translates to:
  /// **'Ordem da letra\nhear_level|Volume mínimo da voz|x típico|Abaixo disto é silêncio, para cortar a gravação em trechos\nhear_pause|Pausa que separa trechos|s|\nhear_min|Trecho mínimo|s|Trechos de voz mais curtos são ignorados\nhear_join|Juntar trechos próximos|s|Separados por menos que isto viram um só\nhear_max|Trecho máximo|s|A transcrição ouve até 30 s por vez\nhear_cut|Onde cortar um trecho longo||No ponto mais baixo depois desta fração do máximo\nhear_pad|Folga em cada trecho|s|\norder_jump|Preço de sair da ordem|palavras|De pular para outra linha em vez de seguir a escrita\norder_extra|Preço de palavra ouvida fora da letra|palavras|\norder_miss|Preço de palavra da letra não ouvida|palavras|\norder_unlike|Rigor na comparação de palavras||Maior = mais rígido'**
  String get critOrder;

  /// No description provided for @critSyllables.
  ///
  /// In pt, this message translates to:
  /// **'Sílabas\nsyl_moby|Inglês: dicionário Moby||Divide como dicionário de pronúncia (a-lone)\nsyl_plural|Inglês: plural pelo Moby||Palavra que só existe sem o s final divide como a base (a-toms)\nsyl_cmu|Inglês: contagem do CMUdict||Corrige a hifenização pela pronúncia (wan-ted)\nsyl_suffix|Inglês: es, ed, e no fim juntam||O pedaço final sem som de vogal gruda na sílaba anterior\nsyl_left|Mínimo no começo da palavra|letras|Na hifenização\nsyl_right|Mínimo no fim da palavra|letras|Na hifenização'**
  String get critSyllables;

  /// No description provided for @critAlign.
  ///
  /// In pt, this message translates to:
  /// **'Encaixe\nalign_filler|Preço da voz fora da letra||Maior = resiste mais a deixar voz sem letra (gritos, coro)\nalign_loud|Volume para normalizar|x pico|\nalign_chunk|Pedaço de áudio por vez|s|Maior usa mais memória da placa de vídeo\nalign_pad|Sobra em cada pedaço|s|'**
  String get critAlign;

  /// No description provided for @critPitch.
  ///
  /// In pt, this message translates to:
  /// **'Volume e detectores\nvoice_level|Volume mínimo da voz|x típico|Abaixo disto é silêncio\nlevel_window|Janela do volume|amostras|A 16 kHz\nlevel_typical|Volume típico (percentil)|%|\nyin_threshold|Limiar do YIN||Segundo detector. Maior = mais cobertura e mais erro de oitava\nyin_window|Janela do YIN|amostras|A 16 kHz'**
  String get critPitch;

  /// No description provided for @critEdges.
  ///
  /// In pt, this message translates to:
  /// **'Começo e fim\nonset|Adiantar a nota|s|Negativo adianta: a rede marca a letra um pouco depois de a voz começar\ncoda_keep|Consoante final afinada conta||m, n, l cantados entram na altura\ncoda_tone|Tom depois da consoante final||Fração mínima com tom confiável\ncoda_min|Vogal mínima antes da consoante final|s|\nquiet_len|Silêncio que fecha a nota|s|\nquiet_rel|Silêncio relativo|x pico|Volume abaixo desta fração do pico da sílaba também é silêncio\nquiet_after|Vogal mínima antes do silêncio|s|\ndip_db|Volta mais baixa depois de um vale|dB|Voz que volta este tanto mais baixa é voz de fundo. 0 = desligado\ndip_rel|Fundo do vale|x pico|\ndip_window|Janela depois do vale|s|'**
  String get critEdges;

  /// No description provided for @critHeight.
  ///
  /// In pt, this message translates to:
  /// **'Altura\nconf|Certeza mínima do detector||Só pontos com esta certeza entram na altura\nsmooth|Suavização da curva|quadros|Mediana, em quadros de 10 ms\nattack|Ataque ignorado|s|Começo da vogal que não entra na altura\nattack_min|Vogal mínima para ignorar o ataque|s|\nmin_voiced|Afinação mínima na sílaba|s|Com menos tom que isto ela fica sem afinação\nquantile|Quantil da altura||A altura da nota é este quantil dos pontos (0,5 = mediana)\nsnap|Preferência pela escala da música|semitom|Preço de uma nota fora da escala. 0 = sem preferência\nfuse|Fusão dos detectores||A nossa nota, a do SwiftF0 e a do YIN disputam em cada pedaço'**
  String get critHeight;

  /// No description provided for @critSplit.
  ///
  /// In pt, this message translates to:
  /// **'Dividir e juntar\nsplit_cost|Preço por nota extra||Maior = menos divisões\nmin_piece|Duração mínima de cada pedaço|s|\nmin_diff|Diferença mínima entre pedaços|semitom|Vizinhos mais próximos que isto viram um só\nflat|Balanço máximo de um patamar|semitom|O que balança mais é rampa e junta com um vizinho\nmax_join|Salto que nunca junta|semitom|'**
  String get critSplit;

  /// No description provided for @critVibrato.
  ///
  /// In pt, this message translates to:
  /// **'Vibrato\nvibrato|Reconhecer vibrato||Oscilação rápida em volta de uma média vira a média\nvib_min_hz|Frequência mínima|Hz|\nvib_max_hz|Frequência máxima|Hz|\nvib_window|Janela de análise|s|\nvib_cycles|Oscilações mínimas|ciclos|\nvib_share|Parte da oscilação na faixa||Fração da energia entre as duas frequências\nvib_min|Amplitude mínima|semitom|Abaixo disto é ruído do detector\nvib_max|Amplitude máxima|semitom|Acima disto é trinado ou troca de nota'**
  String get critVibrato;

  /// No description provided for @critRepeats.
  ///
  /// In pt, this message translates to:
  /// **'Linhas repetidas\nrep_vote|Votação entre linhas com a mesma melodia||A maioria corrige a nota que destoa\nrep_match|Contorno igual||Fração na mesma nota para duas linhas serem gêmeas\nrep_cover|Contorno com nota nas duas||Fração mínima do tempo\nrep_len|Durações parecidas||Razão mínima entre as durações das duas linhas\nrep_votes|Votos mínimos||Contando a própria linha'**
  String get critRepeats;

  /// No description provided for @critSlides.
  ///
  /// In pt, this message translates to:
  /// **'Deslizes e melisma\nslide_end|Ignorar a saída||A voz que cai ou sobe no fim da nota não entra na altura\nslide_rate|Velocidade mínima do deslize|semitons/s|\nslide_min|Tamanho mínimo do deslize|semitom|\nslide_max|Duração máxima do deslize|s|\nslide_edge|Borda da nota|s|Deslize a menos disto da ponta é entrada ou saída\nmel_len|Melisma: duração mínima|s|Só aparece no editor; não muda as notas\nmel_range|Melisma: faixa mínima de altura|semitons|'**
  String get critSlides;

  /// No description provided for @critFill.
  ///
  /// In pt, this message translates to:
  /// **'Sem afinação\nfill_second|Usar o segundo detector (YIN)||\nfill_conf|Certeza mínima do YIN||\nfill_level|Volume mínimo para o YIN|x mínimo|Fração do volume mínimo da voz\nfill_min|Tom mínimo do YIN na sílaba|s|\nfill_spread|Espalhamento máximo do YIN|semitom|Entre os quartis da altura\nfill_repeat|Copiar de outra repetição da linha||Antes de copiar das vizinhas'**
  String get critFill;

  /// No description provided for @critOctave.
  ///
  /// In pt, this message translates to:
  /// **'Oitava\noct_pair|Vizinhas parecidas|semitom|As duas precisam estar a menos disto uma da outra\noct_tol|Tolerância depois de mudar a oitava|semitom|\noct_far|Distância para suspeitar de oitava|semitom|'**
  String get critOctave;

  /// No description provided for @critFile.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo\nbpm|BPM do arquivo||Resolução do tempo: cada batida vale 15/BPM s (400 = 37,5 ms)'**
  String get critFile;

  /// No description provided for @critReview.
  ///
  /// In pt, this message translates to:
  /// **'Pontos a conferir\nrev_conf|Pouca afinação na sílaba||Certeza abaixo disto vira ponto a conferir\nrev_align|Encaixe incerto||Confiança do encaixe abaixo disto vira ponto a conferir\nrev_bonus|Folga na confiança do encaixe||Somada a ela no cálculo da certeza\nrev_apart|Diferença da outra repetição|semitom|Só oferece opções se a nota diferir mais que isto\nrev_min|Sílaba mínima para ter opções|s|\nrev_low|Opção baixa (percentil)|%|\nrev_high|Opção alta (percentil)|%|\nrev_points|Pontos mínimos para uma opção|quadros|'**
  String get critReview;

  /// No description provided for @edKeyDelete.
  ///
  /// In pt, this message translates to:
  /// **'apagar'**
  String get edKeyDelete;

  /// No description provided for @edKeyUndo.
  ///
  /// In pt, this message translates to:
  /// **'desfazer'**
  String get edKeyUndo;

  /// No description provided for @edKeyRedo.
  ///
  /// In pt, this message translates to:
  /// **'refazer'**
  String get edKeyRedo;
}

class _TextsDelegate extends LocalizationsDelegate<Texts> {
  const _TextsDelegate();

  @override
  Future<Texts> load(Locale locale) {
    return SynchronousFuture<Texts>(lookupTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'nl',
    'pl',
    'pt',
    'ru',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_TextsDelegate old) => false;
}

Texts lookupTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return TextsDe();
    case 'en':
      return TextsEn();
    case 'es':
      return TextsEs();
    case 'fr':
      return TextsFr();
    case 'it':
      return TextsIt();
    case 'nl':
      return TextsNl();
    case 'pl':
      return TextsPl();
    case 'pt':
      return TextsPt();
    case 'ru':
      return TextsRu();
    case 'uk':
      return TextsUk();
  }

  throw FlutterError(
    'Texts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
