; Receita do Inno Setup 6: gera dist\Kara-o-que-Setup.exe. Use installer\build.ps1.
#ifndef AppVer
  #error Passe a versao: ISCC /DAppVer=0.8.0 kara-o-que.iss
#endif

; Ultimate Vocal Remover (opcional, baixado do site oficial durante a instalacao). Para usar uma
; versao nova: trocar UvrVer e os tamanhos/SHA-256 em UvrFiles (estao na pagina de releases) e conferir
; que o canal do processo filho (koq-prep, live.rs) ainda abre.
#define UvrVer "6.0.2"
#define UvrBase "https://github.com/Anjok07/ultimatevocalremovergui/releases/download/v" + UvrVer + "/"
#define UvrName "Ultimate Vocal Remover"
#define Release "..\app\build\windows\x64\runner\Release"

[Setup]
; NUNCA mude o AppId: e por ele que uma versao nova substitui a antiga. E outro programa que o
; Karaoke 1.x (Python): os dois podem ficar instalados juntos.
AppId={{AB41F235-B5B6-40C4-B706-E842C0C27888}
AppName=Kara-o-que?
AppVersion={#AppVer}
AppPublisher=ContinenteCNC
AppPublisherURL=https://github.com/ContinenteCNC/kara-o-que-app
; instala so para o usuario atual: nao pede senha de administrador
PrivilegesRequired=lowest
DefaultDirName={autopf}\Kara-o-que
DefaultGroupName=Kara-o-que
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
SetupIconFile=..\app\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\kara_o_que.exe
UninstallDisplayName=Kara-o-que?
OutputDir=..\dist
OutputBaseFilename=Kara-o-que-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; pergunta o idioma ao abrir (ja marcado o do Windows); ele vira o idioma inicial do programa
ShowLanguageDialog=yes

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "it"; MessagesFile: "compiler:Languages\Italian.isl"
Name: "nl"; MessagesFile: "compiler:Languages\Dutch.isl"
Name: "pl"; MessagesFile: "compiler:Languages\Polish.isl"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "uk"; MessagesFile: "compiler:Languages\Ukrainian.isl"

; Os idiomas do programa (app/lib/l10n). Idioma novo: mais uma linha acima e as mensagens
; abaixo, com o LangCode igual ao do .arb.
[CustomMessages]
ptbr.LangCode=pt
en.LangCode=en
ptbr.UvrTitle=Ultimate Vocal Remover 6 (opcional)
en.UvrTitle=Ultimate Vocal Remover 6 (optional)
ptbr.UvrSub=Programa gratuito que separa a voz do instrumental
en.UvrSub=Free program that separates the voice from the instrumental
ptbr.UvrDown=Baixando o Ultimate Vocal Remover 6
en.UvrDown=Downloading Ultimate Vocal Remover 6
ptbr.UvrDownSub=Pode demorar. Se parar ou falhar, o Kara-o-que é instalado do mesmo jeito.
en.UvrDownSub=This may take a while. If it stops or fails, Kara-o-que is installed anyway.
ptbr.UvrInst=Instalando o Ultimate Vocal Remover 6
en.UvrInst=Installing Ultimate Vocal Remover 6
ptbr.UvrInstSub=Siga a janela do instalador do UVR. Depois o Kara-o-que continua aqui.
en.UvrInstSub=Follow the UVR installer window. Kara-o-que then continues here.
ptbr.UvrWhy=O Kara-o-que usa o UVR para preparar músicas novas (Adicionar músicas) e para mudar o tom. Para cantar ele não é necessário.
en.UvrWhy=Kara-o-que uses UVR to prepare new songs (Add songs) and to change the key. It is not needed for singing.
ptbr.GpuNone=não identificada
en.GpuNone=not identified
ptbr.UvrGpu=Baixe a versão compatível com a sua placa de vídeo. Placa deste computador: %1. A versão indicada já está marcada.
en.UvrGpu=Download the version that matches your graphics card. This computer's card: %1. The suggested version is already selected.
ptbr.UvrOpt0=NVIDIA GTX 900 até RTX 40, ou sem placa compatível (1,7 GB)
en.UvrOpt0=NVIDIA GTX 900 to RTX 40, or no compatible card (1.7 GB)
ptbr.UvrOpt1=NVIDIA RTX 50 (1,9 GB)
en.UvrOpt1=NVIDIA RTX 50 (1.9 GB)
ptbr.UvrOpt2=AMD Radeon RX 7000 ou RX 9000 (3 GB)
en.UvrOpt2=AMD Radeon RX 7000 or RX 9000 (3 GB)
ptbr.UvrOpt3=AMD Radeon RX 400 até RX 6000, ou Intel Arc (0,3 GB)
en.UvrOpt3=AMD Radeon RX 400 to RX 6000, or Intel Arc (0.3 GB)
ptbr.UvrDoubt=Na dúvida, use a primeira: sem placa compatível ela usa o processador, bem mais devagar. Depois de instalado, o UVR ocupa vários GB.
en.UvrDoubt=If in doubt, use the first one: without a compatible card it uses the processor, much more slowly. Once installed, UVR takes up several GB.
ptbr.UvrHave=O Ultimate Vocal Remover 6 já está instalado
en.UvrHave=Ultimate Vocal Remover 6 is already installed
ptbr.UvrAlso=Instalar também o Ultimate Vocal Remover 6
en.UvrAlso=Also install Ultimate Vocal Remover 6
ptbr.UvrNoSpace=falta espaço no disco para o download
en.UvrNoSpace=not enough disk space for the download
ptbr.UvrAbort=o download foi cancelado
en.UvrAbort=the download was cancelled
ptbr.UvrFail=o download falhou (confira a internet)
en.UvrFail=the download failed (check your internet connection)
ptbr.UvrWaiting=Aguardando o instalador do UVR terminar...
en.UvrWaiting=Waiting for the UVR installer to finish...
ptbr.UvrUnfinished=a instalação do UVR não foi concluída
en.UvrUnfinished=the UVR installation was not completed
ptbr.UvrMissing=O Ultimate Vocal Remover 6 não foi instalado:%n%1%n%nO Kara-o-que será instalado normalmente e vai mostrar onde baixar o UVR.
ptbr.AppClosing=Fechando o Kara-o-que...
ptbr.AppClosingSub=Em seguida a versão nova é instalada.
en.UvrMissing=Ultimate Vocal Remover 6 was not installed:%n%1%n%nKara-o-que will be installed normally and will show where to download UVR.
en.AppClosing=Closing Kara-o-que...
en.AppClosingSub=The new version is installed next.
es.LangCode=es
es.UvrTitle=Ultimate Vocal Remover 6 (opcional)
es.UvrSub=Programa gratuito que separa la voz del instrumental
es.UvrDown=Descargando Ultimate Vocal Remover 6
es.UvrDownSub=Puede tardar. Si se detiene o falla, Kara-o-que se instala igualmente.
es.UvrInst=Instalando Ultimate Vocal Remover 6
es.UvrInstSub=Sigue la ventana del instalador de UVR. Después Kara-o-que continúa aquí.
es.UvrWhy=Kara-o-que usa UVR para preparar canciones nuevas (Añadir canciones) y para cambiar el tono. Para cantar no hace falta.
es.GpuNone=no identificada
es.UvrGpu=Descarga la versión compatible con tu tarjeta gráfica. Tarjeta de este equipo: %1. La versión indicada ya está marcada.
es.UvrOpt0=NVIDIA GTX 900 a RTX 40, o sin tarjeta compatible (1,7 GB)
es.UvrOpt1=NVIDIA RTX 50 (1,9 GB)
es.UvrOpt2=AMD Radeon RX 7000 o RX 9000 (3 GB)
es.UvrOpt3=AMD Radeon RX 400 a RX 6000, o Intel Arc (0,3 GB)
es.UvrDoubt=En caso de duda, usa la primera: sin tarjeta compatible usa el procesador, mucho más despacio. Una vez instalado, UVR ocupa varios GB.
es.UvrHave=Ultimate Vocal Remover 6 ya está instalado
es.UvrAlso=Instalar también Ultimate Vocal Remover 6
es.UvrNoSpace=falta espacio en el disco para la descarga
es.UvrAbort=la descarga se canceló
es.UvrFail=la descarga falló (comprueba la conexión a internet)
es.UvrWaiting=Esperando a que termine el instalador de UVR...
es.UvrUnfinished=la instalación de UVR no se completó
es.UvrMissing=Ultimate Vocal Remover 6 no se instaló:%n%1%n%nKara-o-que se instalará normalmente y mostrará dónde descargar UVR.
es.AppClosing=Cerrando Kara-o-que...
es.AppClosingSub=A continuación se instala la versión nueva.
fr.LangCode=fr
fr.UvrTitle=Ultimate Vocal Remover 6 (facultatif)
fr.UvrSub=Programme gratuit qui sépare la voix de l'instrumental
fr.UvrDown=Téléchargement d'Ultimate Vocal Remover 6
fr.UvrDownSub=Cela peut être long. En cas d'arrêt ou d'échec, Kara-o-que est installé quand même.
fr.UvrInst=Installation d'Ultimate Vocal Remover 6
fr.UvrInstSub=Suis la fenêtre d'installation d'UVR. Kara-o-que continue ensuite ici.
fr.UvrWhy=Kara-o-que utilise UVR pour préparer de nouvelles chansons (Ajouter des chansons) et pour changer la tonalité. Il n'est pas nécessaire pour chanter.
fr.GpuNone=non identifiée
fr.UvrGpu=Télécharge la version adaptée à ta carte graphique. Carte de cet ordinateur : %1. La version conseillée est déjà cochée.
fr.UvrOpt0=NVIDIA GTX 900 à RTX 40, ou sans carte compatible (1,7 Go)
fr.UvrOpt1=NVIDIA RTX 50 (1,9 Go)
fr.UvrOpt2=AMD Radeon RX 7000 ou RX 9000 (3 Go)
fr.UvrOpt3=AMD Radeon RX 400 à RX 6000, ou Intel Arc (0,3 Go)
fr.UvrDoubt=En cas de doute, prends la première : sans carte compatible, elle utilise le processeur, bien plus lentement. Une fois installé, UVR occupe plusieurs Go.
fr.UvrHave=Ultimate Vocal Remover 6 est déjà installé
fr.UvrAlso=Installer aussi Ultimate Vocal Remover 6
fr.UvrNoSpace=pas assez de place sur le disque pour le téléchargement
fr.UvrAbort=le téléchargement a été annulé
fr.UvrFail=le téléchargement a échoué (vérifie la connexion internet)
fr.UvrWaiting=En attente de la fin de l'installation d'UVR...
fr.UvrUnfinished=l'installation d'UVR n'a pas été terminée
fr.UvrMissing=Ultimate Vocal Remover 6 n'a pas été installé :%n%1%n%nKara-o-que sera installé normalement et indiquera où télécharger UVR.
fr.AppClosing=Fermeture de Kara-o-que...
fr.AppClosingSub=La nouvelle version est installée ensuite.
de.LangCode=de
de.UvrTitle=Ultimate Vocal Remover 6 (optional)
de.UvrSub=Kostenloses Programm, das die Stimme vom Instrumental trennt
de.UvrDown=Ultimate Vocal Remover 6 wird heruntergeladen
de.UvrDownSub=Das kann dauern. Bei Abbruch oder Fehler wird Kara-o-que trotzdem installiert.
de.UvrInst=Ultimate Vocal Remover 6 wird installiert
de.UvrInstSub=Folge dem Fenster des UVR-Installers. Danach geht es hier mit Kara-o-que weiter.
de.UvrWhy=Kara-o-que nutzt UVR, um neue Lieder vorzubereiten (Lieder hinzufügen) und die Tonart zu ändern. Zum Singen ist es nicht nötig.
de.GpuNone=nicht erkannt
de.UvrGpu=Lade die Version herunter, die zu deiner Grafikkarte passt. Karte dieses Computers: %1. Die empfohlene Version ist schon markiert.
de.UvrOpt0=NVIDIA GTX 900 bis RTX 40, oder keine passende Karte (1,7 GB)
de.UvrOpt1=NVIDIA RTX 50 (1,9 GB)
de.UvrOpt2=AMD Radeon RX 7000 oder RX 9000 (3 GB)
de.UvrOpt3=AMD Radeon RX 400 bis RX 6000, oder Intel Arc (0,3 GB)
de.UvrDoubt=Im Zweifel die erste nehmen: ohne passende Karte nutzt sie den Prozessor, deutlich langsamer. Installiert belegt UVR mehrere GB.
de.UvrHave=Ultimate Vocal Remover 6 ist bereits installiert
de.UvrAlso=Auch Ultimate Vocal Remover 6 installieren
de.UvrNoSpace=zu wenig Speicherplatz für den Download
de.UvrAbort=der Download wurde abgebrochen
de.UvrFail=der Download ist fehlgeschlagen (Internetverbindung prüfen)
de.UvrWaiting=Warten auf das Ende des UVR-Installers...
de.UvrUnfinished=die UVR-Installation wurde nicht abgeschlossen
de.UvrMissing=Ultimate Vocal Remover 6 wurde nicht installiert:%n%1%n%nKara-o-que wird normal installiert und zeigt, wo man UVR herunterladen kann.
de.AppClosing=Kara-o-que wird geschlossen...
de.AppClosingSub=Danach wird die neue Version installiert.
it.LangCode=it
it.UvrTitle=Ultimate Vocal Remover 6 (facoltativo)
it.UvrSub=Programma gratuito che separa la voce dalla base
it.UvrDown=Download di Ultimate Vocal Remover 6
it.UvrDownSub=Può richiedere tempo. Se si ferma o non riesce, Kara-o-que viene installato comunque.
it.UvrInst=Installazione di Ultimate Vocal Remover 6
it.UvrInstSub=Segui la finestra del programma di installazione di UVR. Poi Kara-o-que continua qui.
it.UvrWhy=Kara-o-que usa UVR per preparare nuove canzoni (Aggiungi canzoni) e per cambiare la tonalità. Per cantare non serve.
it.GpuNone=non identificata
it.UvrGpu=Scarica la versione adatta alla tua scheda video. Scheda di questo computer: %1. La versione consigliata è già selezionata.
it.UvrOpt0=NVIDIA da GTX 900 a RTX 40, o nessuna scheda compatibile (1,7 GB)
it.UvrOpt1=NVIDIA RTX 50 (1,9 GB)
it.UvrOpt2=AMD Radeon RX 7000 o RX 9000 (3 GB)
it.UvrOpt3=AMD Radeon da RX 400 a RX 6000, o Intel Arc (0,3 GB)
it.UvrDoubt=Nel dubbio usa la prima: senza scheda compatibile usa il processore, molto più lentamente. Una volta installato, UVR occupa vari GB.
it.UvrHave=Ultimate Vocal Remover 6 è già installato
it.UvrAlso=Installa anche Ultimate Vocal Remover 6
it.UvrNoSpace=spazio su disco insufficiente per il download
it.UvrAbort=il download è stato annullato
it.UvrFail=il download non è riuscito (controlla la connessione internet)
it.UvrWaiting=In attesa che finisca l'installazione di UVR...
it.UvrUnfinished=l'installazione di UVR non è stata completata
it.UvrMissing=Ultimate Vocal Remover 6 non è stato installato:%n%1%n%nKara-o-que sarà installato normalmente e mostrerà dove scaricare UVR.
it.AppClosing=Chiusura di Kara-o-que...
it.AppClosingSub=Subito dopo viene installata la nuova versione.
nl.LangCode=nl
nl.UvrTitle=Ultimate Vocal Remover 6 (optioneel)
nl.UvrSub=Gratis programma dat de zang van de instrumentale muziek scheidt
nl.UvrDown=Ultimate Vocal Remover 6 downloaden
nl.UvrDownSub=Dit kan even duren. Als het stopt of mislukt, wordt Kara-o-que toch geïnstalleerd.
nl.UvrInst=Ultimate Vocal Remover 6 installeren
nl.UvrInstSub=Volg het venster van het UVR-installatieprogramma. Daarna gaat Kara-o-que hier verder.
nl.UvrWhy=Kara-o-que gebruikt UVR om nieuwe nummers voor te bereiden (Nummers toevoegen) en om de toonsoort te wijzigen. Om te zingen is het niet nodig.
nl.GpuNone=niet herkend
nl.UvrGpu=Download de versie die bij je videokaart past. Kaart van deze computer: %1. De aanbevolen versie is al geselecteerd.
nl.UvrOpt0=NVIDIA GTX 900 tot RTX 40, of geen geschikte kaart (1,7 GB)
nl.UvrOpt1=NVIDIA RTX 50 (1,9 GB)
nl.UvrOpt2=AMD Radeon RX 7000 of RX 9000 (3 GB)
nl.UvrOpt3=AMD Radeon RX 400 tot RX 6000, of Intel Arc (0,3 GB)
nl.UvrDoubt=Kies bij twijfel de eerste: zonder geschikte kaart gebruikt die de processor, veel langzamer. Eenmaal geïnstalleerd neemt UVR meerdere GB in.
nl.UvrHave=Ultimate Vocal Remover 6 is al geïnstalleerd
nl.UvrAlso=Ook Ultimate Vocal Remover 6 installeren
nl.UvrNoSpace=te weinig schijfruimte voor de download
nl.UvrAbort=de download is geannuleerd
nl.UvrFail=de download is mislukt (controleer de internetverbinding)
nl.UvrWaiting=Wachten tot het UVR-installatieprogramma klaar is...
nl.UvrUnfinished=de installatie van UVR is niet voltooid
nl.UvrMissing=Ultimate Vocal Remover 6 is niet geïnstalleerd:%n%1%n%nKara-o-que wordt gewoon geïnstalleerd en laat zien waar je UVR kunt downloaden.
nl.AppClosing=Kara-o-que wordt gesloten...
nl.AppClosingSub=Daarna wordt de nieuwe versie geïnstalleerd.
pl.LangCode=pl
pl.UvrTitle=Ultimate Vocal Remover 6 (opcjonalnie)
pl.UvrSub=Darmowy program, który oddziela głos od podkładu
pl.UvrDown=Pobieranie Ultimate Vocal Remover 6
pl.UvrDownSub=Może to potrwać. W razie przerwania lub błędu Kara-o-que i tak zostanie zainstalowane.
pl.UvrInst=Instalowanie Ultimate Vocal Remover 6
pl.UvrInstSub=Postępuj zgodnie z oknem instalatora UVR. Potem Kara-o-que będzie kontynuowane tutaj.
pl.UvrWhy=Kara-o-que używa UVR do przygotowania nowych piosenek (Dodaj piosenki) i do zmiany tonacji. Do śpiewania nie jest potrzebny.
pl.GpuNone=nie rozpoznano
pl.UvrGpu=Pobierz wersję pasującą do twojej karty graficznej. Karta tego komputera: %1. Zalecana wersja jest już zaznaczona.
pl.UvrOpt0=NVIDIA od GTX 900 do RTX 40 lub brak zgodnej karty (1,7 GB)
pl.UvrOpt1=NVIDIA RTX 50 (1,9 GB)
pl.UvrOpt2=AMD Radeon RX 7000 lub RX 9000 (3 GB)
pl.UvrOpt3=AMD Radeon od RX 400 do RX 6000 lub Intel Arc (0,3 GB)
pl.UvrDoubt=W razie wątpliwości wybierz pierwszą: bez zgodnej karty używa procesora, dużo wolniej. Po instalacji UVR zajmuje kilka GB.
pl.UvrHave=Ultimate Vocal Remover 6 jest już zainstalowany
pl.UvrAlso=Zainstaluj też Ultimate Vocal Remover 6
pl.UvrNoSpace=za mało miejsca na dysku na pobranie
pl.UvrAbort=pobieranie zostało anulowane
pl.UvrFail=pobieranie nie powiodło się (sprawdź połączenie z internetem)
pl.UvrWaiting=Oczekiwanie na zakończenie instalatora UVR...
pl.UvrUnfinished=instalacja UVR nie została ukończona
pl.UvrMissing=Ultimate Vocal Remover 6 nie został zainstalowany:%n%1%n%nKara-o-que zostanie zainstalowane normalnie i pokaże, skąd pobrać UVR.
pl.AppClosing=Zamykanie Kara-o-que...
pl.AppClosingSub=Następnie zostanie zainstalowana nowa wersja.
ru.LangCode=ru
ru.UvrTitle=Ultimate Vocal Remover 6 (необязательно)
ru.UvrSub=Бесплатная программа, которая отделяет голос от минусовки
ru.UvrDown=Скачивание Ultimate Vocal Remover 6
ru.UvrDownSub=Это может занять время. При остановке или ошибке Kara-o-que всё равно установится.
ru.UvrInst=Установка Ultimate Vocal Remover 6
ru.UvrInstSub=Следуйте указаниям в окне установщика UVR. Затем установка Kara-o-que продолжится здесь.
ru.UvrWhy=Kara-o-que использует UVR для подготовки новых песен (Добавить песни) и для смены тональности. Для пения он не нужен.
ru.GpuNone=не определена
ru.UvrGpu=Скачайте версию, подходящую для вашей видеокарты. Видеокарта этого компьютера: %1. Рекомендуемая версия уже отмечена.
ru.UvrOpt0=NVIDIA от GTX 900 до RTX 40 или нет подходящей карты (1,7 ГБ)
ru.UvrOpt1=NVIDIA RTX 50 (1,9 ГБ)
ru.UvrOpt2=AMD Radeon RX 7000 или RX 9000 (3 ГБ)
ru.UvrOpt3=AMD Radeon от RX 400 до RX 6000 или Intel Arc (0,3 ГБ)
ru.UvrDoubt=Если сомневаетесь, выберите первую: без подходящей карты она использует процессор, гораздо медленнее. После установки UVR занимает несколько ГБ.
ru.UvrHave=Ultimate Vocal Remover 6 уже установлен
ru.UvrAlso=Установить также Ultimate Vocal Remover 6
ru.UvrNoSpace=не хватает места на диске для скачивания
ru.UvrAbort=скачивание отменено
ru.UvrFail=скачивание не удалось (проверьте подключение к интернету)
ru.UvrWaiting=Ожидание завершения установщика UVR...
ru.UvrUnfinished=установка UVR не была завершена
ru.UvrMissing=Ultimate Vocal Remover 6 не был установлен:%n%1%n%nKara-o-que установится как обычно и покажет, где скачать UVR.
ru.AppClosing=Закрытие Kara-o-que...
ru.AppClosingSub=Затем будет установлена новая версия.
uk.LangCode=uk
uk.UvrTitle=Ultimate Vocal Remover 6 (необов'язково)
uk.UvrSub=Безкоштовна програма, яка відділяє голос від мінусовки
uk.UvrDown=Завантаження Ultimate Vocal Remover 6
uk.UvrDownSub=Це може тривати довго. У разі зупинки або помилки Kara-o-que все одно встановиться.
uk.UvrInst=Встановлення Ultimate Vocal Remover 6
uk.UvrInstSub=Дотримуйтеся вказівок у вікні інсталятора UVR. Потім встановлення Kara-o-que продовжиться тут.
uk.UvrWhy=Kara-o-que використовує UVR для підготовки нових пісень (Додати пісні) і для зміни тональності. Для співу він не потрібен.
uk.GpuNone=не визначена
uk.UvrGpu=Завантажте версію, що підходить для вашої відеокарти. Відеокарта цього комп'ютера: %1. Рекомендовану версію вже позначено.
uk.UvrOpt0=NVIDIA від GTX 900 до RTX 40 або немає сумісної карти (1,7 ГБ)
uk.UvrOpt1=NVIDIA RTX 50 (1,9 ГБ)
uk.UvrOpt2=AMD Radeon RX 7000 або RX 9000 (3 ГБ)
uk.UvrOpt3=AMD Radeon від RX 400 до RX 6000 або Intel Arc (0,3 ГБ)
uk.UvrDoubt=Якщо сумніваєтеся, виберіть першу: без сумісної карти вона використовує процесор, значно повільніше. Після встановлення UVR займає кілька ГБ.
uk.UvrHave=Ultimate Vocal Remover 6 уже встановлено
uk.UvrAlso=Встановити також Ultimate Vocal Remover 6
uk.UvrNoSpace=бракує місця на диску для завантаження
uk.UvrAbort=завантаження скасовано
uk.UvrFail=завантаження не вдалося (перевірте з'єднання з інтернетом)
uk.UvrWaiting=Очікування завершення інсталятора UVR...
uk.UvrUnfinished=встановлення UVR не було завершено
uk.UvrMissing=Ultimate Vocal Remover 6 не встановлено:%n%1%n%nKara-o-que встановиться як зазвичай і покаже, де завантажити UVR.
uk.AppClosing=Закриття Kara-o-que...
uk.AppClosingSub=Потім буде встановлено нову версію.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; atualizacao: tira os arquivos da versao anterior (dados do usuario nao ficam aqui)
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#Release}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\LICENSE"; DestDir: "{app}\licencas"; DestName: "LICENSE.txt"; Flags: ignoreversion
Source: "..\THIRD_PARTY.md"; DestDir: "{app}\licencas"; Flags: ignoreversion
Source: "licenses\*"; DestDir: "{app}\licencas"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Kara-o-que"; Filename: "{app}\kara_o_que.exe"
Name: "{autodesktop}\Kara-o-que"; Filename: "{app}\kara_o_que.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\kara_o_que.exe"; Description: "{cm:LaunchProgram,Kara-o-que}"; Flags: nowait postinstall skipifsilent

; Desinstalar tira so o programa. Cantores, notas e configuracoes (%APPDATA%\Kara-o-que), gravacoes e
; musicas (Documentos\Kara-o-que) ficam.

[Code]
var
  UvrPage: TWizardPage;
  UvrCheck: TNewCheckBox;
  UvrOpt: array[0..3] of TNewRadioButton;
  UvrDownload: TDownloadWizardPage;
  UvrWait: TOutputProgressWizardPage;
  UvrTried: Boolean;
  AppWait: TOutputProgressWizardPage;

function FindWindowEx(Parent, After: HWND; ClassName: Cardinal; Title: String): HWND;
  external 'FindWindowExW@user32.dll stdcall';
function GetWindowThreadProcessId(Wnd: HWND; var Process: Cardinal): Cardinal;
  external 'GetWindowThreadProcessId@user32.dll stdcall';
function SendMessageTimeout(Wnd: HWND; Msg, W, L, Flags, Timeout: Cardinal; var Res: Cardinal): Integer;
  external 'SendMessageTimeoutW@user32.dll stdcall';
function GetTickCount: Cardinal;
  external 'GetTickCount@kernel32.dll stdcall';

function UvrInRoot(Root: Integer): Boolean;
var
  Names: TArrayOfString;
  I: Integer;
  Key, Name, Dir: String;
begin
  Result := False;
  Key := 'Software\Microsoft\Windows\CurrentVersion\Uninstall';
  if not RegGetSubkeyNames(Root, Key, Names) then
    Exit;
  for I := 0 to GetArrayLength(Names) - 1 do
    if RegQueryStringValue(Root, Key + '\' + Names[I], 'DisplayName', Name)
       and (Pos('{#UvrName}', Name) = 1)
       and RegQueryStringValue(Root, Key + '\' + Names[I], 'InstallLocation', Dir)
       and FileExists(AddBackslash(Dir) + 'UVR_CLI.exe') then
      Result := True;
end;

{ mesma busca de koq-platform (uvr_dir) }
function UvrInstalled: Boolean;
begin
  Result := UvrInRoot(HKCU) or UvrInRoot(HKLM64)
    or FileExists(ExpandConstant('{localappdata}\Programs\{#UvrName} 6\UVR_CLI.exe'));
end;

function GpuNames: String;
var
  Locator, Service, Cards, Card: Variant;
  I: Integer;
begin
  Result := '';
  try
    Locator := CreateOleObject('WbemScripting.SWbemLocator');
    Service := Locator.ConnectServer('.', 'root\CIMV2');
    Cards := Service.ExecQuery('SELECT Name FROM Win32_VideoController');
    for I := 0 to Cards.Count - 1 do
    begin
      if Result <> '' then
        Result := Result + '; ';
      Card := Cards.ItemIndex(I);
      Result := Result + Card.Name;
    end;
  except
    Log('Placa de video: ' + GetExceptionMessage);
  end;
end;

function HasAny(const Text, List: String): Boolean;
var
  Parts: TArrayOfString;
  I: Integer;
begin
  Result := False;
  Parts := StringSplit(List, [','], stExcludeEmpty);
  for I := 0 to GetArrayLength(Parts) - 1 do
    if Pos(Parts[I], Uppercase(Text)) > 0 then
      Result := True;
end;

{ 0 = NVIDIA ate RTX 40 ou nenhuma, 1 = RTX 50, 2 = AMD RX 7000/9000, 3 = DirectML }
function SuggestUvr(const Gpu: String): Integer;
begin
  Result := 0;
  if HasAny(Gpu, 'RTX 5050,RTX 5060,RTX 5070,RTX 5080,RTX 5090') then
    Result := 1
  else if HasAny(Gpu, 'NVIDIA') then
    Result := 0
  else if HasAny(Gpu, 'RX 76,RX 77,RX 78,RX 79,RX 90') then
    Result := 2
  else if HasAny(Gpu, 'RX 4,RX 5,RX 6,INTEL(R) ARC') then
    Result := 3;
end;

procedure UvrCheckClick(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to 3 do
    UvrOpt[I].Enabled := UvrCheck.Enabled and UvrCheck.Checked;
end;

function AddText(const Text: String; Top: Integer): Integer;
var
  L: TNewStaticText;
begin
  L := TNewStaticText.Create(UvrPage);
  L.Parent := UvrPage.Surface;
  L.AutoSize := False;
  L.WordWrap := True;
  L.SetBounds(0, Top, UvrPage.SurfaceWidth, ScaleY(13));
  L.Caption := Text;
  L.AdjustHeight;
  Result := Top + L.Height;
end;

procedure InitializeWizard;
var
  Labels: array[0..3] of String;
  Gpu: String;
  I, Y: Integer;
begin
  UvrPage := CreateCustomPage(wpSelectTasks, CustomMessage('UvrTitle'),
    CustomMessage('UvrSub'));
  UvrDownload := CreateDownloadPage(CustomMessage('UvrDown'),
    CustomMessage('UvrDownSub'), nil);
  UvrDownload.ShowBaseNameInsteadOfUrl := True;
  UvrWait := CreateOutputProgressPage(CustomMessage('UvrInst'),
    CustomMessage('UvrInstSub'));
  AppWait := CreateOutputProgressPage(CustomMessage('AppClosing'),
    CustomMessage('AppClosingSub'));

  Y := AddText(CustomMessage('UvrWhy'), 0) + ScaleY(8);
  UvrCheck := TNewCheckBox.Create(UvrPage);
  UvrCheck.Parent := UvrPage.Surface;
  UvrCheck.SetBounds(0, Y, UvrPage.SurfaceWidth, ScaleY(17));
  UvrCheck.OnClick := @UvrCheckClick;
  Y := Y + ScaleY(25);

  Gpu := GpuNames;
  if Gpu = '' then
    Gpu := CustomMessage('GpuNone');
  Y := AddText(FmtMessage(CustomMessage('UvrGpu'), [Gpu]), Y) + ScaleY(6);

  Labels[0] := CustomMessage('UvrOpt0');
  Labels[1] := CustomMessage('UvrOpt1');
  Labels[2] := CustomMessage('UvrOpt2');
  Labels[3] := CustomMessage('UvrOpt3');
  for I := 0 to 3 do
  begin
    UvrOpt[I] := TNewRadioButton.Create(UvrPage);
    UvrOpt[I].Parent := UvrPage.Surface;
    UvrOpt[I].SetBounds(ScaleX(16), Y, UvrPage.SurfaceWidth - ScaleX(16), ScaleY(17));
    UvrOpt[I].Caption := Labels[I];
    Y := Y + ScaleY(20);
  end;
  UvrOpt[SuggestUvr(Gpu)].Checked := True;
  AddText(CustomMessage('UvrDoubt'), Y + ScaleY(4));

  if UvrInstalled then
  begin
    UvrCheck.Caption := CustomMessage('UvrHave');
    UvrCheck.Checked := False;
    UvrCheck.Enabled := False;
  end
  else
  begin
    UvrCheck.Caption := CustomMessage('UvrAlso');
    UvrCheck.Checked := True;
  end;
  UvrCheckClick(nil);
end;

function WantUvr: Boolean;
begin
  Result := UvrCheck.Enabled and UvrCheck.Checked and not WizardSilent;
end;

procedure AddUvr(const Name, Hash: String);
begin
  UvrDownload.Add('{#UvrBase}' + Name, Name, Hash);
end;

{ Poe na lista os arquivos da versao escolhida; devolve o .exe a abrir e o tamanho em MB }
function UvrFiles(var SizeMB: Integer): String;
begin
  UvrDownload.Clear;
  if UvrOpt[1].Checked then
  begin
    Result := 'UVR_v{#UvrVer}_RTX50_setup.exe';
    SizeMB := 1885;
    AddUvr(Result, 'bfb928d6c6235072845b9a26fac4ff4991d6ef61560ddca97836696f77fa6f76');
    AddUvr('UVR_v{#UvrVer}_RTX50_setup-1.bin', '6662eead9b1b9e7967ece424509d32713a293cc19062a4294f775c123df47bbf');
  end
  else if UvrOpt[2].Checked then
  begin
    Result := 'UVR_v{#UvrVer}_AMD_setup.exe';
    SizeMB := 3012;
    AddUvr(Result, 'd996e7a3fa4b7e257529047930693b7b8b16f384712f5d8a49b149eb7fc94a60');
    AddUvr('UVR_v{#UvrVer}_AMD_setup-1.bin', '61cd0aaa2a0b9dd38ddcd75480ed9c313618f0e7897c3927ac5876d2ad6f1169');
    AddUvr('UVR_v{#UvrVer}_AMD_setup-2.bin', '594eef26ed761e17f241325d3855eaa6a352b04a3f879341b76146c0fb20c961');
  end
  else if UvrOpt[3].Checked then
  begin
    Result := 'UVR_v{#UvrVer}_DirectML_setup.exe';
    SizeMB := 333;
    AddUvr(Result, 'b4f052a7f18280333319eea62ba2c530669333ab4370e99a2653fbf8b066be1d');
  end
  else
  begin
    Result := 'UVR_v{#UvrVer}_setup.exe';
    SizeMB := 1740;
    AddUvr(Result, '19de993f43bcc4a2440be0e65e5b334ce8a4a1de603c19b8c8244ee42d4990b0');
  end;
end;

{ Baixa e abre o instalador do UVR. Devolve '' ou o motivo de nao ter dado. }
function GetUvr: String;
var
  Exe: String;
  SizeMB, Code: Integer;
  Free, Total: Int64;
  Done: Boolean;
begin
  Result := '';
  Exe := UvrFiles(SizeMB);
  if GetSpaceOnDisk64(ExpandConstant('{tmp}'), Free, Total) and (Free div 1048576 < SizeMB + 200) then
  begin
    Result := CustomMessage('UvrNoSpace');
    Exit;
  end;
  UvrDownload.Show;
  try
    try
      UvrDownload.Download;
    except
      if UvrDownload.AbortedByUser then
        Result := CustomMessage('UvrAbort')
      else
      begin
        Log('UVR: ' + GetExceptionMessage);
        Result := CustomMessage('UvrFail');
      end;
      Exit;
    end;
  finally
    UvrDownload.Hide;
  end;
  UvrWait.SetText(CustomMessage('UvrWaiting'), '');
  UvrWait.Show;
  try
    Done := ShellExec('', ExpandConstant('{tmp}\') + Exe, '', '', SW_SHOWNORMAL,
                      ewWaitUntilTerminated, Code);
  finally
    UvrWait.Hide;
  end;
  if not Done then
    Result := SysErrorMessage(Code)
  else if not UvrInstalled then
    Result := CustomMessage('UvrUnfinished');
end;

const
  JustCount = 0;
  AskToClose = 1;
  EndStuck = 2;

{ A janela do programa que e deste processo: outra copia aberta tem o mesmo titulo. 0 = nenhuma. }
function WindowOf(Process: Cardinal): HWND;
var
  Owner: Cardinal;
begin
  Result := 0;
  repeat
    Result := FindWindowEx(0, Result, 0, 'Kara-o-que?');
    Owner := 0;
    if Result <> 0 then
      GetWindowThreadProcessId(Result, Owner);
  until (Result = 0) or (Owner = Process);
end;

{ Quantos processos do programa instalado nesta pasta (nunca outra copia dele) estao abertos.
  AskToClose: pede a cada um, como o X da janela. EndStuck: encerra os que nao tem janela ou nao respondem
  (IsHungAppWindow nao serve: medido, nao percebe um processo suspenso). }
function AppProcesses(What: Integer): Integer;
var
  Locator, Service, List, One: Variant;
  Path: String;
  Process, Answer: Cardinal;
  Window: HWND;
  I: Integer;
begin
  Result := 0;
  Path := ExpandConstant('{app}\kara_o_que.exe');
  StringChangeEx(Path, '\', '\\', True);
  StringChangeEx(Path, '''', '\''', True);
  try
    Locator := CreateOleObject('WbemScripting.SWbemLocator');
    Service := Locator.ConnectServer('.', 'root\CIMV2');
    List := Service.ExecQuery('SELECT * FROM Win32_Process WHERE ExecutablePath = ''' + Path + '''');
    Result := List.Count;
    if What <> JustCount then
      for I := 0 to Result - 1 do
      begin
        One := List.ItemIndex(I);
        Process := One.ProcessId;
        Window := WindowOf(Process);
        if What = AskToClose then
        begin
          if Window <> 0 then
            PostMessage(Window, $0010, 0, 0);
        end
        else if (Window = 0) or (SendMessageTimeout(Window, 0, 0, 0, 2, 2000, Answer) = 0) then
        begin
          Log('Programa travado ao fechar: encerrado');
          One.Terminate();
        end;
      end;
  except
    Log('Programa aberto: ' + GetExceptionMessage);
  end;
end;

{ Segue assim que os processos terminam; Limit (ms) e so o maximo. False = ainda ha algum aberto. }
function AppGone(Limit: Cardinal): Boolean;
var
  Start, Spent: Cardinal;
begin
  Start := GetTickCount;
  repeat
    Result := AppProcesses(JustCount) = 0;
    if Result then
      Exit;
    AppWait.SetProgress(0, 1);
    Sleep(200);
    Spent := GetTickCount - Start;
  until Spent >= Limit;
end;

{ Espera o programa terminar, para nao cair na pagina que pede para fecha-lo. Numa atualizacao quem abriu este
  instalador foi ele, e as versoes ate a 0.28.1 levam uns 5 s para sair. Aos 3 s, pede como o X da janela, que
  guarda o que falta. Aos 15 s, encerra so o que travou: com a janela viva, alguem pode estar cantando, e a
  pagina normal do Inno Setup pergunta. }
procedure WaitForApp;
begin
  if AppProcesses(JustCount) = 0 then
    Exit;
  AppWait.SetText('', '');
  AppWait.Show;
  try
    if AppGone(3000) then
      Exit;
    AppProcesses(AskToClose);
    if AppGone(12000) then
      Exit;
    AppProcesses(EndStuck);
    if not AppGone(5000) then
      Log('O programa continua aberto');
  finally
    AppWait.Hide;
  end;
end;

procedure OfferUvr;
var
  Why: String;
begin
  if UvrTried or not WantUvr then
    Exit;
  UvrTried := True;
  Why := GetUvr;
  if Why <> '' then
  begin
    Log('UVR: ' + Why);
    MsgBox(FmtMessage(CustomMessage('UvrMissing'), [Why]),
      mbInformation, MB_OK);
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID <> wpReady then
    Exit;
  OfferUvr;
  WaitForApp;
end;

{ Idioma inicial do programa (koq-api, startup); o escolhido em Configuracoes manda sobre ele.
  uvr-pendente.txt: o programa lembra do UVR ao abrir ate ele aparecer (koq-api, startup). }
procedure CurStepChanged(CurStep: TSetupStep);
var
  Note: String;
begin
  if (CurStep <> ssPostInstall) or WizardSilent then
    Exit;
  ForceDirectories(ExpandConstant('{userappdata}\Kara-o-que'));
  SaveStringToFile(ExpandConstant('{userappdata}\Kara-o-que\idioma-instalador.txt'),
    CustomMessage('LangCode'), False);
  Note := ExpandConstant('{userappdata}\Kara-o-que\uvr-pendente.txt');
  if WantUvr and not UvrInstalled then
    SaveStringToFile(Note, 'UVR nao instalado pelo Kara-o-que-Setup', False)
  else
    DeleteFile(Note);
end;
