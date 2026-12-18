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

; O programa tem portugues e ingles (app/lib/l10n). Idioma novo: mais uma linha acima e as mensagens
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
ptbr.UvrMissing=O Ultimate Vocal Remover 6 não foi instalado:%n%1%n%nO Kara-o-que será instalado normalmente. Para instalar o UVR depois: Biblioteca > Adicionar músicas.
en.UvrMissing=Ultimate Vocal Remover 6 was not installed:%n%1%n%nKara-o-que will be installed normally. To install UVR later: Library > Add songs.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[InstallDelete]
; atualizacao: tira os arquivos da versao anterior (dados do usuario nao ficam aqui)
Type: filesandordirs; Name: "{app}\data"

[Files]
Source: "{#Release}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Kara-o-que"; Filename: "{app}\kara_o_que.exe"
Name: "{autodesktop}\Kara-o-que"; Filename: "{app}\kara_o_que.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\kara_o_que.exe"; Description: "{cm:LaunchProgram,Kara-o-que}"; Flags: nowait postinstall skipifsilent

; Desinstalar tira so o programa. Cantores, notas e configuracoes (%APPDATA%\Kara-o-que), gravacoes e
; musicas (Documentos\Karaoke) ficam.

[Code]
var
  UvrPage: TWizardPage;
  UvrCheck: TNewCheckBox;
  UvrOpt: array[0..3] of TNewRadioButton;
  UvrDownload: TDownloadWizardPage;
  UvrWait: TOutputProgressWizardPage;
  UvrTried: Boolean;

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

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Why: String;
begin
  Result := True;
  if (CurPageID <> wpReady) or UvrTried or not WantUvr then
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

{ Idioma inicial do programa (koq-api, startup); o escolhido em Configuracoes manda sobre ele }
procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep <> ssPostInstall) or WizardSilent then
    Exit;
  ForceDirectories(ExpandConstant('{userappdata}\Kara-o-que'));
  SaveStringToFile(ExpandConstant('{userappdata}\Kara-o-que\idioma-instalador.txt'),
    CustomMessage('LangCode'), False);
end;
