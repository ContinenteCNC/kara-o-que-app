# Privacidade · Privacy

> **Chegou aqui pelo link do email?** Seu email está confirmado. Volte ao Kara-o-que? e entre com seu email e senha
> em Configurações > Placar mundial.
>
> **Came here from the email link?** Your email is confirmed. Go back to Kara-o-que? and sign in with your email and
> password under Settings > World ranking.

[Português](#português) · [English](#english)

## Português

O Kara-o-que? funciona inteiro no seu computador, sem conta e sem internet. Só o **placar mundial** e o **USDB**, ambos
opcionais, mandam dados para fora. Sem conta, nada sai do seu computador.

### O que fica só no seu computador
Gravações da sua voz, músicas, histórico, cantores e configurações. Nada disso é enviado, nem com conta, a não ser a voz
das sessões que você escolher deixar outros ouvirem (abaixo).

### O que vai para o placar mundial (só com conta)
- **Email e senha**: para entrar e para o email de confirmação. O email nunca aparece no placar. A senha é guardada
  pelo Supabase só como hash.
- **Nome de usuário**: o nome público que você escolhe. Aparece no placar.
- **País** (opcional): só para a bandeira ao lado do nome no placar. Sem país, não há bandeira.
- **Cada nota que você envia**: a nota (0 a 10000), o tom, a data e um resumo da sessão (quanto acertou em cada nota
  da música e quão acima ou abaixo cantou), para o servidor conferir que a nota é possível. A sua voz não vai junto.
- **A música**: artista, título e as notas que valem pontos (alturas, tempos, BPM). A letra não vai.
- **A sua voz, só nas sessões em que você escolher "Deixar outros ouvirem"**: a gravação comprimida, a curva do que você
  cantou e, se a música veio do USDB pelo programa, o número dela lá. O programa pergunta em cada sessão; o envio
  automático de notas não inclui a voz. Qualquer pessoa com conta pode ouvir. Você pode parar de deixar no Histórico: os
  arquivos saem do servidor na hora, mas quem já ouviu pode ter ficado com uma cópia.
- **Versão do programa** e o idioma das telas (este só para escolher o idioma do email de confirmação).

Por padrão uma nota só vai quando você escolhe ("Enviar ao placar mundial", no resultado ou no Histórico). Se você
ligar "Enviar todas as notas sozinho", toda nota nova que vale recorde vai sem perguntar.

### USDB (só se você usar "Buscar no USDB")
O programa conversa direto com o site [USDB](https://usdb.animux.de/), como o seu navegador faria: manda o seu
usuário e senha do USDB para entrar, as buscas que você faz e os pedidos dos `.txt` que você escolhe (e, se você criar
uma conta pelo programa, os dados do cadastro, direto para o site). Nada disso passa pelo projeto Kara-o-que?. Com
"Lembrar neste PC", a senha fica no Gerenciador de Credenciais do Windows, nunca em arquivo ou log. A privacidade
desses dados é a do próprio USDB. `"usdb": {"enabled": false}` no `config.json` desliga tudo.

### Onde e com quem
- Os dados ficam no [Supabase](https://supabase.com/privacy), na região de São Paulo (Brasil).
- Os emails de confirmação saem por um serviço de envio de emails (SMTP) contratado pelo projeto, que recebe só o
  endereço e o texto do email.
- Não há anúncios, rastreadores nem venda de dados. Os dados servem só para o placar.

### Seus direitos (LGPD)
No próprio programa (Configurações > Placar mundial > Editar conta) você troca o nome de usuário, o email, a senha e o
país, e exclui a conta. Excluir a conta apaga na hora o login, o perfil, todas as notas e todas as vozes enviadas. Para qualquer outro
pedido (ver ou corrigir dados), abra uma [issue no GitHub](https://github.com/ContinenteCNC/kara-o-que-app/issues)
(não escreva seu email nela: diga só o nome de usuário; a resposta combina o resto).

Responsável: quem mantém o projeto [ContinenteCNC/kara-o-que-app](https://github.com/ContinenteCNC/kara-o-que-app).

## English

Kara-o-que? runs entirely on your computer, with no account and no internet. Only the **world ranking** and **USDB**,
both optional, send data out. Without an account, nothing leaves your computer.

### What stays on your computer
Recordings of your voice, songs, history, singers and settings. None of it is sent, not even with an account, except the
voice of the sessions you choose to let others listen to (below).

### What goes to the world ranking (account only)
- **Email and password**: to sign in and for the confirmation email. The email is never shown in the ranking. Supabase
  keeps the password only as a hash.
- **Username**: the public name you choose. It is shown on the scoreboard.
- **Country** (optional): only for the flag next to the name on the scoreboard. No country, no flag.
- **Each score you send**: the score (0 to 10000), the key, the date and a summary of the session (how much of each
  note you hit and how far above or below you sang), so the server can check the score is possible. Your voice is not
  sent with it.
- **The song**: artist, title and the notes that score (pitches, timing, BPM). The lyrics are not sent.
- **Your voice, only in the sessions where you choose "Let others listen"**: the compressed recording, the curve of what
  you sang and, if the song came from USDB through the program, its number there. The program asks for each session;
  sending scores automatically does not include the voice. Anyone with an account can listen. You can stop in History:
  the files leave the server right away, but people who already listened may have kept a copy.
- **Program version** and the screen language (the latter only to pick the language of the confirmation email).

By default a score only goes when you choose it ("Send to the world ranking", on the result screen or in History). If
you turn on "Send every score automatically", every new record-eligible score goes without asking.

### USDB (only if you use "Search USDB")
The program talks directly to the [USDB](https://usdb.animux.de/) website, as your browser would: it sends your USDB
username and password to sign in, the searches you make and the requests for the `.txt` files you pick (and, if you
create an account from the program, the sign-up data, straight to the site). None of it goes through the Kara-o-que?
project. With "Remember on this PC", the password stays in the Windows Credential Manager, never in a file or log.
USDB's own privacy terms apply to this data. `"usdb": {"enabled": false}` in `config.json` turns it all off.

### Where and with whom
- The data is stored at [Supabase](https://supabase.com/privacy), in the São Paulo region (Brazil).
- Confirmation emails go out through an email sending service (SMTP) used by the project, which receives only the
  address and the text of the email.
- No ads, no trackers, no selling of data. The data is used only for the ranking.

### Your rights
In the program itself (Settings > World ranking > Edit account) you change the username, email, password and country,
and delete the account. Deleting the account immediately deletes the login, the profile, every score and every voice sent. For any
other request (see or correct data), open a [GitHub issue](https://github.com/ContinenteCNC/kara-o-que-app/issues)
(do not write your email there: give only your username; the reply arranges the rest).

Controller: the maintainer of [ContinenteCNC/kara-o-que-app](https://github.com/ContinenteCNC/kara-o-que-app).
