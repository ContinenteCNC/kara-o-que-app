# Histórico

## 0.37.0 (2026-12-29)

Pedidos do dono:

- **Menos cliques no fim da música**: o resultado tem "Salvar e enviar ao placar mundial" (o botão principal) e "Só salvar", e os dois
  já voltam às músicas. Quando a nota não pode ir, há só "Salvar", com o motivo escrito.
- **Uma janela só para compartilhar**, com "Compartilhar" como botão principal. Quem marcar "Não perguntar de novo"
  tem a resposta lembrada na sua conta; "Voltar a perguntar", em Configurações > Placar mundial, desfaz.
- **Compartilhar as notas e a letra das músicas que você criou**: uma caixa, já marcada, na mesma janela, ou depois em Placar >
  Mundial. Só as criadas aqui com um link do YouTube. O áudio nunca vai. "Parar de compartilhar" tira do ar na hora.
- **Ouvir a sessão de uma música criada por outra pessoa**: se quem criou compartilhou, o programa baixa o som do YouTube, separa a
  voz e abre a sessão no fim. Sem isso, continua dando para ouvir só a voz.
- Precisa do SQL `20261229200000_shared_txt.sql` no Supabase; sem ele, tudo segue como na 0.36.

## 0.36.0 (2026-12-29)

Pedidos do dono:

- **Editar notas em qualquer música**, também nas do USDB e nas trazidas por `.txt`. O arquivo original não muda: a primeira correção
  faz uma versão "(editada)", que aparece na lista ao lado da original e tem placar próprio. "Voltar às notas originais" a tira da
  lista. Sem a voz separada também dá para editar, só que sem a curva da voz.
- **Ouvir a música ao conferir a letra**: tocar e pausar, velocidade de 0,5x a 3x sem mudar o tom, e a forma de onda, para clicar ou
  arrastar até onde quiser.
- **Atualizar a lista de músicas**: o botão ao lado do título, em Cantar, procura de novo nas pastas e diz quantas são novas. A busca,
  o filtro e a música escolhida ficam como estavam.

## 0.35.4 (2026-12-29)

- Criar músicas: a letra proposta não ganha mais uma linha que ninguém canta (achado do dono, numa música em que a letra aparecia
  sobreposta). O modelo que ouve a voz às vezes inventa uma frase inteira num trecho de 1 segundo; agora o programa ignora o que ele
  escreve rápido demais para ser canto. As músicas já feitas não mudam sozinhas: tire a linha a mais em "Mudar a letra ou o idioma".
- Criar músicas nos 10 idiomas do programa, e READMEs com a parte nova e imagens atualizadas.

## 0.35.3 (2026-12-28)

- Criar músicas: saiu o botão "Trazer do Kara-o-que Studio" (pedido do dono). As que já vieram continuam aqui.

## 0.35.2 (2026-12-28)

- Editor de notas: "Notas da escala" vem marcado, e "A conferir" e "Reconhecido" vêm desmarcados (pedido do dono). Quem já mexeu
  nessas caixas continua com o que escolheu.

## 0.35.1 (2026-12-28)

Criar músicas, depois do teste do dono:

- Criar músicas saiu do menu lateral. **Adicionar músicas**, em Cantar, agora tem dois caminhos: "Já tenho ou quero baixar pronta" e
  "Criar do zero", com as criações pela metade para continuar. Configurações voltou para Ctrl+4.
- As músicas criadas aqui têm "Editar notas" na lista de Cantar.
- Critérios: Esc, o rodapé e a seta voltam. Antes nada na tela tinha o foco, e a tecla se perdia.
- "Conferir a ordem da letra pela voz" vem ligado, tenha a letra vindo da internet ou não.
- Ler o vídeo já busca a letra. Se ela não estiver na base de dados, o programa pede para colar.
- Sair no meio e voltar continua de onde parou: os campos da música nova, uma busca em andamento e a letra em conferência.
- A tela com "Analisar" não pisca mais ao voltar nem quando a análise termina.
- Os dois modelos da análise são baixados juntos, antes de conferir a letra, e a tela diz que é só na primeira vez.

## 0.35.0 (2026-12-28)

- **Criar músicas** (pedido do dono): o Kara-o-que Studio agora é uma parte do programa, em Rust e Flutter, sem Python. Do link do
  YouTube ou de um arquivo e da letra sai uma música pronta em Cantar: o programa separa a voz, encaixa cada sílaba, mede a altura e
  faz as notas. Português e inglês.
- Letra: busca no LRCLIB ou colada. Para letra resumida, o programa ouve a voz e propõe a letra completa, para conferir antes.
- Editor de notas: curva, caixas, volume da voz, pontos a conferir, máscara, velocidade menor sem mudar a altura, e desfazer. Cada
  correção vai para o `.txt` na hora.
- Critérios da análise, músicas desatualizadas e refazer mantendo as correções à mão.
- Trazer as músicas do Kara-o-que Studio antigo, por um botão. As originais não são mexidas.
- Na primeira análise o programa baixa o modelo de cada idioma (1,26 GB) e, se for ouvir a letra, o de transcrição (1,62 GB).
- Configurações passou de Ctrl+4 para Ctrl+5.

## 0.34.4 (2026-12-28)

- Instalação nova começa no Windows exclusivo (pedido do dono). Quem já usava o programa continua no modo em que estava.

## 0.34.3 (2026-12-28)

- Windows exclusivo: desconectar o microfone no meio do som também termina em silêncio.
- Textos do modo de som nos 10 idiomas, e READMEs.

## 0.34.2 (2026-12-28)

- Windows exclusivo e ASIO: some o barulho ao parar o som (achado do dono). A placa repetia os últimos milésimos de segundo até ser
  desligada; agora o som baixa a zero e ela só para depois de receber silêncio, também quando o microfone é desligado no meio e
  quando o programa fecha.

## 0.34.1 (2026-12-28)

- ASIO: quando não abre, Configurações não volta mais ao Windows comum, que ocupava os aparelhos e impedia o painel do driver de
  pegá-los. Avisa e tenta de novo sozinha, sem fechar o painel. Ao cantar, continua usando o Windows comum.
- "ASIO (avançado)", e o exclusivo passa a ser o indicado para ouvir a voz com pouco atraso (decidido com o dono). Aviso de que o ASIO
  pode chiar com o microfone e o fone em placas diferentes.

## 0.34.0 (2026-12-28)

- Configurações > Áudio: modo de som, com Windows comum (o de sempre, e o padrão), Windows exclusivo e ASIO, para diminuir o atraso
  da voz no fone (pedido do dono). Medido no PC dele: 43 a 52 ms no comum, 12,4 no exclusivo e 8,3 no ASIO4ALL com bloco de 128.
- Tamanho do bloco no exclusivo (3, 5 ou 10 ms) e no ASIO (64 a 512 amostras). Cada modo e bloco guarda a sua compensação de atraso,
  porque a nota depende dela: depois de trocar, calibrar o áudio.
- ASIO: painel do driver, escolha do driver quando há mais de um e, sem nenhum, um botão que abre o site do ASIO4ALL. Instalado com a
  tela aberta, ela o reconhece sozinha.
- O modo que não abre é trocado pelo Windows comum, com aviso.
- Configurações > Áudio ganha o interruptor de ouvir o microfone no fone, na ordem das outras categorias: o medidor, o interruptor e
  depois o resto (pedido do dono).

## 0.33.1 (2026-12-27)

- Voltar a música por uma parte sem notas também não tira mais a sessão do placar mundial. Só tira o pulo que passa por uma nota
  que pontua, para a frente ou para trás. As sessões da 0.33.0 em que foi só isso passam a valer.
- Histórico: a sessão que não pode ir ao placar ganha um ícone que diz por quê, e "Com pulos" na linha quando foi isso. O resultado
  também diz.

## 0.33.0 (2026-12-27)

- Pular para a frente uma parte sem notas (introdução, solo) não tira mais a sessão do placar local nem do mundial. Pular por cima
  de uma nota que pontua, ou voltar, continua tirando (pedido do dono).
- As sessões da 0.32 guardadas para o placar em que só isso foi pulado passam a valer: dá para enviá-las pelo Histórico.
- Sai o ponteiro de afinação: a cor da curva faz o papel dele (pedido do dono).
- Pular de frase ao cantar e ao ouvir: só pelas setas; saem o ponto e a vírgula, que faziam o mesmo. Em Antes de cantar eles
  continuam mudando o andamento.
- Busca em Músicas: primeiro as que têm o texto no título, depois no artista e por último as achadas só pela letra, com o trecho
  embaixo do artista (pedido do dono).
- A curva da voz original sai do SwiftF0, o detector do microfone, no lugar do YIN (pedido do dono). Vale para todas as músicas, sem
  separar a voz de novo.
- Ao ouvir uma gravação, a curva e os acertos são os medidos enquanto a pessoa cantava, e não uma nova análise pelo YIN.

## 0.32.2 (2026-12-27)

- Evolução, cores do acerto e pausa para respirar nos 10 idiomas.
- READMEs nos 10 idiomas sem atalhos de teclado, explicando pelos botões e cliques, com imagens novas.

## 0.32.1 (2026-12-27)

- O rodapé de cada tela agora é clicável: cada comando funciona com um clique, como com a tecla. Os volumes ganharam − e +.
  Exportar, apagar uma gravação e voltar à lista só existiam pelo teclado (pedido do dono).
- README em português sem atalhos de teclado, explicando pelos botões e cliques.

## 0.32.0 (2026-12-27)

- A voz ao vivo é medida pelo SwiftF0, no lugar do YIN, para todos e sem opção (decisão do dono, depois de comparar os dois
  cantando). A curva da voz original continua com o YIN.
- Os placares local e mundial recomeçam, porque a nota sai de outra conta. As de antes ficam no Histórico em cinza, como "Cálculo
  antigo", e fora da linha da Evolução. As gravações ficam. No mundial, `supabase/migrations/20261226060000_swiftf0.sql` apaga
  as notas de antes, na hora do Release.
- Sai de Configurações o "Rigor da detecção", que só valia para o YIN, e saem as opções de teste da 0.29.

## 0.31.1 (2026-12-27)

- Cores do acerto sem filtro no tempo: a cor segue cada ponto da voz (antes, a média de 0,1 s; pedido do dono).
- Evolução: ficam fora da linha as sessões em que quase não se ouviu voz e as muito piores que as vizinhas, em cada medida. Elas
  continuam no gráfico, apagadas, com o motivo e a gravação. Uma sessão muito melhor nunca é tirada (pedido do dono).

## 0.31.0 (2026-12-27)

- Evolução por música (pedido do dono): botão "Evolução" (tecla E) em Placar > Local e no resultado. Um ponto por sessão, com a
  data embaixo, o recorde destacado e uma linha de tendência; mostra a nota, a afinação (distância típica até a nota, em cents)
  ou as notas cantadas. Clicar num ponto mostra a sessão e abre a gravação daquele dia, se ainda existir. Só entram na linha as
  sessões que dá para comparar (música inteira, tom e andamento originais, mesma conta da nota); as outras ficam apagadas.
- No menu lateral, "Músicas" virou "Cantar", com um microfone; a tela continua se chamando "Músicas" (pedido do dono).
- Criar escala: "Pausa para respirar" entre as repetições, de 0,5 a 5 s (antes, sempre 1,5 s). Escalas que só mudam nisso ficam
  no mesmo placar, local e mundial, e as notas já feitas continuam valendo (pedido do dono).
- "Cores do acerto" (tecla L, antes "Acertos em verde"): a caixa e a linha da voz vão do verde (até 0,1 semitom da nota) ao
  laranja (0,5), sem degraus. Só muda a cor: a nota é a mesma (pedido do dono).
- Os números 0.29 e 0.30 foram usados em versões de teste que não foram publicadas.

## 0.29.2 (em teste, branch teste-swiftf0)

- Comparar YIN e SwiftF0: a curva do SwiftF0 fica laranja onde o YIN não achou altura (pedido do dono), e laranja apagado quando
  isso é fora de qualquer nota. Nesse modo a curva da voz original é cinza, para não confundir.

## 0.29.1 (em teste, branch teste-swiftf0)

- Configurações > Microfone: "Comparar YIN e SwiftF0 (em teste)" (pedido do dono). Os dois detectores ouvem a mesma voz ao mesmo
  tempo, do microfone ou de um arquivo, cada um com os blocos, o atraso e os limiares que tem sozinho. As duas curvas
  aparecem juntas, com a nota de cada um; `T` separa em dois painéis. A nota fica só no histórico.

## 0.29.0 (em teste, branch teste-swiftf0)

- Configurações > Microfone: chave "Detector SwiftF0 (em teste)", desligada (pedido do dono, para comparar cantando). Ligada, a
  voz ao vivo é medida pela rede SwiftF0 no lugar do YIN, da próxima música em diante. A nota fica só no histórico, fora do
  placar local e do mundial, porque sai de outra conta; a curva da voz original continua com o YIN.
- O SwiftF0 foi refeito em Rust (`koq-core/swiftf0.rs`), sem ONNX Runtime: 2 quadros à frente (32 ms), confiança 0,7 e
  ganho automático antes da rede, que erra mais com voz baixa.

## 0.28.2 (2026-12-26)

- Pastas padrão em `Documentos\Kara-o-que`, e não mais `Documentos\Karaoke`, o nome do 1.x (pedido do dono).
- Pasta padrão das exportações e das músicas: agora na pasta Documentos que o Windows informa, mesmo em outro disco (antes,
  sempre no perfil do usuário, no C:). A pasta escolhida em Configurações continua valendo, o que já foi exportado fica onde
  está, e quem tem músicas na pasta padrão antiga continua com ela.
- Pasta padrão das gravações novas: `Documentos\Kara-o-que\Gravações`, ao lado de `Exportadas` e `Músicas`, em vez de uma pasta
  escondida (pedido do dono). As antigas ficam onde estão e continuam na lista, fora do limite de espaço.
- Atualizar pelo aviso: o programa fecha na hora (antes caía com erro ao fechar e levava 5 s, e o instalador o achava ainda
  aberto; "Fechar o programa" na barra lateral tinha a mesma falha). O instalador também espera por ele, mostrando "Fechando o
  Kara-o-que..." nos 10 idiomas, e o encerra se travar.

## 0.28.1 (2026-12-26)

- "Salvando…", envio automático único e lista de usuários nos 10 idiomas.

## 0.28.0 (2026-12-26)

- Tela de "Salvando…": ao salvar a sessão (no resultado, saindo dele ou parando no meio da música) e ao criar uma escala, uma
  tela vazia com uma roda cobre o programa até terminar; o resultado volta já com tudo no lugar (pedido do dono).
- Placar mundial: um interruptor só para o envio automático, de todas as contas, no lugar de um por usuário (pedido do dono).
  Começa ligado apenas se todas as contas deste PC já tinham autorizado; ligar pede a autorização, que vale para todas.
- Gravações e Placar > Histórico: a fila de usuários virou um botão com lista (pedido do dono). Todos, quem cantou por último e os
  outros em ordem alfabética, com quantas são de cada um; busca pelo nome; à parte, quem não está mais em Usuários e as sem
  usuário. `U` abre a lista; `←` `→` continuam trocando sem abri-la.
- READMEs: botão grande "Baixe aqui" no início, que já baixa o instalador da última versão (pedido do dono); a tecla N não cria
  mais usuário sem conta desde a 0.15.

## 0.27.2 (2026-12-25)

- "Quem vai cantar?" por último e a seção "Músicas" nos 10 idiomas; READMEs e imagens atualizados.

## 0.27.1 (2026-12-25)

- "Cantar" e "Biblioteca" viraram uma seção só, "Músicas", a primeira da barra lateral e a que abre com o programa (pedido do
  dono): as duas abriam a mesma lista. Os atalhos das outras descem um número: Gravações Ctrl+2, Placar Ctrl+3,
  Configurações Ctrl+4.

## 0.27.0 (2026-12-25)

- "Quem vai cantar?" passou a ser a última tela antes do canto (pedido do dono): primeiro a música, depois "Antes de cantar",
  e só então o usuário. Aparece em toda música, com quem cantou por último já escolhido (Enter canta); "Cantar de novo" no
  resultado segue com a mesma pessoa. O tom é preparado antes dela, para o canto abrir logo depois da escolha.
- "Antes de cantar" mostra o recorde da música, porque ainda não se sabe quem canta; o tom lembrado é o de quem cantou por último,
  e "Quem vai cantar?" avisa quando ele não é o original.
- "Novo usuário" também em Configurações > Usuários: dá para entrar numa conta sem escolher uma música antes.

## 0.26.1 (2026-12-24)

- Fila do USDB recolhida e "Fechar o programa" nos 10 idiomas; READMEs atualizados.

## 0.26.0 (2026-12-24)

- Buscar no USDB: a fila de músicas novas começa recolhida, em uma linha com quantas estão prontas, quantas falharam e o que está
  em andamento; um clique no título abre e recolhe a lista (pedido do dono).
- "Fechar o programa" na barra lateral: em tela cheia não havia como fechar com o mouse (pedido do dono). Pergunta antes se
  houver músicas sendo preparadas.

## 0.25.2 (2026-12-24)

- Mostradores, dificuldade e tamanho nos 10 idiomas; READMEs e imagens atualizados.

## 0.25.1 (2026-12-24)

- Os mostradores de embalo e cobertura aparecem também ao ouvir gravações e sessões do placar mundial, e no vídeo exportado,
  recontados da
  curva cantada (pedido do dono).
- Dificuldade dos mostradores em Configurações: fácil, médio e difícil (pedido do dono). Muda quanto da caixa precisa estar no
  tom, os níveis e quanto se perde num erro (3 caixas, 6 ou tudo). A nota não muda. A dificuldade fica guardada com a
  sessão: quem ouve ou exporta vê a de quem cantou. Sessões de antes usam o fácil.
- Tamanho dos mostradores em Configurações: pequeno, médio (o de antes) e grande.
- A curva acompanha o embalo: faíscas no nível 2, fumaça e faíscas no 3 e o fogo de antes no 4. Nascem fortes na ponta e
  esmaecem ao longo dela.

## 0.25.0 (2026-12-24)

- Dois mostradores no canto de cima da tela de canto, como um painel de carro (pedido do dono, primeira versão para teste).
  **Embalo**: cada caixa acertada soma 1, e o ponteiro vai de Frio a Aquecendo (4), Embalado (10) e Pegando fogo (16), e
  no fogo a curva ganha um rastro; uma caixa errada desce um nível inteiro, sem zerar tudo. **Cobertura**: quanto das
  últimas 8 caixas foi cantado no tom, com níveis em 30, 45 e 60%. Nos dois: faíscas no nível 2, fumaça e faíscas no 3,
  fogo no 4. Caixa pulada não conta. Não mudam a nota.
- O resultado mostra o maior embalo, o recorde pessoal na música e se nenhuma caixa foi errada. Liga e desliga em
  Configurações.
- O ponteiro de afinação vem desligado (pedido do dono); quem já tinha mexido na opção fica como estava. P continua mudando.

## 0.24.0 (2026-12-24)

- Avisa quando há uma versão nova (pedido do dono). Ao abrir, o programa pergunta ao GitHub qual é a última; se for mais
  nova, uma janela oferece "Baixar e instalar", uma vez por versão, e depois fica só uma linha na barra lateral. O download
  é conferido (SHA-256), o instalador abre e o programa fecha sozinho. Ele nunca abre enquanto alguém canta, uma gravação
  é salva, músicas são preparadas, um vídeo é exportado ou o UVR é instalado. Sem internet, nada aparece.

## 0.23.2 (2026-12-24)

- Fundo liso em todas as telas e no vídeo exportado. As duas luzes fracas dos cantos tinham poucos degraus de cor (8 bits) e
  apareciam como anéis (o dono viu no vídeo e no programa).
- Exportar vídeo e instalar o UVR nos 10 idiomas; READMEs e imagens atualizados.

## 0.23.1 (2026-12-23)

- Instalar o UVR: depois do download, o programa avisa que a janela do instalador pode levar até um minuto (o Windows examina
  o arquivo antes; 29 s medidos). Quando ela aparece, vem para a frente, e clicar em "Instalação do UVR" na barra lateral a
  traz de volta (o dono não a viu no teste).

## 0.23.0 (2026-12-23)

- Junta a 0.21.0 (exportar vídeo) e a 0.22.0 (instalar o UVR). Exportar vídeo sem o UVR agora também mostra o botão
  "Instalar o UVR", e no fim da instalação o vídeo começa a ser exportado ali mesmo.

## 0.22.0 (2026-12-23)

- Botão "Instalar o UVR" em todas as mensagens que dizem que ele falta (pedido do dono): aviso ao abrir, Adicionar músicas,
  fila do USDB, tom e andamento, música que falta para ouvir uma sessão, e Configurações > Músicas. O programa vê a placa
  de vídeo, marca a versão certa, baixa do site oficial, confere e abre o instalador do UVR. Antes só abria a página.
- O download continua com a janela escondida (o andamento fica na barra lateral), continua de onde parou se a internet cair,
  e o instalador do UVR nunca abre enquanto alguém canta. No fim, o tom é liberado sem reabrir nada.

## 0.21.0 (2026-12-23)

- Gravações: `E` agora também exporta um **vídeo** MP4 (1920 x 1080 ou 1280 x 720, a 60 ou 30 quadros por segundo) com a
  curva, a letra, a nota subindo e o som, com os volumes e efeitos do momento (pedido do dono). É montado depois de
  cantar, a partir do que foi gravado: sem as pausas, e dá para refazer com outros ajustes. A música sai inteira, também
  nas partes puladas. Precisa do UVR instalado, que traz o ffmpeg.

## 0.20.4 (2026-12-23)

- Gravações (e Histórico): se a música não está mais neste computador, abrir a gravação cria a escala de novo ou baixa a
  mesma versão do USDB, prepara e toca, como no placar mundial; sem saber a versão, toca só a voz (pedido do dono). A
  lista mostra "Sem a música" no lugar de "Não abre". Para isso, cada gravação passa a guardar as notas e o número do USDB;
  as antigas ganham esses dados ao abrir Gravações, enquanto a música ainda está no computador.
- Resultado: ao salvar, a tela muda na hora e o botão "Enviar ao placar mundial" já aparece, em cinza, enquanto a gravação
  é comprimida (pedido do dono). Antes, a tela aparecia sem ele e o botão surgia segundos depois.
- Fechar o programa logo depois de salvar espera a gravação terminar de ser guardada.
- Apertar S duas vezes enquanto a sessão era salva podia esconder o botão de enviar.
- Os textos das 0.20.0 a 0.20.4 estão nos 10 idiomas, como os READMEs.

## 0.20.3 (2026-12-23)

- Ouvir em Placar > Mundial a sessão de uma escala que não está neste computador: o programa cria a mesma escala na
  Biblioteca, com o som de piano, e toca (pergunta do dono). Antes oferecia procurá-la no USDB, onde ela nunca estaria.
  Vale também para as escalas já enviadas e não precisa de SQL novo: as notas que já vão com a sessão bastam.
- Ouvir a sessão de uma música que não está neste computador: ela é baixada do USDB e do YouTube e preparada na própria
  janela, com o andamento, e a sessão abre no fim (pedido do dono). Sem login no USDB, pede ali mesmo. Fechar não para o
  preparo. A versão baixada só serve se tiver as mesmas notas da que foi cantada.
- Se a sessão não diz a versão do USDB (música baixada antes da 0.19.2 ou posta à mão), o programa oferece só a voz. A
  busca manual saiu: o site tem várias versões, e era fácil escolher a errada.
- Uma música do USDB que ficou pronta e foi apagada pode ser baixada de novo sem reiniciar o programa.

## 0.20.2 (2026-12-23)

- Quem já tem no placar mundial uma nota igual ou maior na música vê o botão de enviar em cinza no resultado e uma
  nuvem cortada no Histórico (pedidos do dono). Com o mouse em cima, ao clicar ou com a tecla `O`, o programa mostra a
  nota que já está lá. Sem internet, o botão fica normal.
- O ícone de ouvir uma sessão em Placar > Mundial agora é um triângulo de play, no lugar dos fones (pedido do dono).
- No Histórico, a nota que o placar mundial recusou agora tem um ponto de exclamação; a nuvem cortada era dela.
- O Histórico se atualiza depois de tirar uma sessão em Placar > Mundial.

## 0.20.1 (2026-12-23)

Ajustes depois do primeiro teste da 0.20.0 (pedidos do dono).

- Retirar uma sessão do placar mundial agora fica em Placar > Mundial, só nas notas das contas deste computador: "Tirar", em
  vermelho, ao lado da nota, ou a tecla `Del`. Saiu do resultado e do Histórico, onde se confundia com enviar.
- Depois de enviar ao placar mundial pelo resultado, o programa volta à Biblioteca com o aviso. Se falhar, fica no
  resultado e diz o motivo.

## 0.20.0 (2026-12-23)

A nota vai ao placar mundial junto com a voz, e dá para ouvir a sessão dos outros (pedidos do dono). Precisa do SQL `supabase/migrations/20261223200000_shared_sessions.sql`; o
`20261223210000_voice_required.sql` é para a hora do Release.

- **Enviar ao placar mundial** agora manda a nota, a voz comprimida (cerca de 2,3 MB em 4 minutos) e a curva do que foi
  cantado, e pergunta antes. Sem autorizar a voz, a nota não vai. Nunca vão a música nem o `.txt`.
- Só vai sessão gravada nesta versão ou mais nova (a curva é guardada ao lado da gravação). Quem tem conta e está com a
  gravação desligada vê o aviso antes de cantar.
- **Envio automático**: a autorização é por conta, dada uma vez, ao ligar. Quem já o tinha ligado é perguntado uma vez. No
  resultado, o aviso de que a sessão foi enviada tem um link para essa opção.
- **Retirar do placar mundial** (no resultado e no Histórico, tecla `O`): sai a sessão inteira, nota, voz e curva. No
  computador ela continua.
- Fica no servidor só a melhor sessão de cada pessoa em cada música.
- **Ouvir** (fones ao lado da nota, ou tecla `O`, em Placar > Mundial): baixa a voz e toca com a música deste computador.
  A nota e a curva são as originais, sem recalcular. Precisa de uma conta. Sem a música, o programa oferece baixá-la do
  USDB ou tocar só a voz. A voz de outra pessoa não pode ser exportada.
- Excluir a conta apaga também as vozes enviadas.
- O email novo da conta aparece em Configurações > Usuários e em Editar conta assim que os links são confirmados, sem
  reiniciar o programa.

## 0.19.4 (2026-12-23)

Abas do Placar reorganizadas e textos nos 10 idiomas (pedidos do dono).

- As abas do Placar agora vão do seu ao de todos: Histórico, Local (antes "Recordes") e Mundial. O Placar continua
  abrindo em Local, e o `Tab` anda para a direita.
- Os textos das 0.19.0 a 0.19.4 (Placar mundial, escalas no placar, músicas já baixadas do USDB) estão nos 10 idiomas,
  como os READMEs e o email de confirmação da conta.

## 0.19.3 (2026-12-23)

Ícone do Ko-fi ao lado da versão (pedido do dono).

- No rodapé da barra lateral, ao lado do número da versão, um ícone pequeno de xícara, sem texto, abre a página do Ko-fi
  no navegador. Fica sempre à vista; o botão em Configurações > Aparência e idioma continua.

## 0.19.2 (2026-12-23)

Músicas já baixadas do USDB marcadas na busca (pedido do dono). Textos novos só em pt e en por enquanto.

- O programa guarda o número de cada música baixada do USDB (`usdb-baixadas.json` na pasta de dados). Na busca, a música
  com o mesmo número que ainda está na pasta de entrada ou na biblioteca aparece como "já baixada" e não baixa de novo.
  Se foi apagada do PC, pode baixar outra vez.
- Músicas baixadas antes desta versão não têm o número guardado: quando há uma com o mesmo artista e título, a busca só
  avisa ("Mesmo nome na biblioteca"), sem impedir, porque pode ser outra versão.

## 0.19.1 (2026-12-23)

Escalas de treino também no placar online, que passa a se chamar Placar mundial (pedidos do dono). Textos novos só em pt
e en por enquanto.

- A nota de uma escala pode ser enviada ao placar mundial com as mesmas regras de qualquer música, inclusive pelo envio
  automático, se ligado. Escalas com as mesmas notas e tempos dividem o mesmo placar, em qualquer idioma ou som.
- "Placar online" virou "Placar mundial" (em inglês, "World ranking") nas telas, nos avisos, nos emails da conta, no README
  e na página de privacidade.
- Saiu o aviso de que a escala ficava fora do placar.

## 0.19.0 (2026-12-23)

Escalas de treino no placar local (pedido do dono). Textos novos só em pt e en por enquanto.

- A nota de uma escala de treino agora entra no placar local, como a de qualquer música (no tom e andamento
  originais, sem pulos, fora o Convidado). Continua fora do placar online: nunca é enviada.
- Escalas cantadas antes desta versão voltam ao placar local na primeira vez que a Biblioteca abre (as que não
  tiveram pulos).
- Coluna nova `sessions.exercise` no banco (o banco continua na versão 1 e abre nas versões anteriores).

## 0.18.1 (2026-12-22)

Textos novos da 0.15.0 à 0.18.0 nos 10 idiomas (de, es, fr, it, nl, pl, ru, uk, além de pt e en), para o lançamento.

## 0.18.0 (2026-12-22)

Contas na lista de usuários (pedido do dono). Textos novos só em pt e en por enquanto.

- Configurações > Usuários: uma linha por usuário. Com conta: "Editar conta" e "Sair"; sem login neste PC ou sem
  conta: "Entrar de novo na conta"/"Entrar numa conta" e "Sair". Os botões de conta saíram de Placar online e do menu
  de Quem vai cantar?.
- "Sair" substitui o "Tirar": sai da conta neste PC e tira o usuário da lista. Notas e gravações ficam; entrar de novo
  na mesma conta traz o usuário de volta.
- O Convidado não sai da lista e fica sempre em primeiro, nas Configurações e em Quem vai cantar?; os outros em
  ordem alfabética.

## 0.17.0 (2026-12-22)

Editar a conta online pelo programa (pedido do dono). Textos novos só em pt e en por enquanto.

- Configurações > Placar online > "Editar conta" (também no menu do usuário em Quem vai cantar?): trocar nome de
  usuário, email, senha e país, e excluir a conta. Senha, email e excluir pedem a senha atual, conferida num login à
  parte (que também evita o "reautenticar" do Supabase). O email só troca depois do link no endereço novo (e no atual,
  com "Secure email change"). Excluir apaga login, perfil e notas online; o usuário fica no PC, sem conta.
- "Esqueci a senha" na janela de entrar: o Supabase manda um código de 6 dígitos e a senha nova é digitada no próprio
  programa.
- Servidor: `supabase/migrations/20261222150000_account.sql` (`set_username`, `delete_account`) e os modelos de email
  `supabase/email/reset-password.html` (com o código) e `change-email.html`; passos em `supabase/EMAIL.md`.
- PRIVACY.md: excluir a conta agora é pelo programa; o país entrou na lista do que vai para o placar.

## 0.16.0 (2026-12-22)

Convidado, bandeiras no placar online e Ko-fi (pedidos do dono). Textos novos só em pt e en por enquanto.

- Convidado: um cantor fixo para cantar sem conta (também serve no primeiro uso sem internet). Fica só no histórico e
  nunca entra em placar nenhum, nem local nem online, nem com as sessões antigas dele (`COUNTS`). O id fica em
  `settings.guest_user`, sem mudar o formato do banco; o nome segue o idioma das telas. Sem menu (não liga conta nem
  troca de nome). Antes de cantar e no resultado aparece o aviso.
- Bandeira do país ao lado do nome no placar online (top da música, posição de quem está fora do top e o 1º lugar na
  lista Geral). O país é escolhido no cadastro (começa no do sistema) e pode ser trocado em Configurações > Placar
  online. Bandeiras em imagem (`country_flags`), porque o Windows não desenha bandeiras em emoji; nomes dos países do
  CLDR nos 10 idiomas. Servidor: `supabase/migrations/20261222120000_country.sql` (coluna `profiles.country`,
  `set_country`, e `top`/`board`/`places` com o país). Sem aplicar o SQL, tudo funciona sem bandeiras.
- Configurações > Aparência e idioma: "Apoiar o projeto" abre o Ko-fi no navegador.
- Configurações > Áudio: o medidor do microfone voltou.
- Quem vai cantar?: sem os botões "Entrar com uma conta" e "Criar conta" no rodapé (o cartão "Novo usuário" e as teclas
  E e C fazem o mesmo).

## 0.15.0 (2026-12-22)

Ouvir o microfone nas configurações e usuário sempre com conta (pedido do dono).

- Configurações > Microfone e detecção: "Ouvir o microfone no fone" (voz limpa) e o volume do retorno. Voz e efeitos
  ganhou o medidor do microfone e "Ouvir minha voz com os efeitos", para ajustar os efeitos cantando; cada mudança
  troca os efeitos na hora. Os dois desligam ao trocar de categoria ou sair e não ficam salvos. A calibração cala o
  retorno enquanto mede. `MicTest.listen` usa o mesmo retorno (`MonitorControl`) do canto, no volume salvo.
- Configurações > Áudio: sem o medidor do microfone (ficou em Microfone e detecção e em Voz e efeitos).
- Novo usuário (cartão "+" ou N) = "Criar conta" ou "Entrar com uma conta", com a explicação de que várias contas
  ficam conectadas juntas neste PC. Usuário só com nome existe apenas em compilação sem placar online; os que já
  existem continuam.
- Textos novos só em pt e en por enquanto.

## 0.14.0 (2026-12-21)

Buscar e baixar músicas do USDB dentro do programa (decisão do dono, por conta e risco dele, enquanto espera a
autorização do pessoal do USDB). `"usdb": {"enabled": false}` no config.json desliga tudo, e nenhum pedido sai.

- Crate `koq-usdb`: login, busca, download do `.txt` e cadastro, com o HTML do site todo em `site.rs`. Um pedido por
  vez, no mínimo 1 s entre pedidos, tempo limite de 10 s, até 3 tentativas em erro de servidor (esperas de 2 e 4 s),
  User-Agent `Kara-o-que/<versão> (+GitHub)`. Sessão caiu: refaz o login uma vez. A senha nunca vai para arquivo nem
  log. Página que o programa não entende fica em `<dados>/usdb-paginas` (todas com `KOQ_USDB_DEBUG=1`);
  `KOQ_USDB_DEMO=1` = USDB de mentira, sem rede.
- Tela "Buscar no USDB" (Biblioteca > Adicionar músicas, tecla B). Entrar com a conta do site; "Lembrar neste PC"
  guarda a senha no Gerenciador de Credenciais do Windows. Com senha guardada a caixa mostra pontos fixos e o olho fica
  cinza; o programa não entra sozinho, espera o Entrar ("Esquecer senha guardada" apaga). Criar conta pelo programa
  (termo de licença com espera de 5 s, como no site) ou pelo site.
- Busca com os campos do formulário do site: artista, título, edição, idioma, gênero, ano, criador, as 12 ordens do
  site (crescente ou decrescente), 30/50/100 por página, só douradas, só [SC], páginas Anterior/Próxima.
- Download como no navegador: abre a página do link, lê quantos segundos a conta precisa esperar (do script da
  página; 0 = sem espera; sem número, 25 s), espera e só então pede o `.txt`, que vai para "Para baixar" como
  "Artista - Título.txt", sem sobrescrever. Até 10 contagens ao mesmo tempo, mas os pedidos continuam um por vez. A
  fila lembra que enviar músicas próprias ao site reduz a espera, com link para usdb.animux.de. Erro, bloqueio ou
  login recusado param a fila inteira.
- Fila de músicas novas, do programa inteiro: continua fora da tela e ao reabrir (`<dados>/usdb-fila.json`), com
  andamento na barra lateral, Parar/Continuar e aviso "pronta para cantar". Com "Preparar músicas novas
  automaticamente" (Configurações > Músicas e separação, ligada por padrão), cada `.txt` baixado, e também os postos à
  mão em "Para baixar", segue para o preparo (ao abrir, com mais de 5 esperando, pergunta antes). Música que falhou
  mostra o motivo e não é tentada de novo sozinha.
- Preparo em linha de montagem: os áudios do YouTube baixam em paralelo ("Downloads do YouTube ao mesmo tempo",
  1 a 10, padrão 5) enquanto a voz é separada sempre uma por vez; música que chega no meio entra no preparo em
  andamento. Cada música mostra a sua etapa e a sua barra, que só anda para a frente.
- Adicionar músicas se atualiza sozinha durante o preparo e mostra as músicas ainda na contagem do site; os passos 2 e
  3 explicam que o USDB já põe o `.txt` na pasta e onde ligar ou desligar o preparo automático.

## 0.13.3 (2026-12-21)

- Escalas de treino nos 10 idiomas: a tela, os nomes das escalas e das notas (Dó Ré Mi em espanhol, francês, italiano,
  russo e ucraniano; C D E nas outras, com H no alemão e no polonês), a pasta e o título de cada escala saem no idioma
  do programa. Os READMEs nos 10 idiomas explicam as escalas e o filtro novo "Escalas" da Biblioteca.
- Teste novo: a tela de escala cabe na janela em todos os idiomas, passando pelos nomes de escala mais compridos.

## 0.13.2 (2026-12-21)

- **Piano das escalas com o mesmo volume em todas as notas**: as gravações do Salamander variam até 8 dB entre
  vizinhas (fá#3 e lá3 saíam 6 a 8 dB abaixo do dó4, então fá, sol e lá da escala de dó3 soavam bem mais baixos).
  Agora o volume do começo de cada nota (RMS dos primeiros 300 ms) é medido e igualado ao da mediana, com no máximo
  8 dB de correção (só os agudos extremos, acima de ré#7, ficam um pouco abaixo). O decaimento natural continua. Na
  escala de dó3, as 15 notas ficaram a 0,2 dB umas das outras (antes, 8 dB).

## 0.13.1 (2026-12-21)

- **Escalas com piano gravado**: o som padrão das escalas passa a ser um piano de cauda de verdade, o Salamander Grand
  Piano V3 de Alexander Holm (Yamaha C5, licença CC-BY 3.0; crédito em THIRD_PARTY.md e no instalador). São 29 notas
  gravadas, de 3 em 3 semitons, de C1 a C8, em mono e cortadas em 5 s (2,1 MB no programa). Cada nota toca a gravação
  mais próxima, reamostrada até 1,5 semitom. A afinação de cada gravação foi medida (o piano tem a afinação esticada
  dos pianos de verdade: até -26 cents nos graves e +60 nos agudos extremos) e o programa corrige para o temperamento
  igual, com o lá em 440 Hz. Na tela, a linha nova "Som" escolhe entre "Piano" e "Sintetizado".
- A mesma escala com outro som é outra escala: a marca no `.txt` passa a ser `#KOQ-EXERCISE:piano` ou `synth`.
- O título (e o nome da pasta) começa com "Escala" para as escalas ficarem juntas na lista:
  "Escala Dó3 Maior - Sobe e desce - 0,8s".
- `koq scale ... --sound piano|sintetizado`. As amostras são refeitas com
  `cargo run --release -p koq-media --example piano_samples -- PASTA_DO_SALAMANDER`.

## 0.13.0 (2026-12-21)

- **Escalas de treino**: Biblioteca > "Criar escala" (`Ctrl+E`). Escolhe a escala (maior, menor natural, harmônica e
  melódica, pentatônicas maior e menor, cromática, modos dórico, frígio, lídio, mixolídio e lócrio), o tom, a oitava (1 a
  6), a extensão (1 ou 2 oitavas), o sentido (sobe, desce, sobe e desce), a duração de cada nota (0,1 a 4 s), o espaço
  entre as notas (0 a 2 s) e as repetições (1 a 20). A tela mostra as notas e a duração total e lembra os últimos
  ajustes. **C** cria e abre.
- O programa grava o `.txt` do UltraStar (letra = nomes das notas, `#BPM:600`, 2 s antes da primeira nota, pausa de
  1,5 s entre repetições, uma frase por subida ou descida) e o áudio em FLAC, em `<pasta de músicas>/Escalas de
  treino/<título>/`. O `.txt` abre em outros programas do UltraStar.
- Áudio: um timbre sintetizado parecido com piano (parciais levemente esticados, duas cordas, martelo e abafador), sem
  arquivos de amostra. O detector do programa ouve as notas na altura certa (teste). Um piano de amostras gravadas pode
  entrar depois como outro instrumento (`koq_media::instrument::Instrument`).
- Uma escala com as mesmas notas e tempos (o mesmo hash) não é criada de novo: abre a que já existe ("Essa escala já
  existia"). Outra com o mesmo título ganha " (2)".
- **Escalas ficam fora do placar**: a marca `#KOQ-EXERCISE` no `.txt` faz a sessão ser salva fora do placar (local e
  online), como no tom ou andamento mudados. A Biblioteca mostra "Escala de treino" e tem o filtro "Escalas"; o
  resultado e a tela "Antes de cantar" avisam.
- `koq scale PASTA [...]` cria uma escala pela linha de comando.
- Textos novos em português e inglês (os outros 8 idiomas vieram na 0.13.3).

## 0.12.1 (2026-12-21)

- **Placar só no original** (decisão do dono): nota cantada em outro tom OU em outro andamento fica só no histórico,
  fora do placar local e do ranking online. Antes, o tom alterado contava no placar com a marca "tom +2". Vale também
  para as notas antigas: as de outro tom saem do placar e dos recordes, e continuam no Histórico. Uma nota de outro tom
  que estava na fila de envio não sai mais.
- O resultado avisa "Tom ou andamento mudado: fica só no histórico, fora do placar"; as linhas Tom e Andamento da tela
  "Antes de cantar" dizem o mesmo.
- Servidor: `supabase/migrations/20261221170000_original_only.sql` esconde do placar online as notas que já chegaram em
  outro tom (sem apagar) e recusa as próximas.

## 0.12.0 (2026-12-21)

- **Andamento**: na tela "Antes de cantar", a linha nova "Andamento" (teclas `,` e `.`) deixa a música de 50% a 150%
  do original, de 5 em 5, sem mudar o tom. Dá para mudar tom e andamento juntos: o mesmo `rubberband` do UVR faz os
  dois numa passada só, e o resultado fica no cache como os tons (a primeira vez leva cerca de um minuto).
- Letra, notas, rolagem, frases, curva da voz original, detector e pontuação andam junto com o áudio esticado: os
  segundos das notas são divididos pelo andamento (beats e BPM do `.txt` ficam iguais).
- Com o andamento fora do original, a nota fica só no histórico: fora do placar local e do ranking online (mais lento é
  mais fácil). O resultado avisa, e o Histórico, as Gravações e a tela de ouvir mostram "andamento 80%". O hash da
  música não muda. As gravações guardam o andamento (`speed` no JSON) e tocam a música no mesmo andamento.
- Banco: coluna nova `sessions.speed` (sem valor = original); o banco continua na versão 1 e abre nas versões
  anteriores, que também deixam essas notas fora do placar (elas são salvas como fora do placar).

## 0.11.8 (2026-12-21)

- Conta do YouTube: ao escolher "Arquivo de cookies", a caixa já mostra essa opção enquanto a janela de escolha do
  arquivo está aberta (antes continuava no navegador anterior). Cancelar a janela, ou o aviso antes de ligar, volta à
  opção anterior. As setas dessa caixa param nas pontas ("Desligada" e "Arquivo de cookies") em vez de dar a volta.
- README com um tutorial completo, ilustrado com imagens de todas as telas (feitas com os dados de demonstração dos
  testes: nenhum dado pessoal nem música de verdade), em português, inglês, alemão, espanhol, francês, italiano e, novos,
  holandês, polonês, russo e ucraniano. As outras línguas usam as imagens em inglês.
- O instalador põe as licenças (do programa e das bibliotecas: LGPL do LAME, MPL do Symphonia, OFL das fontes) em
  `<pasta do programa>\licencas`. THIRD_PARTY.md completo.

## 0.11.7 (2026-12-21)

- Configurações > Músicas e separação > "Conta do YouTube" (desligada por padrão): usa a conta de um navegador ou um
  arquivo cookies.txt para baixar vídeos com restrição de idade. Os cookies só vão ao yt-dlp na hora de baixar; o
  arquivo vai como cópia, apagada no fim. No Windows, Chrome e Edge trancam os cookies: o mais confiável é o Firefox ou
  o arquivo. Mensagens próprias para vídeo com restrição de idade e para conta que não deu para ler.
- A nuvem do cartão do usuário usa o mesmo verde da nuvem "enviada" do Histórico quando a conta está conectada, e
  cinza quando não está.

## 0.11.6 (2026-12-21)

- **Usuário único**: "cantor" vira "usuário". Sem conta, o usuário é local e funciona como o cantor de antes. Na tela
  "Quem vai cantar?", "Entrar com uma conta" (tecla E) e "Criar conta" (tecla C) põem a conta num usuário, e o nome dele
  passa a ser o nome de usuário público. Várias pessoas podem estar cada uma na sua conta no mesmo PC. Clique direito
  (ou tecla Menu) num usuário: entrar numa conta, sair da conta, renomear. Quem saiu da conta continua ligado a ela
  (nuvem cortada no cartão) e as notas esperam na fila até entrar de novo.
- Os logins ficam no Gerenciador de Credenciais do Windows, um por conta (só o token que renova o login, nunca a
  senha). O arquivo conta-online.json das versões anteriores é migrado e apagado; o usuário que já estava ligado a uma
  conta passa a ter o nome dela. Se outro usuário deste PC já tiver esse nome, o programa avisa para renomear antes.
- Configurações > Placar online: só "Enviar todas as notas sozinho" e a lista das contas, com a fila de cada uma.
- **Placar > Online** (aba nova, Tab troca): lista "Geral" das músicas do placar online com o 1º lugar, filtro "Só as que
  tenho" (←/→) e, à direita, o top 20 da música escolhida com os usuários deste PC em destaque e a posição deles mesmo
  fora do top. Tecla O em Recordes abre a música escolhida na aba Online. Precisa das funções `board` e `places` no
  servidor (supabase/migrations/20261221090000_board.sql).
- A nuvem "pode enviar" do Histórico fica cinza (antes azul).
- Gravação: o WAV é escrito numa linha própria. Antes ele era escrito junto com a análise do microfone, e uma demora do
  disco (D: é HD; medidas de 0,5 s e 12,8 s no log de travadas) parava a curva e a rolagem da letra enquanto a música
  seguia.

## 0.11.5 (2026-12-20)

- Em português o programa fala só em "placar": "Placar online" em Configurações, "Enviar ao placar online",
  e o mesmo no README, na página de privacidade e no email de confirmação. O inglês continua "ranking"; o espanhol
  passou a "clasificación en línea" (alemão, francês, italiano, holandês, russo e ucraniano já usavam o termo
  próprio de cada língua; o polonês mantém "ranking", que é a palavra comum lá).

## 0.11.4 (2026-12-20)

- Placar > Histórico: sessão completa e sem pulos que não pode ir ao ranking online ganha uma nuvem apagada que explica
  o motivo (falta entrar na conta, ou é de antes da 0.11 e não tem o resumo nota por nota que o servidor confere). A
  tecla O numa sessão que não pode ir diz o porquê.

## 0.11.3 (2026-12-20)

- Entrar e Criar conta (ranking online): um olho ao lado da senha mostra ou esconde o que foi digitado.

## 0.11.2 (2026-12-20)

- "Nome de usuária" vira "Nome de usuário" no programa, na página de privacidade e no README.

## 0.11.1 (2026-12-20)

- Ranking online: agora **você escolhe** o que vai. "Enviar ao ranking online" (tecla O) aparece no resultado, depois
  de salvar, e no Placar > Histórico (tecla O na linha escolhida, ou clique no ícone da nuvem). O ícone mostra o estado
  de cada sessão: pode enviar, na fila, enviada ou recusada. Só vão notas completas, no placar, sem pulos e que não são
  treino, de um cantor ligado à conta.
- Configurações > Ranking online > "Enviar todas as notas sozinho": desligado por padrão. Ligado, toda nota nova que
  vale recorde vai sem perguntar (o que a 0.11.0 fazia sempre).
- O link do email de confirmação abre a página de privacidade (`PRIVACY.md`, em português e inglês), que começa com
  "seu email está confirmado, volte ao programa"; antes abria um endereço `localhost` que não carregava. O email sai no
  idioma das telas (modelo em `supabase/email/`), e `supabase/EMAIL.md` explica o SMTP próprio (Brevo), necessário
  para quem não é da equipe do projeto receber o email.
- README novo, com imagens (feitas com a música de teste), em português, inglês, alemão, espanhol, francês e italiano.
- Inclui a 0.10.9 da main (retorno pela tecla G, voz de arquivo, acertos em verde...).
- Corrige: "Música inteira" no resultado aparecia em português em todos os idiomas.

## 0.11.0 (2026-12-18)

- Placar por música, não por arquivo: a mesma música em duas pastas, ou baixada de novo de outro lugar, soma no
  mesmo placar. A música é reconhecida pelas notas que valem pontos (altura, começo, duração, douradas) e pelo BPM;
  título, letra, capa, nomes de arquivo e `#GAP` não contam. Se uma nota muda, é outra música, com placar próprio.
- Os recordes antigos passam para o placar por música na primeira vez que a Biblioteca abre.
- Cada sessão guarda um resumo (nota, tempo e, por nota, quanto acertou e quão acima ou abaixo cantou), que o
  ranking online vai usar. Tudo continua funcionando sem internet; nada é enviado ainda.
- A nota continua a mesma conta de antes (faixa de ±0,5 semitom).
- Ranking online, lado do servidor (`supabase/`): perfis com nome de usuário, músicas, notas, e a função de envio que
  confere cada resumo (música certa, nota recontada nota por nota, tempo mínimo, regra ±0,5, limite de 20 envios por
  hora e 100 por dia). O placar mostra só o nome de usuário. O programa ainda não envia nada.
- Configurações > Ranking online (opcional): criar conta (nome de usuário público, email e senha), entrar, sair e
  escolher qual cantor deste computador é o da conta. As notas dele que valem recorde entram numa fila e vão para o
  ranking quando há internet (na hora, ao abrir o programa e a cada 5 minutos). Sem conta, nada muda.
- `koq song` mostra o hash da música (`--chart` grava o texto de onde ele sai) e `koq score --summary` grava o resumo.

## 0.10.9 (2026-12-20)

- Acertos em verde desligado: a caixa acertada fica com o mesmo verde do modo ligado (era turquesa); só a curva muda
  (toda branca com contorno). Ligado não mudou.
- "Ligar falhas curtas da curva" passa a ter padrão 0 (a curva quebra em toda falha); era 0,1 s na 0.10.8.

## 0.10.8 (2026-12-20)

- "Acertos em verde" (tecla L) vira função permanente e vale cantando com o microfone também (na 0.10.7 era teste, só
  com a voz de um arquivo): caixa acertada verde e a curva verde por cima dela, branca no resto, 5 px, sem contorno.
  Desligado: caixa turquesa e curva branca com contorno, como antes. Configurações > Começo da música > Ao cantar
  escolhe como começa (`ui.green_hits`, padrão ligado); ao ouvir uma gravação vale o mesmo.
- "Ligar falhas curtas da curva", no mesmo lugar (`ui.curve_gap_s`): falha da detecção (tempo sem altura) até esse
  tamanho é ligada por cima. Padrão 0,1 s, de 0 a 0,5 em passos de 0,05; 0 = quebra em toda falha, como a 0.10.7 e o
  Karaokê 1.x. Só o desenho: a nota não muda.
- Tolerância de acerto fica em ±0,5 semitom como padrão (desde a 0.8.4; era "para testar").

## 0.10.7 (2026-12-19, TESTE)

- A altura da voz é medida 60 vezes por segundo, como no Karaokê 1.x (120 da 0.10.2 à 0.10.6).
- A curva quebra em todo ponto sem altura, como no 1.x. Antes, um buraco de até 0,1 s era ligado por cima, e a
  curva parecia mais contínua do que a detecção.
- Tecla L, só com a voz de um arquivo (teste): cores do 1.x. Caixa acertada verde (90,235,130), a linha fica verde
  (120,255,150) por cima dela e branca no resto, 5 px, sem contorno nem halo. Padrão continua o de antes.
- Com a voz de um arquivo, a tela mostra os valores da detecção (YIN, volume mínimo, janela, faixa, análises por
  segundo, tolerância, atraso e dobra de oitava), para conferir com o 1.x.
- A linha de teclas embaixo encolhe quando não cabe na janela.

## 0.10.6 (2026-12-19, TESTE)

- Voz de um arquivo no lugar do microfone: a voz do arquivo também toca na caixa, junto com a música e alinhada a ela,
  sem ganho nem efeitos (faixa extra da saída). Cantando, G desce o volume dela em degraus de 20% até o mudo e Shift+G
  sobe; o detector continua recebendo o arquivo sem ganho nenhum.

## 0.10.5 (2026-12-18, TESTE)

- Teste para comparar com o Karaokê 1.x: "Voz de um arquivo no lugar do microfone", em Antes de cantar. A música toca e
  cada amostra que chega do microfone é trocada pela do arquivo no mesmo ponto da música; o relógio, os blocos, o
  detector e o desenho continuam os do microfone de verdade. O arquivo precisa começar junto com a música (gravação ou
  voz exportada sem efeitos). Não grava nem salva a sessão. O microfone continua precisando estar ligado.

## 0.10.4 (2026-12-18)

- Tecla G cantando: desce o volume da sua voz na caixa nos mesmos degraus de M e V (100, 80, 60, 40, 20%, mudo, de novo
  100%); Shift+G sobe até 100% (0 dB). Mudo desliga o retorno. Só o retorno: a gravação não muda. Fica salvo.

## 0.10.3 (2026-12-18)

- A curva da 0.10.2 vira o padrão (o dono preferiu): 120 análises por segundo e a ponta sem os 25 ms de espera.

## 0.10.2 (2026-12-18, TESTE)

- Curva mais rápida, para comparar: a altura da voz é calculada 120 vezes por segundo (era 60) e a ponta não fica mais
  25 ms antes do agora. Medido em silêncio no microfone de teste: o ponto mais novo chega 24 ms depois do agora
  (mediana; era 29) e a ponta oscila em média 5,8 ms de um quadro para o outro (era 2,1, escondido pelo amortecedor).

## 0.10.1 (2026-12-18)

- Tecla G cantando: liga e desliga a voz na caixa com a música tocando (salva, como a opção da tela Antes de cantar).
- Caixas das notas: o roxo antes da agulha passar fica tão opaco quanto o verde do acerto (as douradas continuam
  como estavam).

## 0.10.0 (2026-12-18)

- Os 10 idiomas do Karaokê 1.x, nas telas e no instalador: português, inglês, espanhol, francês, alemão, italiano,
  holandês, polonês, russo e ucraniano. Traduções nossas, sem revisão de falantes nativos. Windows em outro idioma
  mostra inglês. Separador de milhar, vírgula decimal e data seguem o idioma.
- Aviso do UVR ao abrir: se o Kara-o-que-Setup não conseguiu instalar o Ultimate Vocal Remover, o programa lembra a
  cada abertura (abrir a página de downloads, continuar ou não lembrar mais). Some sozinho quando o UVR aparece.

## 0.9.2 (2026-12-18)

- Corrige: com "Ouvir minha voz na caixa" ligado, o clique no Cantar às vezes não pegava. A linha do volume do retorno
  deixava a tela Antes de cantar mais alta que a janela, e a metade de baixo do botão ficava fora da área que recebe
  cliques. Agora as opções rolam quando não cabem e os botões ficam sempre inteiros embaixo.
- A tela Antes de cantar mostra o retorno como está salvo também quando a música já estava aberta.

## 0.9.1 (2026-12-18)

- Corrige: a tela Antes de cantar ficava parada em "Abrindo a música". A 0.9.0 lia a opção do retorno ao vivo
  enquanto já segurava as configurações, e o programa esperava por ele mesmo.

## 0.9.0 (2026-12-18)

- Etapa 8, retorno ao vivo: "Ouvir minha voz na caixa" na tela Antes de cantar (com volume, -20 a +20 dB) e em
  Configurações > Voz e efeitos. Desligado por padrão. A voz sai pela saída do programa com os efeitos de Voz e efeitos
  quando eles estão ligados: equalizador, compressor, limitador sem olhar adiante (não soma atraso) e reverb (somado
  em mono). Os efeitos rodam em blocos de 128 amostras (2,7 ms a 48 kHz), ~9% do tempo real no pior caso (igreja).
- `koq stress --fx [--church]` e `koq sim` (arranjo KoqFx) testam o retorno com os efeitos.

## 0.8.11 (2026-12-18)

- Sai a importação dos dados do Karaokê 1.x (botão em Cantores, `koq import` e o código), a pedido do dono: ele já
  trouxe os dados no PC. As gravações antigas continuam abrindo de onde estão.

## 0.8.10 (2026-12-18)

- Ponteiro de afinação de -1 a +1 semitom (era ±0,5), a pedido do dono: verde dentro da caixa (±0,5, onde a nota conta),
  amarelo até 0,75, vermelho depois; marcas em 0 e ±0,5.

## 0.8.9 (2026-12-18)

- Ponta da curva sem trancos: medido, a posição da música anda lisa (desvio de 0,02 ms), mas os pontos da curva chegam
  em rajadas (0 a 3 por quadro de tela) e a ponta oscilava ±15 ms em volta do agora. A curva agora vai até 25 ms antes
  do agora, com o último trecho interpolado, e a ponta desliza junto com a música.
- Geometria do Karaokê 1.x: dois semitons de folga em cima e embaixo (antes, pelo menos 16 semitons na tela), bolinha
  de 6 px e a letra com 135 px de altura, o que deixa mais tela para as notas.

## 0.8.8 (2026-12-18)

- Ponteiro de afinação no canto de baixo da tela de canto: mostra de -0,5 a +0,5 semitom o quanto a voz está fora do
  centro da nota (zero para cima, abaixo do tom à esquerda, acima à direita). Sem voz ou fora das notas, fica parado
  onde estava, apagado. Tecla P liga e desliga; em Configurações, "Mostrar o ponteiro de afinação" (padrão ligado). Só
  mostra: a nota continua contando pela caixa.
- Caixas das notas cheias em violeta (douradas em amarelo), curva da voz branca e bolinha branca pequena na ponta, como
  no Karaokê 1.x. O acerto continua turquesa por dentro da caixa.

## 0.8.7 (2026-12-18)

- Tela de canto: volta o visual de antes da 0.8.6 (caixas com contorno, curva turquesa com brilho, bolinha, linha do
  agora tracejada, escala com pelo menos 16 semitons), a pedido do dono. Fica só a janela de tempo do Karaokê 1.x
  (agora a 20% da largura, 5 s à frente), que era o que deixava a tela pesada. A curva tem cor fixa de novo (sai a cor
  pela distância da 0.8.5).

## 0.8.6 (2026-12-18)

- Tela de canto com o desenho do Karaokê 1.x, a pedido do dono: uma faixa por semitom (sustenidos mais escuros), caixas
  cheias em azul (douradas em amarelo, livres em cinza, a que soa mais clara), trecho acertado em verde por dentro, curva
  de 5 px (branca fora das notas; nas notas, verde a vermelha pela distância), bolinha branca na ponta, linha do agora
  vermelha, nomes dos semitons em cinza, curva da voz original de 3 px. Mesma janela de tempo: agora a 20% da largura e
  5 s à frente (antes 34% e 7,3 s): as notas passam 1,8 vez mais rápido e se veem menos caixas à frente. Dois semitons
  de folga em cima e embaixo (antes, pelo menos 16 semitons na tela).
- O rastro da curva quando a voz some (0.8.4) saiu.
- Volume da voz por música, ao ouvir gravações: de -30 a +30 dB (era -24 a +24); o total pode ficar abaixo de zero.
- A versão aparece embaixo da barra lateral.

## 0.8.5 (2026-12-18)

- A curva da voz muda de cor pela distância até a nota: verde na nota, amarela a meio semitom, vermelha a um semitom
  ou mais (fora das notas, a cor da voz). Só desenho: a nota não muda.

## 0.8.4 (2026-12-18)

- Tolerância de acerto: ±0,5 semitom (era ±0,75), a pedido do dono, para testar. A caixa da nota é desenhada com a
  altura da faixa de acerto (1 semitom). Notas antigas foram calculadas com ±0,75.
- Volume da música de volta na tecla M (cantando e ouvindo gravações).
- Quando a voz some, a curva segue na mesma altura e apaga em 0,6 s, com a bolinha junto; quando a voz volta, salta
  para a altura nova. Só desenho: a nota não muda.
- Diagnóstico: o volume e o limiar da voz original aparecem já com o ganho de "volume igual entre músicas", o volume em
  que ela toca. Dá para comparar direto com o volume do microfone ao ajustar o ganho da placa.

## 0.8.3 (2026-12-18)

- O sinal de voz ouvida troca de cor no mesmo quadro, sem desbotar: verde só quando volume e rigor passam juntos.
- Cantar: a Biblioteca mostra o passo 2 quando o cantor já foi escolhido.

## 0.8.2 (2026-12-18)

- `koq score --tolerance SEMITONS`: recalcula a nota de uma gravação com outra tolerância de acerto, só para medir.
  O programa continua com ±0,75 semitom.

## 0.8.1 (2026-12-18)

- Tela de canto: a barra do microfone fica vermelha por meio segundo a cada estouro, e ao lado dela um sinal verde
  quando o detector ouve a voz (passou no volume mínimo e no rigor da detecção) e vermelho quando algum dos dois barrou.
- Nome de cada semitom (C4, D4...) à esquerda das notas, como no Karaokê 1.x.
- O volume do instrumental passou da tecla M para a I (cantando e ouvindo gravações), como no Karaokê 1.x.
- Instalador: o runtime do Visual C++ ia para uma pasta errada; agora fica ao lado do programa.

## 0.8.0 (2026-12-18)

- Instalador: `installer\build.ps1` gera `dist\Kara-o-que-Setup.exe` (Inno Setup, só para o usuário, sem
  administrador). Pergunta o idioma (português ou inglês), que vira o idioma inicial do programa até ser trocado em
  Configurações, e oferece baixar o Ultimate Vocal Remover 6 do site oficial (versão indicada pela placa de vídeo,
  SHA-256 conferido), como o do Karaokê 1.x. Desinstalar deixa dados, gravações e músicas.
- O runtime do Visual C++ vai ao lado do programa: abre num PC que nunca o instalou.
- Ícone do programa (o mesmo do Karaokê 1.x) no lugar do ícone padrão do Flutter.

## 0.7.3 (2026-12-18)

- A gravação vem ligada por padrão numa instalação nova (Configurações > Começo da música muda; quem já escolheu
  continua com a sua escolha).

## 0.7.2 (2026-12-18)

- Só conta como pulo o que o cantor pediu (setas, barra). Antes, um buraco de mais de 0,25 s no microfone também
  contava, e a música saía do placar sem o cantor ter pulado nada (aconteceu com a Q-22).

## 0.7.1 (2026-12-17)

- `travadas.log` anota também o que atrasa o ponto da música na tela sem parar os quadros: leitura atrasada, análise
  lenta, música tocando sem ponto ouvido e o instante de cada falha do microfone.

## 0.7.0 (2026-12-17)

- Adicionar músicas (Biblioteca, Ctrl+N): abre o USDB e a pasta de entrada (`Para baixar`, dentro da primeira pasta de
  músicas). Cada `.txt` com link do YouTube vira uma pasta pronta para cantar: o yt-dlp baixa a música e o UVR separa voz
  e instrumental, com os mesmos parâmetros do 1.x. O `.txt` só sai da entrada quando tudo deu certo; uma falha não para
  as outras; parar deixa tudo como estava.
- Andamento real da separação (o processo filho do UVR, como no 1.x) e tempo restante; se o canal não abrir, usa a linha
  de comando e estima pelas músicas anteriores.
- Na primeira vez baixa yt-dlp, Deno e o modelo MB-Roformer-Kim dos sites oficiais, conferindo o SHA-256 e continuando de
  onde parou. Sem o UVR, mostra a página dele.
- Configurações > Músicas: modelo de separação (os do UVR que separam a voz).
- Avisa quando o preparo termina, e fechar o programa no meio pergunta antes.

## 0.6.2 (2026-12-17)

- O diagnóstico mostra o pico do microfone na música e avisa se ele estourou.
- O diagnóstico conta as travadas da tela (mais de 0,1 s sem quadro novo durante a música), e cada música aberta deixa
  uma linha em `travadas.log`, na pasta de dados, com as travadas e as falhas de áudio.

## 0.6.1 (2026-12-17)

Do primeiro teste do dono, o que o 1.x tinha e faltava aqui:

- Curva da voz original no canto e nas gravações (C mostra e esconde; configuração para começar ligada ou não).
- Forma de onda com duas camadas na mesma escala: música e voz original (na gravação, música e a sua voz), com a
  precisão de cada frase embaixo.
- Painel de diagnóstico (D): volume e periodicidade contra os limiares, no microfone e na voz original, e o estado do
  áudio.

## 0.6.0 (2026-12-17)

- Gravações: lista por cantor, ouvir com a curva da voz, volumes, efeitos e ganho (geral e por música), exportar em
  MP3 ou WAV (só a voz ou com a música) e apagar.
- Placar: recordes por música com os melhores de cada cantor, e histórico de todas as sessões.
- Configurações: dispositivos, medidor e sensibilidade do microfone, calibração do atraso, voz e efeitos, volumes
  ao abrir, gravações, pastas, idioma, tela cheia (F11) e cantores.
- Tom de -6 a +6 semitons antes de cantar, lembrado por cantor e música (usa o `rubberband` do UVR).
- Mesmo volume em todas as músicas (-18 LUFS), sem mudar os arquivos.
- Dispositivos: avisa o que foi ligado e desligado. Se o microfone ou a saída cair no meio da música, ela para, volta
  sozinha ao começo da frase quando o dispositivo voltar e não conta como pulo.
- Português e inglês, escolhidos pelo idioma do Windows ou nas configurações.
- Exemplo `listen` (`koq-api`): ouve e exporta uma gravação sem interface.

## 0.5.0 (2026-12-17)

- Primeira interface, com o tema Palco: quem vai cantar, biblioteca com busca pela letra, antes de cantar, tela de
  canto com a curva contínua da voz e resultado. Tudo funciona só com o teclado.
- Canto ao vivo (`koq-audio/live.rs`): a nota é calculada pelo ponto da música que o cantor ouviu, 60 vezes por
  segundo de voz, sem depender da velocidade da tela.
- Salva a nota e a gravação nos formatos do 1.x; a gravação leva o nome de arquivo igual ao de lá.
- Na primeira vez, oferece trazer os dados do Karaokê 1.x. Se a pasta de gravações foi escolhida lá, as novas vão
  para a subpasta `Kara-o-que` dela.
- Exemplo `sing` (`koq-api`): canta sem interface e sem microfone, para comparar a nota ao vivo com `koq score`.

## 0.4.0 (2026-12-17)

- Dados (`koq-store`), ainda sem interface: banco com as mesmas tabelas do 1.x, `config.json` com as mesmas
  chaves, gravações em FLAC + JSON no mesmo formato e limite de espaço que só apaga as gravações novas.
- Importação do Karaokê 1.x por cópia, que pode ser repetida sem duplicar e não altera nada do 1.x.
- Comandos `koq import`, `history`, `top`, `recordings`, `record` e `resave`.
- `scripts/compare_data.py` confere tudo contra o Python numa cópia dos dados do PC.

## 0.3.0 (2026-12-17)

- Núcleo (`koq-core`), ainda sem interface: leitura do `.txt` do UltraStar, detector YIN e curva de
  afinação, pontuação (pulos, recomeço, volta automática, tom, oitava) e efeitos da voz (equalizador,
  compressor, ganho com limitador, reverb), todos com a mesma conta do Python.
- Comandos `koq song`, `curve`, `score` e `fx`.
- `scripts/compare_python.py` confere tudo contra o programa em Python, nas gravações do PC.

## 0.2.3 (2026-12-16)

- `koq stress --monitor-gain 0..1`: volume do retorno ao vivo, para testar com o fone perto do microfone.

## 0.2.2 (2026-12-16)

- `koq latency` e `stress` mostram, em cada salto do microfone avisado pelo Windows, quantos ms faltam e o
  intervalo entre as chamadas: separa perda antes do programa (USB, driver) de atraso do nosso lado.

## 0.2.1 (2026-12-16)

- `koq stress --with` reprovava à toa: contava a fila do microfone que enchia depois da medição, enquanto
  esperava o outro programa terminar.

## 0.2.0 (2026-12-16)

- Motor de áudio (`koq-audio`), ainda sem interface: música na memória, fila de 2 s do microfone,
  gravação alinhada pelos relógios das placas, retorno ao vivo com folga que se ajusta, contadores de
  falha com hora e teste de latência portado do Python.
- Decodificação de mp3, ogg, flac, wav e m4a já na taxa da placa (`koq-media`).
- Comandos `koq devices`, `latency`, `stress`, `play`, `decode` e `sim`.
- Estresse simulado em todo commit: 12 cenários de 30 min, e o arranjo do Open Karaoke nos mesmos.

## 0.1.0 (2026-12-16)

- Esqueleto: workspace Rust, app Flutter para Windows que mostra a versão vinda do Rust, script de
  instalação do ambiente e compilação automática no GitHub.
