# Email de confirmação do placar online

O cadastro no placar online pede confirmar o email (Authentication > Sign In / Providers > Email > **Confirm email**
ligado). Isso evita contas com email falso no placar.

## Por que precisa de SMTP próprio

O servidor de email que vem com o Supabase é só para testes: ele **só entrega para quem é da equipe do projeto** e
manda no máximo **2 emails por hora** ([documentação](https://supabase.com/docs/guides/auth/auth-smtp)). Com ele,
uma pessoa de fora não recebe o link e não consegue criar conta. Para abrir o placar a outras pessoas é preciso
ligar um SMTP próprio. Escolhido: **Brevo**, plano grátis (300 emails por dia), porque aceita um email comum como
remetente, sem domínio próprio.

A chave SMTP é uma senha: fica só no painel do Supabase e no Brevo. Não vai para o repositório, para o programa nem
para conversas.

## Passo a passo (uma vez)

### 1. Brevo
1. Crie a conta em [brevo.com](https://www.brevo.com) (plano Free).
2. **Remetente**: Configurações > *Senders, Domains & Dedicated IPs* > *Senders* > *Add a sender*: nome
   `Kara-o-que?` e o seu email. Confirme pelo código que chega nesse email.
3. **Chave SMTP**: *SMTP & API* > aba *SMTP* > *Generate a new SMTP key* (nome: `supabase`). Copie a chave na hora
   (ela só aparece uma vez). Na mesma página ficam o **SMTP server** (`smtp-relay.brevo.com`), a **porta** (587) e
   o **Login** (algo como `xxxxxx@smtp-brevo.com`).

### 2. Supabase (projeto `kara-o-que`)
1. **Authentication > Emails > SMTP Settings**: ligue *Enable custom SMTP* e preencha:
   - Sender email: o email verificado no Brevo
   - Sender name: `Kara-o-que?`
   - Host: `smtp-relay.brevo.com`, Port: `587`
   - Username: o Login do Brevo; Password: a chave SMTP
   - Minimum interval between emails: deixe o padrão (60 s)

   Salve.
2. **Authentication > Rate Limits**: *Rate limit for sending emails* passa a valer (padrão 30 por hora). Pode ficar.
3. **Authentication > URL Configuration**:
   - Site URL: `https://github.com/ContinenteCNC/kara-o-que-app/blob/main/PRIVACY.md`
   - Redirect URLs: adicione o mesmo endereço.

   É para onde o link do email leva depois de confirmar (antes era `localhost:3000`, que não abria). A página
   começa com "seu email está confirmado, volte ao programa". O programa já pede esse endereço no cadastro
   (`confirmedPage` em `app/lib/online.dart`).
4. **Authentication > Emails > Templates > Confirm signup**:
   - Subject: `Kara-o-que?: confirme seu email · confirm your email`
   - Message body: cole o conteúdo de [`email/confirm-signup.html`](email/confirm-signup.html) e salve.

   O texto sai no idioma das telas de quem se cadastrou (o programa manda `lang` no cadastro); sem ele, inglês.

5. **Authentication > Emails > Templates > Reset password** (0.17, "Esqueci a senha" no programa):
   - Subject: `Kara-o-que?: código para trocar a senha · password code`
   - Message body: cole [`email/reset-password.html`](email/reset-password.html). Ele manda um **código** de 6 dígitos
     (`{{ .Token }}`), não um link: a pessoa digita o código e a senha nova no próprio programa.
6. **Authentication > Emails > Templates > Change email address** (0.17, trocar o email no programa):
   - Subject: `Kara-o-que?: confirme a troca de email · confirm the email change`
   - Message body: cole [`email/change-email.html`](email/change-email.html).
   - Em **Authentication > Providers > Email**, deixe "Secure email change" ligado (padrão): o aviso vai para o email
     atual e para o novo, e a troca só vale com os dois.
7. **SQL Editor**: rode `migrations/20261222150000_account.sql` (trocar o nome de usuário e excluir a conta).

### 3. Conferir
Crie uma conta pelo programa com um email que **não** seja o da conta do Supabase (de um amigo, ou um segundo email
seu). O email deve chegar em menos de 1 minuto, no idioma do programa; o link deve abrir a página de privacidade.
Olhe também a caixa de spam: remetente `@gmail.com` enviado pelo Brevo às vezes cai lá. Se acontecer muito, um
domínio próprio (registrado no Brevo, com SPF e DKIM) resolve.

## Limites
- Brevo grátis: 300 emails por dia. Se o placar crescer além disso, subir de plano ou trocar de serviço é só
  mudar o passo 2.1.
- Cada cadastro gasta 1 email; "esqueci a senha" ainda não existe no programa.
