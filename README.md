<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-pt.png" width="560" alt="Baixe aqui o Kara-o-que? para Windows"></a>

**O karaokê que mostra a sua voz como ela é: uma curva contínua, não só "dentro ou fora da caixa".**

Compatível com as músicas do UltraStar Deluxe · Rust + Flutter · Windows · Grátis e de código aberto

**Português** · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Русский](README.ru.md) · [Українська](README.uk.md)

![Cantando: a curva branca é a voz, as caixas são as notas](docs/img/cantar-pt.png)

</div>

## Por que outro karaokê?

Nos karaokês de sempre, cada nota vira um sim ou não: acertou a caixa ou não acertou. O **Kara-o-que?** desenha a sua afinação **o tempo todo**, como um osciloscópio da voz. Dá para ver o vibrato, a chegada atrasada numa nota, o deslize de uma nota para a outra e o quanto você ficou acima ou abaixo. Quem quer melhorar enxerga exatamente onde.

## O que ele faz

- 🎶 **Toca as suas músicas do UltraStar** (`.txt` + áudio), do jeito que já estão, em subpastas.
- 〰️ **Curva contínua da voz**, com ponteiro de afinação e "acertos em verde" para ver na hora o que valeu ponto.
- 🔥 **Mostradores de embalo e cobertura**, como num painel de carro: soltam faíscas, fumaça e pegam fogo conforme você acerta. Fácil, médio ou difícil, sem mexer na nota.
- 🏆 **Nota de 0 a 10.000**, notas douradas, placar por música e histórico de cada usuário.
- 🌍 **Placar mundial opcional**: crie uma conta e mande as notas que quiser para o placar mundial. Várias pessoas podem estar cada uma na sua conta no mesmo PC, e no programa aparece o placar de todo mundo. Lá aparece só o seu nome de usuário. Sem conta, tudo funciona offline. Cada nota vai com a sua voz gravada, com a sua autorização, e quem tem conta pode ouvir as sessões dos outros. [Privacidade](PRIVACY.md).
- 🎙️ **Grave a sua voz** e ouça depois com o instrumental, com reverb, equalizador e compressor. Exporte em MP3 ou WAV. Ou exporte um **vídeo** MP4 com a curva, a letra e a nota subindo.
- 🎚️ **Mude o tom** (de -6 a +6 semitons) e o **andamento** (de 50% a 150%) da música, juntos ou separados, para treinar ou caber na sua voz.
- 🔊 **Mesmo volume em todas as músicas** e **retorno da sua voz na caixa de som**, ao vivo.
- 🎹 **Escalas de treino**: o programa gera escalas (maior, menores, pentatônicas, cromática e modos) em qualquer tom e oitava, tocadas num piano de cauda gravado, e elas entram na sua lista de músicas. As notas valem no placar local e no mundial.
- ✂️ **Músicas novas**: separa a voz do instrumental com o [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Tudo pelo teclado ou pelo mouse**, em 10 idiomas: português, inglês, espanhol, francês, alemão, italiano, holandês, polonês, russo e ucraniano.

![Resultado: nota, douradas, afinação média e placar da música](docs/img/resultado-pt.png)

## Instalar

O instalador para Windows (`Kara-o-que-Setup.exe`, ~18 MB) instala sem pedir administrador e oferece instalar o Ultimate Vocal Remover, que separa a voz e muda o tom. **Nenhuma música vem junto**: use as suas. Baixe o instalador mais recente em [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Tutorial

Um passeio por tudo o que o programa faz, na ordem em que você vai precisar. Tudo funciona pelo teclado ou pelo mouse; as teclas de cada tela aparecem no rodapé dela.

### 1. Instalar e abrir

1. Rode o `Kara-o-que-Setup.exe`. Ele pergunta o idioma, instala na sua pasta de usuário (sem pedir administrador) e oferece instalar o **Ultimate Vocal Remover (UVR)**. O UVR é opcional, mas sem ele o programa não muda o tom nem separa a voz de músicas novas. O instalador já sugere a versão certa para a sua placa de vídeo.
2. Ao abrir, a tela inicial tem quatro seções: **Músicas**, **Gravações**, **Placar** e **Configurações**. `Ctrl+1` a `Ctrl+4` pulam direto para cada uma, de qualquer tela. `F11` liga e desliga a tela cheia. **Fechar o programa** fica no fim da barra lateral.
3. Use fone de ouvido. Pela caixa de som, o microfone ouve a música e o detector se confunde.
4. Quando sai uma versão nova, o programa avisa ao abrir. Clique em **Baixar e instalar**: ele baixa, confere e abre o instalador. As suas músicas, notas, gravações e configurações ficam como estão.

### 2. Pôr as suas músicas

O programa lê músicas no formato do **UltraStar Deluxe**: uma pasta por música, com o `.txt` (notas e letra) e o áudio que ele indica.

1. Em **Configurações > Músicas e separação > Pasta de músicas**, escolha a pasta onde estão as suas músicas. As subpastas também entram, e dá para ter várias pastas.
2. Em **Músicas**, cada música mostra a situação:
   - **Pronta**: tem a música, a voz separada e o instrumental.
   - **Sem voz separada**: dá para cantar, mas sem a curva da voz original e sem baixar o vocal.
   - **Sem áudio** ou **Erro no .txt**: falta o arquivo de áudio ou o `.txt` tem um erro (a mensagem diz a linha).
3. `Ctrl+F` busca por título, artista ou um trecho da letra. Os filtros no alto mostram **Todas**, **Prontas**, **Duetos**, **Nunca cantadas**, **Com recorde** e **Escalas**.

Não tem músicas ainda? Veja o passo 10.

![Músicas: a lista com a situação de cada uma](docs/img/tutorial/02-escolher-musica.png)

### 3. Acertar o áudio uma vez

Em **Configurações > Áudio**:

- **Microfone** e **Saída de som**: escolha os seus dispositivos. Se um deles for desligado com o programa aberto, ele avisa e volta a usar quando você ligar de novo.
- **Calibrar áudio**: encoste um lado do fone no microfone e fique em silêncio por 14 segundos. O programa toca sons curtos e mede o atraso entre o som sair e voltar pelo microfone. Com isso a sua curva fica alinhada com as notas. Refaça se trocar de microfone, fone ou placa de som.
- **Mesmo volume em todas as músicas**: compensa músicas gravadas mais altas ou mais baixas (ligado por padrão).
- **Compensação de atraso**: o atraso medido pela calibração; dá para ajustar à mão se a curva ainda parecer adiantada ou atrasada.

![Configurações > Áudio: microfone, saída, nível da voz, atraso e calibração](docs/img/tutorial/11-configuracoes-audio.png)

Em **Configurações > Microfone e detecção**:

- **Sensibilidade do microfone**: o volume mínimo para contar como voz. Se a curva some quando você canta baixo, diminua; se ela aparece com ruído da sala, aumente.
- **Aceitar qualquer oitava**: cantar a mesma nota uma oitava acima ou abaixo também vale (ligado por padrão, como no UltraStar). Útil quando a voz da música é de outro registro que o seu.
- **Rigor da detecção**: avançado. Mais alto acompanha mais a voz, com mais erros de oitava. O padrão é 0,15.

### 4. Escolher a música e se preparar

Escolha a música em **Músicas** (`Enter` ou um clique) e aparece a tela **Antes de cantar**. `Tab` passa de um campo para o outro e `←` `→` ajustam:

- **Tom**: de -6 a +6 semitons, para a música caber na sua voz (`+` e `−` também mudam). As notas sobem ou descem junto. Na primeira vez num tom novo, o UVR leva cerca de um minuto para preparar o áudio; depois fica guardado. O programa lembra o tom de cada usuário em cada música.
- **Andamento**: de 50% a 150% do original, de 5 em 5 (`,` e `.` também mudam), sem mudar o tom. Dá para mudar tom e andamento ao mesmo tempo. Letra, notas e pontuação acompanham a música. Como no tom, a primeira vez leva cerca de um minuto para preparar.
- Em outro tom ou andamento, a nota fica **só no histórico**, fora do placar local e do mundial: o placar compara todo mundo cantando a música original.
- **Gravar minha voz** (`G`): guarda a sua voz, sem a música, para ouvir depois. Há um limite de espaço (em **Configurações > Gravações**); ao passar dele, as gravações mais antigas são apagadas, e o programa avisa antes.
- **Música** e **Voz original**: o volume de cada uma ao começar. A voz original baixinha serve de guia.
- **Ouvir minha voz na caixa**: retorno ao vivo da sua voz pela saída do programa, com os efeitos de **Voz e efeitos**. Desligue se o seu microfone já tem retorno próprio.

`Enter` continua para a escolha de quem vai cantar. `Esc` volta para trocar a música.

![Antes de cantar: gravar, retorno, tom e volumes](docs/img/tutorial/03-antes-de-cantar.png)

### 5. Quem vai cantar?

Depois de **Continuar**, a última tela antes do canto pergunta quem vai cantar, em toda música. Quem cantou por último já vem escolhido: `Enter` ou um clique no usuário começa a música. `Esc` volta para **Antes de cantar**. Cada **usuário** tem as suas notas, recordes e gravações.

- **N** (*Novo usuário*) pede uma conta: entre numa que já existe ou crie uma. Para cantar sem conta, use o **Convidado**, que está sempre na lista: as notas dele ficam só no histórico.
- **E** (*Entrar com uma conta*) e **C** (*Criar conta*) usam uma conta do **placar mundial**. O usuário passa a ter o nome de usuário público da conta, e as notas dele podem ir para o placar de todo mundo. Várias pessoas podem estar, cada uma, na sua conta no mesmo computador.
- Clique direito num usuário (ou a tecla **Menu**) abre as opções: **Entrar numa conta** (um usuário local passa a ser online e mantém todo o histórico) e **Renomear**.
- No cartão, a nuvem verde quer dizer conta conectada. A nuvem cinza cortada quer dizer que o usuário tem conta, mas ninguém entrou nela neste computador: as notas esperam na fila até alguém entrar de novo.
- Para tirar um usuário da lista, use **Configurações > Usuários**. As notas e gravações dele ficam guardadas, e cadastrar o mesmo nome traz tudo de volta.

![Quem vai cantar? Usuários locais e um usuário com conta (nuvem verde)](docs/img/tutorial/01-usuarios.png)

### 6. Cantando

- As **caixas** são as notas da música: a altura da caixa é a nota, o comprimento é a duração. Caixas **douradas** valem o dobro.
- A **curva branca** é a sua voz, desenhada o tempo todo. Com **Acertos em verde** ligado, a caixa e a curva ficam verdes onde você acertou.
- O **ponteiro de afinação** mostra de -1 a +1 semitom em relação ao centro da nota: acima do centro, você está aguda; abaixo, grave. Vem desligado; `P` mostra.
- Os **mostradores** no canto só animam, não mudam a nota. O **embalo** sobe a cada caixa acertada e cai a cada erro; a **cobertura** é quanto das últimas caixas você cantou no tom. Eles e a curva soltam faíscas, depois fumaça, depois fogo. No **difícil**, um erro zera o embalo. A dificuldade e o tamanho ficam em **Configurações > Volumes ao abrir**; a dificuldade fica guardada com a sessão, e quem ouve vê a mesma coisa que você viu.
- A **curva da voz original** (quando a música tem a voz separada) mostra como o cantor original fez.

![Cantando: a curva branca é a voz, as caixas são as notas](docs/img/cantar-pt.png)

Teclas durante a música:

| Tecla | O que faz |
| --- | --- |
| `Espaço` | Pausa e continua |
| `←` `→` | Volta ou avança uma frase |
| `M`, `V`, `G` | Baixam o volume da música, da voz original ou da sua voz na caixa (com `Shift`, aumentam) |
| `C` | Mostra ou esconde a curva da voz original |
| `P` | Mostra ou esconde o ponteiro de afinação |
| `L` | Liga ou desliga os acertos em verde |
| `D` | Painel de diagnóstico: volume do microfone, o que o detector está ouvindo e os ajustes em uso |
| `Esc` ou `R` | Pausa e pergunta: continuar, recomeçar, salvar e sair ou sair |

**Como a nota é calculada.** Várias vezes por segundo o programa compara a sua voz com a nota daquele instante. Você acerta quando está a até meio semitom do centro da nota. Cada nota vale pelo tempo em que você ficou nela; douradas pesam o dobro; notas *freestyle* e *rap* não contam. A nota final vai de 0 a 10.000 e considera a música inteira: pular trechos ou parar antes reduz a nota. Se você cantou menos de 80% das notas, a sessão conta como **treino**.

### 7. Resultado

No fim aparecem a nota, as douradas, a afinação média (o quanto você ficou perto do centro das notas), a melhor frase e o placar daquela música.

- **S** salva no placar. **F** salva fora do placar (fica no histórico, mas não conta para recorde). **D** descarta.
- **O** envia ao placar mundial (quando o usuário tem conta). A nota vai junto com a sua voz gravada e a curva do que você cantou, e o programa pergunta antes; sem a voz, a nota não vai. Se você já tem lá uma nota igual ou maior, o botão fica cinza.
- **C** canta de novo.

Só contam para recorde as músicas inteiras, sem pulos e que não são treino.

![Resultado: nota, douradas, afinação média e placar da música](docs/img/resultado-pt.png)

### 8. Placar

A seção **Placar** tem três abas (`Tab` troca):

- **Histórico**: todas as sessões, da mais nova para a mais antiga. `←` `→` filtram por usuário. `Enter` ouve a gravação daquela sessão. A nuvem de cada linha mostra o estado no placar mundial: pode enviar (cinza), na fila, enviada (verde) ou recusada; **O** envia a sessão escolhida, e numa sessão que não pode ir explica o porquê.
- **Local**: as músicas com o 1º lugar deste computador; `↑` `↓` escolhem e o top da música aparece. **O** abre a mesma música no placar mundial.
- **Mundial**: o placar de todo mundo. À esquerda, a lista geral das músicas com quantas pessoas cantaram e quem está em 1º; `←` `→` alternam entre **Todas** e **Só as que tenho**. À direita, o top 20 da música escolhida, com os usuários deste computador em destaque e a posição deles mesmo quando estão fora do top. Cada pessoa aparece com o seu melhor resultado. O triângulo ao lado de uma nota (ou **O**) toca aquela sessão com a música do seu computador; precisa de uma conta. Se a música não estiver no computador, o programa cria a escala, baixa a mesma versão do USDB ou toca só a voz. **Tirar** (ou `Del`), nas notas das contas deste computador, remove do placar mundial a sessão inteira: nota, voz e curva.

![Placar > Histórico: as sessões e a nuvem de cada uma](docs/img/tutorial/09-placar-historico.png)

![Placar > Local](docs/img/tutorial/08-placar-recordes.png)

![Placar > Mundial: a lista geral e o top da música, com o usuário deste computador em destaque](docs/img/tutorial/10-placar-online.png)

### 9. Ouvir gravações

Na seção **Gravações** (ou com `Enter` numa linha do Histórico):

- Toca a sua voz junto com o instrumental, no mesmo tom em que você cantou, com a curva da sua voz.
- `G`, `M` e `V` mudam o volume da sua voz, da música e da voz original. `←` `→` pulam de frase. `C` mostra a curva original.
- `T` liga e desliga os **efeitos** (reverberação, equalizador, compressão e o volume extra da voz). `F` ajusta os efeitos. O arquivo gravado guarda sempre a sua voz original; os efeitos entram só ao ouvir e ao exportar.
- `E` **exporta**: voz e música ou só a voz, em MP3 ou WAV, como está tocando (com os volumes e efeitos de agora). Ou um **vídeo** MP4 (1080p ou 720p, a 60 ou 30 quadros por segundo) com a curva, a letra e a nota subindo: leva alguns minutos e precisa do UVR instalado.
- `Delete` apaga a gravação, com confirmação. A nota continua no histórico.
- **Sem a música**: a música saiu do computador. Ao abrir, o programa cria a escala de novo ou oferece baixar a mesma versão do USDB; sem saber a versão, toca só a voz.

![Gravações: a lista das gravações de cada usuário](docs/img/tutorial/06-gravacoes.png)

![Ouvindo uma gravação, com as teclas de volume, efeitos e exportar](docs/img/tutorial/07-ouvir-gravacao.png)

### 10. Músicas novas

Em **Músicas > Adicionar músicas** (`Ctrl+N`):

1. **B** busca no [USDB](https://usdb.animux.de/), o site com as notas e letras do UltraStar, dentro do programa (precisa de uma conta grátis do site; dá para criar pelo programa). **U** abre o site no navegador, se preferir baixar o `.txt` por lá.
2. **P** abre a **pasta de entrada**. Ponha o `.txt` lá.
3. **Enter** prepara: o programa baixa o áudio do YouTube indicado no `.txt` (tag `#VIDEO`), separa a voz do instrumental com o UVR e põe a música pronta na sua pasta de músicas. A barra mostra o progresso e o tempo que falta.

![Adicionar músicas: USDB, pasta de entrada e preparar](docs/img/tutorial/05-adicionar-musicas.png)

**Buscar no USDB**: entre com a conta do site (**Lembrar neste PC** guarda a senha no Gerenciador de Credenciais do Windows; depois a caixa mostra só pontos e o programa espera você clicar em **Entrar**). Busque por artista e título; **Mais opções de busca** traz os mesmos campos do site (edição, idioma, gênero, ano, criador, ordem, músicas por página, só com notas douradas, só conferidas [SC]). Clique numa música para pô-la na **fila**: o programa espera a contagem que o site pede antes de cada download, como no navegador (quem enviou músicas próprias ao USDB espera menos), e o `.txt` vai sozinho para a pasta de entrada. Com **Preparar músicas novas automaticamente** (Configurações > Músicas e separação, ligado por padrão), cada música segue direto para o preparo: os áudios do YouTube baixam juntos (até 5 por padrão) e a voz é separada uma música por vez. A fila continua se você sair da tela ou fechar o programa. Ela aparece recolhida em uma linha; clique no título para ver a lista.

![Buscar no USDB: mais opções e a fila com a contagem do site](docs/usdb/3-buscar-pt.png)

> **USDB por sua conta e risco.** O Kara-o-que? não é do USDB e ainda espera a autorização do pessoal do site. O programa se porta como uma pessoa usando o site: só busca e baixa o que você pede, um pedido por vez com pelo menos 1 segundo entre eles, respeita a espera de cada download e para se o site recusar ou mudar. Para desligar tudo, ponha `"usdb": {"enabled": false}` no `config.json` da pasta de dados.

Na primeira vez ele pede para baixar o **yt-dlp** e o **Deno** (68 MB, para ler o YouTube) e o modelo de separação (913 MB), sempre dos sites oficiais e conferindo cada arquivo. Baixe só músicas que você tem o direito de usar; o áudio fica só no seu computador.

**Vídeo com restrição de idade?** Em **Configurações > Músicas e separação > Conta do YouTube**, escolha o navegador em que você está logado no YouTube (o **Firefox** é o mais confiável; no Windows, Chrome e Edge costumam bloquear a leitura) ou um arquivo `cookies.txt` exportado por uma extensão. O login é usado só na hora de baixar; o programa não guarda nem envia nada.

Em **Configurações > Músicas e separação > Modelo de separação** dá para trocar o modelo do UVR. O padrão é o MB-Roformer-Kim; outros modelos se instalam pelo próprio UVR. Com placa de vídeo NVIDIA, uma música de 4 minutos leva perto de um minuto e meio; só com o processador, bem mais.

![Configurações > Músicas e separação: pastas, UVR e conta do YouTube](docs/img/tutorial/12-configuracoes-musicas.png)

**Escalas de treino**: em **Músicas > Criar escala** (`Ctrl+E`), escolha a escala (maior, menor natural, harmônica ou melódica, pentatônica maior ou menor, cromática, ou os modos dórico, frígio, lídio, mixolídio e lócrio), o tom, a oitava, a extensão (1 ou 2 oitavas), o sentido (sobe, desce, ou sobe e desce), a duração de cada nota, o espaço entre as notas e as repetições e o som: **Piano** (o [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3), de Alexander Holm, CC-BY 3.0, afinado pelo programa no temperamento igual) ou **Sintetizado**. A tela mostra as notas e a duração total. **C** cria: o programa grava o `.txt` do UltraStar e o áudio em `Escalas de treino`, dentro da sua pasta de músicas, e abre a escala para cantar. Uma escala com as mesmas notas e tempos não é criada de novo: abre a que já existe. A nota de uma escala vale no placar local e pode ir para o mundial, como a de qualquer música.

### 11. Configurações, uma por uma

| Categoria | O que tem |
| --- | --- |
| **Áudio** | Microfone, saída de som, calibrar áudio, mesmo volume em todas as músicas. |
| **Microfone e detecção** | Sensibilidade, aceitar qualquer oitava, rigor da detecção. |
| **Voz e efeitos** | Retorno da voz na caixa e o volume dele; reverberação (sala, palco ou igreja), equalizador (graves, médios, agudos), compressão, cortar ruído grave e o volume da voz gravada. Valem para o retorno ao vivo e para ouvir e exportar gravações. |
| **Volumes ao abrir** | Os volumes de música, voz original e sua voz ao começar a cantar e ao ouvir gravações; mostrar a curva original e o ponteiro; mostradores de embalo e cobertura, com a dificuldade e o tamanho; acertos em verde; ligar falhas curtas da curva. |
| **Gravações** | Começar com a gravação ligada, espaço máximo, pasta das gravações e das exportações. |
| **Músicas e separação** | Pastas de músicas, UVR e modelo de separação, conta do YouTube. |
| **Aparência e idioma** | Idioma (10 opções ou o do Windows), tela cheia, versão. |
| **Placar mundial** | Enviar todas as notas sozinho, um interruptor para todas as contas (desligado por padrão), e a fila de envio. |
| **Usuários** | A lista dos usuários, para tirar quem não usa mais. |

### 12. Onde ficam os seus dados

- Notas, usuários e configurações: `%APPDATA%\Kara-o-que`. Desinstalar o programa não apaga.
- Gravações e exportações: nas pastas escolhidas em **Configurações > Gravações**.
- Login do placar mundial: no **Gerenciador de Credenciais do Windows**, uma entrada por conta. A senha nunca é guardada, só o token que renova o login. **Sair da conta** apaga a entrada.
- No placar mundial vão só o nome de usuário, o país (se você escolher um), a música (artista, título, as notas que valem pontos e o número no USDB, quando há), o resumo da nota e a sua voz com a curva do que você cantou, só com a sua autorização. A música e a letra nunca vão. Detalhes em [Privacidade](PRIVACY.md).

### 13. Quando algo não vai bem

- **A curva não aparece ou falha muito**: confira o microfone em **Configurações > Áudio** (há um medidor de nível) e diminua a **Sensibilidade do microfone**. O painel `D` mostra em verde quando o detector está ouvindo a voz e em vermelho o que barrou.
- **A curva fica adiantada ou atrasada em relação às notas**: refaça **Calibrar áudio**.
- **A curva pula uma oitava**: deixe **Aceitar qualquer oitava** ligado.
- **A música não muda de tom, não separa a voz ou não exporta vídeo**: falta o UVR. Clique em **Instalar o UVR** na própria mensagem ou em **Configurações > Músicas e separação**: o programa escolhe a versão certa para a sua placa de vídeo, baixa e abre o instalador. Também dá para baixar pela [página do UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **O microfone ou o fone foi desligado**: o programa pausa e avisa. Ligue de novo e aperte `Espaço`: a música volta do começo da frase.

## Compilar no Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

O script instala Rust, Flutter, Visual Studio Build Tools e o gerador da ponte Rust ↔ Flutter. O Build Tools pede administrador e usa alguns GB no disco do sistema. Num terminal novo:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

O instalador sai de `installer\build.ps1` (precisa do [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Por dentro

| Parte | O que faz |
| --- | --- |
| `crates/koq-core` | UltraStar, detecção de altura (YIN), pontuação, efeitos de voz. Sem E/S. |
| `crates/koq-audio` | Motor de áudio (WASAPI), gravação, retorno ao vivo, latência. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Decodificação e volume, banco SQLite e gravações, músicas novas. |
| `crates/koq-api` | A única parte que o Flutter enxerga ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | A interface em Flutter. |
| `supabase/` | O placar mundial: banco, regras de acesso e a função que confere cada nota. |

O Kara-o-que? é a versão nova do [Karaokê em Python](https://github.com/ContinenteCNC/Kara-oque).

## Apoiar

O Kara-o-que? é grátis e de código aberto, e vai continuar assim. Se ele te ajudou e você quiser contribuir com o desenvolvimento, dá para apoiar pelo [Ko-fi](https://ko-fi.com/continentecnc). É opcional: nada no programa depende disso.

## Licença

[MIT](LICENSE). Nenhuma música acompanha o projeto. Créditos de terceiros em [THIRD_PARTY.md](THIRD_PARTY.md).
