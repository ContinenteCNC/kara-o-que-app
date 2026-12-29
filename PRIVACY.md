# Privacidade · Privacy

> **Chegou aqui pelo link do email?** Seu email está confirmado. Volte ao Kara-o-que? e entre com seu email e senha
> em Configurações > Placar mundial.
>
> **Came here from the email link?** Your email is confirmed. Go back to Kara-o-que? and sign in with your email and
> password under Settings > World ranking.

[Português](#português) · [English](#english)

## Português

O Kara-o-que? funciona inteiro no seu computador, sem conta e sem internet. Só o **placar mundial** e o **USDB**, ambos
opcionais, mandam dados seus para fora. Sem conta, nenhum dado seu é enviado. Ao abrir, o programa pergunta ao GitHub se
há uma versão nova (abaixo), sem mandar nada sobre você.

### O que fica só no seu computador
Gravações da sua voz, músicas, histórico, cantores e configurações. Nada disso é enviado, nem com conta, a não ser a voz
das sessões que você mandar ao placar mundial (abaixo).

### O que vai para o placar mundial (só com conta)
- **Email e senha**: para entrar e para o email de confirmação. O email nunca aparece no placar. A senha é guardada
  pelo Supabase só como hash.
- **Nome de usuário**: o nome público que você escolhe. Aparece no placar.
- **País** (opcional): só para a bandeira ao lado do nome no placar. Sem país, não há bandeira.
- **Cada nota que você envia**: a nota (0 a 10000), o tom, a data e um resumo da sessão (quanto acertou em cada nota
  da música e quão acima ou abaixo cantou), para o servidor conferir que a nota é possível.
- **A música**: artista, título e as notas que valem pontos (alturas, tempos, BPM). A letra não vai.
- **As notas com a letra, só se você compartilhar**: nas músicas que você criou no programa, dá para deixar que outras
  pessoas as cantem. A janela de enviar a nota traz essa opção já marcada: desmarque se não quiser. Com "Não perguntar de
  novo", a sua resposta vale para as próximas músicas criadas aqui, até você clicar em "Voltar a perguntar", em
  Configurações > Placar mundial. O envio automático de notas nunca manda isto. Vão o título, o artista, o
  idioma, as notas, a letra com os tempos e o link do YouTube; o áudio, não. Qualquer pessoa com conta que ouvir uma sessão
  dessa música pode baixar. Compartilhe só letras que você pode divulgar. Você para quando quiser, em Placar > Mundial;
  quem já baixou fica com a cópia. Retirar a sua sessão dessa música também tira do ar.
- **A sua voz, junto de cada nota**: a gravação comprimida, a curva do que você cantou e, se a música veio do USDB pelo
  programa, o número dela lá. Serve para outros ouvirem e como evidência da nota. O programa pede a sua autorização;
  sem ela, nem a nota vai. Qualquer pessoa com conta pode ouvir. Fica lá só a sua melhor sessão em cada música.
- **Versão do programa** e o idioma das telas (este só para escolher o idioma do email de confirmação).

Por padrão uma sessão só vai quando você escolhe ("Enviar ao placar mundial", no resultado ou no Histórico). Se você
autorizar o envio automático na sua conta, toda nota nova que vale recorde vai com a voz, sem perguntar de novo. Você pode
retirar uma sessão quando quiser: a nota, a voz e a curva saem do servidor na hora, mas quem já ouviu pode ter ficado com
uma cópia.

### USDB (só se você usar "Buscar no USDB")
O programa conversa direto com o site [USDB](https://usdb.animux.de/), como o seu navegador faria: manda o seu
usuário e senha do USDB para entrar, as buscas que você faz e os pedidos dos `.txt` que você escolhe (e, se você criar
uma conta pelo programa, os dados do cadastro, direto para o site). Nada disso passa pelo projeto Kara-o-que?. Com
"Lembrar neste PC", a senha fica no Gerenciador de Credenciais do Windows, nunca em arquivo ou log. A privacidade
desses dados é a do próprio USDB. `"usdb": {"enabled": false}` no `config.json` desliga tudo.

### Criar músicas (só se você usar)
A análise roda toda no seu computador: a música, a voz e as notas não saem dele, a não ser as notas e a letra que você compartilhar (acima). "Buscar a letra" manda o artista e o título
que você escreveu ao [LRCLIB](https://lrclib.net/). Um link do YouTube é aberto direto no YouTube. Os modelos da análise são
baixados do [Hugging Face](https://huggingface.co/privacy), igual para todo mundo. Como em qualquer acesso, esses sites veem o
endereço IP.

### Versão nova
Ao abrir, o programa pede ao [GitHub](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement),
onde ele é publicado, qual é a última versão. O pedido é igual para todo mundo: não leva nome, conta, músicas nem a versão que
você tem. Como em qualquer acesso à internet, o GitHub vê o endereço IP. O instalador só é baixado, também do GitHub, se
você mandar. Sem internet, nada acontece.

### Onde e com quem
- Os dados ficam no [Supabase](https://supabase.com/privacy), na região de São Paulo (Brasil).
- Os emails de confirmação saem por um serviço de envio de emails (SMTP) contratado pelo projeto, que recebe só o
  endereço e o texto do email.
- Não há anúncios, rastreadores nem venda de dados. Os dados servem só para o placar.

### Seus direitos (LGPD)
No próprio programa (Configurações > Placar mundial > Editar conta) você troca o nome de usuário, o email, a senha e o
país, e exclui a conta. Excluir a conta apaga na hora o login, o perfil, todas as notas, todas as vozes enviadas e as letras compartilhadas. Para qualquer outro
pedido (ver ou corrigir dados), abra uma [issue no GitHub](https://github.com/ContinenteCNC/kara-o-que-app/issues)
(não escreva seu email nela: diga só o nome de usuário; a resposta combina o resto).

Responsável: quem mantém o projeto [ContinenteCNC/kara-o-que-app](https://github.com/ContinenteCNC/kara-o-que-app).

## English

Kara-o-que? runs entirely on your computer, with no account and no internet. Only the **world ranking** and **USDB**,
both optional, send your data out. Without an account, none of your data is sent. When it opens, the program asks GitHub
whether there is a new version (below), without sending anything about you.

### What stays on your computer
Recordings of your voice, songs, history, singers and settings. None of it is sent, not even with an account, except the
voice of the sessions you send to the world ranking (below).

### What goes to the world ranking (account only)
- **Email and password**: to sign in and for the confirmation email. The email is never shown in the ranking. Supabase
  keeps the password only as a hash.
- **Username**: the public name you choose. It is shown on the scoreboard.
- **Country** (optional): only for the flag next to the name on the scoreboard. No country, no flag.
- **Each score you send**: the score (0 to 10000), the key, the date and a summary of the session (how much of each
  note you hit and how far above or below you sang), so the server can check the score is possible.
- **The song**: artist, title and the notes that score (pitches, timing, BPM). The lyrics are not sent.
- **The notes with the lyrics, only if you share them**: for songs you created in the program, you can let other people sing
  them. The window for sending the score has this option already checked: uncheck it if you don't want it. With "Don't ask
  again", your answer applies to the next songs created here, until you click "Ask again" in Settings > World ranking. The
  automatic sending of scores never sends this. It sends the title, the artist, the
  language, the notes, the timed lyrics and the YouTube link; not the audio. Anyone with an account who listens to a session
  of that song can download them. Share only lyrics you are allowed to publish. You can stop at any time, in Scores > World;
  people who already downloaded them keep their copy. Withdrawing your session of that song also takes them down.
- **Your voice, together with each score**: the compressed recording, the curve of what you sang and, if the song came
  from USDB through the program, its number there. It lets others listen and serves as evidence of the score. The program
  asks for your permission; without it, the score does not go either. Anyone with an account can listen. Only your best
  session in each song stays there.
- **Program version** and the screen language (the latter only to pick the language of the confirmation email).

By default a session only goes when you choose it ("Send to the world ranking", on the result screen or in History). If
automatic sending is turned on (one switch for every account on the computer, in Settings > World ranking), every new
record-eligible score goes with the voice, without asking again. You
can withdraw a session at any time: the score, the voice and the curve leave the server right away, but people who already
listened may have kept a copy.

### USDB (only if you use "Search USDB")
The program talks directly to the [USDB](https://usdb.animux.de/) website, as your browser would: it sends your USDB
username and password to sign in, the searches you make and the requests for the `.txt` files you pick (and, if you
create an account from the program, the sign-up data, straight to the site). None of it goes through the Kara-o-que?
project. With "Remember on this PC", the password stays in the Windows Credential Manager, never in a file or log.
USDB's own privacy terms apply to this data. `"usdb": {"enabled": false}` in `config.json` turns it all off.

### Create songs (only if you use it)
The analysis runs entirely on your computer: the song, the voice and the notes never leave it, except the notes and lyrics you share (above). "Find lyrics" sends the artist and
the title you typed to [LRCLIB](https://lrclib.net/). A YouTube link is opened directly on YouTube. The analysis models are
downloaded from [Hugging Face](https://huggingface.co/privacy), the same for everyone. As with any access, these sites see the IP
address.

### New version
When it opens, the program asks [GitHub](https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement),
where it is published, which version is the latest. The request is the same for everyone: it carries no name, account, songs
or the version you have. As with any internet access, GitHub sees the IP address. The installer is only downloaded, also from
GitHub, if you ask for it. Without internet, nothing happens.

### Where and with whom
- The data is stored at [Supabase](https://supabase.com/privacy), in the São Paulo region (Brazil).
- Confirmation emails go out through an email sending service (SMTP) used by the project, which receives only the
  address and the text of the email.
- No ads, no trackers, no selling of data. The data is used only for the ranking.

### Your rights
In the program itself (Settings > World ranking > Edit account) you change the username, email, password and country,
and delete the account. Deleting the account immediately deletes the login, the profile, every score, every voice sent and the shared lyrics. For any
other request (see or correct data), open a [GitHub issue](https://github.com/ContinenteCNC/kara-o-que-app/issues)
(do not write your email there: give only your username; the reply arranges the rest).

Controller: the maintainer of [ContinenteCNC/kara-o-que-app](https://github.com/ContinenteCNC/kara-o-que-app).
