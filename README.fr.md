<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-fr.png" width="560" alt="Télécharger Kara-o-que? pour Windows ici"></a>

**Le karaoké qui montre votre voix telle qu'elle est : une courbe continue, pas seulement "dans la case ou à côté".**

Compatible avec les chansons d'UltraStar Deluxe · Rust + Flutter · Windows · Gratuit et open source

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · **Français** · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Русский](README.ru.md) · [Українська](README.uk.md)

![En chantant : la courbe blanche est la voix, les cases sont les notes](docs/img/cantar-en.png)

</div>

## Pourquoi un karaoké de plus ?

Dans les karaokés habituels, chaque note devient un oui ou un non : dans la case ou pas. **Kara-o-que?** dessine votre justesse **en continu**, comme un oscilloscope de la voix. On voit le vibrato, l'arrivée en retard sur une note, le glissement d'une note à l'autre et de combien vous étiez au-dessus ou en dessous. Pour progresser, vous voyez exactement où.

## Ce qu'il fait

- 🎶 **Joue vos chansons UltraStar** (`.txt` + audio) telles quelles, dans des sous-dossiers.
- 〰️ **Courbe continue de la voix**, avec aiguille de justesse et "réussites en vert" pour voir tout de suite ce qui a rapporté des points.
- 🔥 **Cadrans d’élan et de couverture**, comme sur un tableau de bord : étincelles, fumée puis feu à mesure que vous chantez juste. Facile, moyen ou difficile, sans toucher au score.
- 🏆 **Score de 0 à 10 000**, notes dorées, classement par chanson et historique de chaque chanteur.
- 🌍 **Classement mondial facultatif** : créez un compte et envoyez les scores de votre choix au classement sur internet. Seul votre nom d'utilisateur y apparaît. Sans compte, tout fonctionne hors ligne. Chaque score part avec votre voix enregistrée, avec votre autorisation, et toute personne ayant un compte peut écouter les sessions des autres. [Confidentialité](PRIVACY.md#english).
- 🎙️ **Enregistrez votre voix** et réécoutez-la avec l'instrumental, avec réverbération, égaliseur et compresseur. Export en MP3 ou WAV. Ou exportez une **vidéo** MP4 avec la courbe, les paroles et le score qui monte.
- 🎚️ **Changez la tonalité** (de -6 à +6 demi-tons) et le **tempo** (de 50 % à 150 %) de la chanson, ensemble ou séparément, pour vous entraîner ou l'adapter à votre voix.
- 🔊 **Même volume pour toutes les chansons** et **retour de votre voix dans les enceintes**, en direct.
- 🎹 **Gammes d’entraînement** : le programme crée des gammes (majeure, mineures, pentatoniques, chromatique et modes) dans n’importe quelle tonalité et octave, jouées sur un piano à queue enregistré, et les ajoute à vos chansons. Les scores comptent dans le classement local et mondial.
- ✂️ **Nouvelles chansons** : sépare la voix de l'instrumental avec [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Tout au clavier ou à la souris**, en 10 langues : portugais, anglais, espagnol, français, allemand, italien, néerlandais, polonais, russe et ukrainien.

![Résultat : score, notes dorées, justesse moyenne et classement de la chanson](docs/img/resultado-en.png)

## Installer

L'installateur Windows (`Kara-o-que-Setup.exe`, ~18 Mo) ne demande pas les droits d'administrateur et propose d'installer Ultimate Vocal Remover, qui sépare la voix et change la tonalité. **Aucune chanson n'est fournie** : utilisez les vôtres. Téléchargez le dernier installateur dans [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Tutoriel

Un tour de tout ce que fait le programme, dans l’ordre où vous en aurez besoin. Tout fonctionne au clavier ou à la souris ; chaque écran affiche ses touches en bas.

### 1. Installer et ouvrir

1. Lancez `Kara-o-que-Setup.exe`. Il demande la langue, s’installe dans votre dossier utilisateur (sans droits d’administrateur) et propose d’installer **Ultimate Vocal Remover (UVR)**. UVR est facultatif, mais sans lui le programme ne change pas la tonalité et ne sépare pas la voix des nouvelles chansons. L’installateur suggère la bonne version pour votre carte graphique.
2. L’écran d’accueil a quatre sections : **Chansons**, **Enregistrements**, **Scores** et **Réglages**. `Ctrl+1` à `Ctrl+4` mènent à chacune depuis n’importe quel écran. `F11` active et désactive le plein écran. **Fermer le programme** se trouve en bas de la barre latérale.
3. Utilisez un casque. Avec des enceintes, le micro entend la musique et le détecteur se trompe.
4. Quand une nouvelle version sort, le programme vous prévient à l’ouverture. Cliquez sur **Télécharger et installer** : il télécharge, vérifie et ouvre l’installateur. Vos chansons, scores, enregistrements et réglages restent tels quels.

### 2. Ajouter vos chansons

Le programme lit les chansons au format **UltraStar Deluxe** : un dossier par chanson, avec le `.txt` (notes et paroles) et l’audio qu’il indique.

1. Dans **Réglages > Chansons et séparation > Dossier des chansons**, choisissez le dossier où sont vos chansons. Les sous-dossiers sont inclus, et vous pouvez avoir plusieurs dossiers.
2. Dans **Chansons**, chaque chanson indique son état :
   - **Prête** : elle a la chanson, la voix séparée et l’instrumental.
   - **Sans voix séparée** : on peut la chanter, mais sans la courbe de la voix originale et sans baisser la voix.
   - **Sans audio** ou **Erreur dans le .txt** : le fichier audio manque ou le `.txt` contient une erreur (le message indique la ligne).
3. `Ctrl+F` cherche par titre, artiste ou un bout des paroles. Les filtres en haut affichent **Toutes**, **Prêtes**, **Duos**, **Jamais chantées**, **Avec record** et **Gammes**.

Pas encore de chansons ? Voyez l’étape 10.

![Chansons : la liste avec l’état de chacune](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Régler le son une fois

Dans **Réglages > Audio** :

- **Micro** et **Sortie audio** : choisissez vos appareils. Si l’un est débranché pendant que le programme est ouvert, il prévient et le reprend quand vous le rebranchez.
- **Calibrer le son** : appuyez un côté du casque contre le micro et restez silencieux 14 secondes. Le programme joue des sons courts et mesure le retard entre le son qui sort et celui qui revient par le micro. Ainsi votre courbe s’aligne sur les notes. Recommencez si vous changez de micro, de casque ou de carte son.
- **Compensation du retard** : le retard mesuré par la calibration ; vous pouvez l’ajuster à la main si la courbe semble encore en avance ou en retard.
- **Même volume pour toutes les chansons** : compense les chansons enregistrées plus fort ou plus faible (activé par défaut).

![Réglages > Audio : micro, sortie, niveau de la voix, retard et calibration](docs/img/tutorial-en/11-configuracoes-audio.png)

Dans **Réglages > Micro et détection** :

- **Sensibilité du micro** : le volume minimal qui compte comme voix. Si la courbe disparaît quand vous chantez doucement, baissez-la ; si elle apparaît avec le bruit de la pièce, montez-la.
- **Accepter n’importe quelle octave** : chanter la même note une octave plus haut ou plus bas compte aussi (activé par défaut, comme dans UltraStar). Utile quand la voix de la chanson n’est pas dans le même registre que la vôtre.
- **Rigueur de la détection** : avancé. Plus haut suit mieux la voix, avec plus d’erreurs d’octave. La valeur par défaut est 0,15.

### 4. Choisir la chanson et se préparer

Choisissez la chanson dans **Chansons** (`Entrée` ou un clic) et l’écran **Avant de chanter** apparaît. `Tab` passe d’un champ à l’autre et `←` `→` règlent :

- **Tonalité** : de -6 à +6 demi-tons, pour que la chanson tienne dans votre voix (`+` et `−` la changent aussi). Les notes montent ou descendent avec elle. La première fois dans une nouvelle tonalité, UVR met environ une minute à préparer l’audio ; ensuite c’est gardé. Le programme retient la tonalité de chaque utilisateur pour chaque chanson.
- **Tempo** : de 50 % à 150 % de l’original, par pas de 5 (`,` et `.` le changent aussi), sans changer la tonalité. Tonalité et tempo peuvent changer en même temps. Paroles, notes et score suivent la chanson. Comme pour la tonalité, la première fois prend environ une minute.
- Dans une autre tonalité ou un autre tempo, le score reste **seulement dans l’historique**, hors des classements local et mondial : le classement compare tout le monde sur la chanson originale.
- **Enregistrer ma voix** (`G`) : garde votre voix, sans la musique, pour l’écouter plus tard. Il y a une limite d’espace (dans **Réglages > Enregistrements**) ; au-delà, les plus anciens enregistrements sont supprimés, et le programme prévient avant.
- **Musique** et **Voix originale** : le volume de chacune au départ. La voix originale, basse, sert de guide.
- **Entendre ma voix dans l’enceinte** : retour en direct de votre voix par la sortie du programme, avec les effets de **Voix et effets**. Désactivez-le si votre micro a déjà son propre retour.

`Entrée` passe au choix de qui chante. `Échap` revient pour changer de chanson.

![Avant de chanter : enregistrer, retour, tonalité et volumes](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Qui chante ?

Après **Continuer**, le dernier écran avant le chant demande qui chante, à chaque chanson. La dernière personne à avoir chanté est déjà choisie : `Entrée` ou un clic sur un utilisateur lance la chanson. `Échap` revient à **Avant de chanter**. Chaque **utilisateur** a ses scores, ses records et ses enregistrements.

- **N** (*Nouvel utilisateur*) demande un compte : connectez-vous à un compte existant ou créez-en un. Pour chanter sans compte, utilisez l’**Invité**, toujours dans la liste : ses scores restent seulement dans l’historique.
- **E** (*Se connecter avec un compte*) et **C** (*Créer un compte*) utilisent un compte du **classement mondial**. L’utilisateur prend le nom d’utilisateur public du compte, et ses scores peuvent aller au classement de tout le monde. Plusieurs personnes peuvent être chacune dans son compte sur le même ordinateur.
- Un clic droit sur un utilisateur (ou la touche **Menu**) ouvre les options : **Se connecter à un compte** (un utilisateur local passe en ligne et garde tout son historique) et **Renommer**.
- Sur la carte, le nuage vert signifie compte connecté. Le nuage gris barré signifie que l’utilisateur a un compte mais que personne n’y est connecté sur cet ordinateur : les scores attendent dans la file jusqu’à la prochaine connexion.
- Pour retirer un utilisateur de la liste, passez par **Réglages > Utilisateurs**. Ses scores et enregistrements sont gardés, et ajouter le même nom ramène tout.

![Qui chante ? Utilisateurs locaux et un utilisateur avec compte (nuage vert)](docs/img/tutorial-en/01-usuarios.png)

### 6. En chantant

- Les **cases** sont les notes de la chanson : la hauteur de la case est la note, la longueur est la durée. Les cases **dorées** valent le double.
- La **courbe blanche** est votre voix, dessinée en permanence. Avec **Réussites en vert** activé, la case et la courbe deviennent vertes là où vous êtes juste.
- L’**aiguille de justesse** montre de -1 à +1 demi-ton par rapport au centre de la note : au-dessus du centre, vous chantez trop haut ; en dessous, trop bas. Elle est désactivée au départ ; `P` l’affiche.
- Les **cadrans** dans le coin sont là pour le plaisir et ne changent pas le score. L’**élan** monte à chaque case réussie et baisse à chaque erreur ; la **couverture** indique quelle part des dernières cases vous avez chantée juste. Les cadrans et la courbe lancent des étincelles, puis de la fumée, puis du feu. En **difficile**, une erreur remet l’élan à zéro. La difficulté et la taille sont dans **Réglages > Volumes de départ** ; la difficulté est enregistrée avec la session, et ceux qui écoutent voient ce que vous avez vu.
- La **courbe de la voix originale** (quand la chanson a la voix séparée) montre ce que faisait le chanteur original.

![En chantant : la courbe blanche est la voix, les cases sont les notes](docs/img/cantar-en.png)

Touches pendant la chanson :

| Touche | Ce qu’elle fait |
| --- | --- |
| `Espace` | Pause et reprise |
| `←` `→` | Recule ou avance d’une ligne |
| `M`, `V`, `G` | Baissent le volume de la musique, de la voix originale ou de votre voix dans l’enceinte (avec `Maj`, l’augmentent) |
| `C` | Affiche ou masque la courbe de la voix originale |
| `P` | Affiche ou masque l’aiguille de justesse |
| `L` | Active ou désactive les réussites en vert |
| `D` | Panneau de diagnostic : niveau du micro, ce que le détecteur entend et les réglages utilisés |
| `Échap` ou `R` | Pause et question : continuer, recommencer, enregistrer et quitter, ou quitter |

**Comment le score est calculé.** Plusieurs fois par seconde, le programme compare votre voix avec la note de cet instant. Vous êtes juste quand vous êtes à moins d’un demi-ton du centre de la note. Chaque note compte selon le temps passé dessus ; les dorées pèsent le double ; les notes *freestyle* et *rap* ne comptent pas. Le score final va de 0 à 10 000 et porte sur toute la chanson : sauter des passages ou s’arrêter avant le fait baisser. Si vous avez chanté moins de 80 % des notes, la session compte comme **entraînement**.

### 7. Résultat

À la fin s’affichent le score, les notes dorées, la justesse moyenne (à quel point vous êtes resté près du centre des notes), la meilleure ligne et le classement de la chanson.

- **S** enregistre au classement. **F** enregistre hors classement (reste dans l’historique mais ne compte pas pour les records). **D** abandonne.
- **O** envoie au classement mondial (quand l’utilisateur a un compte). Le score part avec votre voix enregistrée et la courbe de ce que vous avez chanté, et le programme demande avant ; sans la voix, le score ne part pas. Si vous y avez déjà un score égal ou supérieur, le bouton est gris.
- **C** rechante.

Seules les chansons entières, sans saut et qui ne sont pas un entraînement, comptent pour les records.

![Résultat : score, notes dorées, justesse moyenne et classement de la chanson](docs/img/resultado-en.png)

### 8. Scores

La section **Scores** a trois onglets (`Tab` change) :

- **Historique** : toutes les sessions, de la plus récente à la plus ancienne. `←` `→` filtrent par utilisateur. `Entrée` écoute l’enregistrement de la session. Le nuage de chaque ligne indique l’état dans le classement mondial : peut être envoyée (gris), en file, envoyée (vert) ou refusée ; **O** envoie la session choisie et, sur une session qui ne peut pas partir, explique pourquoi.
- **Local** : les chansons avec la 1re place de cet ordinateur ; `↑` `↓` choisissent et le top de la chanson s’affiche. **O** ouvre la même chanson dans le classement mondial.
- **Mondial** : le classement de tout le monde. À gauche, la liste générale des chansons avec combien de personnes les ont chantées et qui est 1er ; `←` `→` passent de **Toutes** à **Seulement les miennes**. À droite, le top 20 de la chanson choisie, avec les utilisateurs de cet ordinateur mis en avant et leur position même hors du top. Chaque personne apparaît avec son meilleur résultat. Le triangle à côté d’un score (ou **O**) joue cette session avec la chanson de votre ordinateur ; il faut un compte. Si la chanson n’est pas sur l’ordinateur, le programme crée la gamme, télécharge la même version USDB ou joue la voix seule. **Retirer** (ou `Suppr`), sur les scores des comptes de cet ordinateur, enlève toute la session du classement mondial : score, voix et courbe.

![Scores > Historique : les sessions et le nuage de chacune](docs/img/tutorial-en/09-placar-historico.png)

![Scores > Local](docs/img/tutorial-en/08-placar-recordes.png)

![Scores > Mondial : la liste générale et le top de la chanson, avec l’utilisateur de cet ordinateur mis en avant](docs/img/tutorial-en/10-placar-online.png)

### 9. Écouter les enregistrements

Dans la section **Enregistrements** (ou avec `Entrée` sur une ligne de l’Historique) :

- Joue votre voix avec l’instrumental, dans la tonalité où vous avez chanté, avec la courbe de votre voix.
- `G`, `M` et `V` changent le volume de votre voix, de la musique et de la voix originale. `←` `→` sautent de ligne. `C` affiche la courbe originale.
- `T` active et désactive les **effets** (réverbération, égaliseur, compression et le volume supplémentaire de la voix). `F` règle les effets. Le fichier enregistré garde toujours votre voix originale ; les effets ne s’appliquent qu’à l’écoute et à l’export.
- `E` **exporte** : voix et musique ou voix seule, en MP3 ou WAV, tel que ça joue (avec les volumes et effets du moment). Ou une **vidéo** MP4 (1080p ou 720p, à 60 ou 30 images par seconde) avec la courbe, les paroles et le score qui monte : cela prend quelques minutes et demande UVR.
- `Suppr` supprime l’enregistrement, après confirmation. Le score reste dans l’historique.
- **Chanson absente** : la chanson n’est plus sur l’ordinateur. À l’ouverture, le programme recrée la gamme ou propose de télécharger la même version USDB ; s’il ne connaît pas la version, il joue la voix seule.

![Enregistrements : les enregistrements de chaque utilisateur](docs/img/tutorial-en/06-gravacoes.png)

![Écoute d’un enregistrement, avec les touches de volume, effets et export](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Nouvelles chansons

Dans **Chansons > Ajouter des chansons** (`Ctrl+N`) :

1. **B** cherche dans [USDB](https://usdb.animux.de/), le site des notes et paroles UltraStar, sans quitter le programme (compte gratuit du site nécessaire ; on peut le créer depuis le programme). **U** ouvre le site dans le navigateur, si vous préférez y télécharger le `.txt`.
2. **P** ouvre le **dossier d’entrée**. Mettez-y le `.txt`.
3. **Entrée** prépare : le programme télécharge l’audio YouTube indiqué dans le `.txt` (balise `#VIDEO`), sépare la voix de l’instrumental avec UVR et place la chanson prête dans votre dossier de chansons. La barre montre la progression et le temps restant.

![Ajouter des chansons : USDB, dossier d’entrée et préparer](docs/img/tutorial-en/05-adicionar-musicas.png)

**Chercher sur USDB** : connectez-vous avec votre compte du site (**Se souvenir sur ce PC** garde le mot de passe dans le Gestionnaire d’identification de Windows ; ensuite le champ n’affiche que des points et le programme attend que vous cliquiez sur **Se connecter**). Cherchez par artiste et titre ; **Plus d’options de recherche** donne les mêmes champs que le site (édition, langue, genre, année, créateur, ordre, chansons par page, seulement avec notes dorées, seulement vérifiées [SC]). Cliquez sur une chanson pour la mettre dans la **file** : le programme attend le compte à rebours demandé par le site avant chaque téléchargement, comme dans le navigateur (ceux qui ont envoyé leurs propres chansons à USDB attendent moins), et le `.txt` va tout seul dans le dossier d’entrée. Avec **Préparer automatiquement les nouvelles chansons** (Réglages > Chansons et séparation, activé par défaut), chaque chanson part directement en préparation : les audios YouTube se téléchargent ensemble (jusqu’à 5 par défaut) et la voix est séparée une chanson à la fois. La file continue si vous quittez l’écran ou fermez le programme. Elle est réduite à une ligne ; cliquez sur son titre pour voir la liste.

![Chercher sur USDB : plus d’options et la file avec le compte à rebours du site](docs/usdb/3-buscar-en.png)

> **USDB à vos risques.** Kara-o-que? ne fait pas partie d’USDB et attend encore l’autorisation de l’équipe du site. Le programme se comporte comme une personne qui utilise le site : il ne cherche et ne télécharge que ce que vous demandez, une requête à la fois avec au moins 1 seconde d’écart, respecte l’attente de chaque téléchargement et s’arrête si le site refuse ou change. Pour tout désactiver, mettez `"usdb": {"enabled": false}` dans le `config.json` du dossier de données.

La première fois, il demande à télécharger **yt-dlp** et **Deno** (68 Mo, pour lire YouTube) et le modèle de séparation (913 Mo), toujours depuis les sites officiels et en vérifiant chaque fichier. Ne téléchargez que des chansons que vous avez le droit d’utiliser ; l’audio reste sur votre ordinateur.

**Vidéo avec restriction d’âge ?** Dans **Réglages > Chansons et séparation > Compte YouTube**, choisissez le navigateur où vous êtes connecté à YouTube (**Firefox** est le plus fiable ; sous Windows, Chrome et Edge bloquent souvent la lecture) ou un fichier `cookies.txt` exporté par une extension. La connexion ne sert que pendant le téléchargement ; le programme ne garde ni n’envoie rien.

Dans **Réglages > Chansons et séparation > Modèle de séparation**, vous pouvez changer le modèle UVR. Celui par défaut est MB-Roformer-Kim ; les autres modèles s’installent par UVR lui-même. Avec une carte graphique NVIDIA, une chanson de 4 minutes prend environ une minute et demie ; avec le processeur seul, beaucoup plus.

![Réglages > Chansons et séparation : dossiers, UVR et compte YouTube](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Gammes d’entraînement** : dans **Chansons > Créer une gamme** (`Ctrl+E`), choisissez la gamme (majeure, mineure naturelle, harmonique ou mélodique, pentatonique majeure ou mineure, chromatique, ou les modes dorien, phrygien, lydien, mixolydien et locrien), la tonique, l’octave, l’étendue (1 ou 2 octaves), le sens (montante, descendante, ou monte et descend), la durée de chaque note, l’espace entre les notes, les répétitions et le son : **Piano** (le [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) d’Alexander Holm, CC-BY 3.0, accordé par le programme au tempérament égal) ou **Synthétique**. L’écran montre les notes et la durée totale. **C** la crée : le programme écrit le `.txt` UltraStar et l’audio dans `Gammes d’entraînement`, dans votre dossier de chansons, et ouvre la gamme pour chanter. Une gamme avec les mêmes notes et durées n’est pas recréée : celle qui existe s’ouvre. Les scores sur une gamme comptent dans le classement local et peuvent aller au classement mondial, comme pour toute chanson.

### 11. Les réglages, un par un

| Catégorie | Ce qu’elle contient |
| --- | --- |
| **Audio** | Micro, sortie audio, calibrer le son, même volume pour toutes les chansons. |
| **Micro et détection** | Sensibilité, accepter n’importe quelle octave, rigueur de la détection. |
| **Voix et effets** | Retour de la voix dans l’enceinte et son volume ; réverbération (petite salle, scène ou église), égaliseur (graves, médiums, aigus), compression, couper le grondement grave et le volume de la voix enregistrée. Valables pour le retour en direct et pour l’écoute et l’export des enregistrements. |
| **Volumes de départ** | Les volumes de la musique, de la voix originale et de votre voix au début du chant et à l’écoute des enregistrements ; afficher la courbe originale et l’aiguille ; cadrans d’élan et de couverture, avec leur difficulté et leur taille ; réussites en vert ; relier les courts trous de la courbe. |
| **Enregistrements** | Commencer avec l’enregistrement activé, espace maximal, dossiers des enregistrements et d’export. |
| **Chansons et séparation** | Dossiers de chansons, UVR et modèle de séparation, compte YouTube. |
| **Apparence et langue** | Langue (10 choix ou celle de Windows), plein écran, version. |
| **Classement mondial** | Envoyer tous les scores automatiquement, un seul interrupteur pour tous les comptes (désactivé par défaut), et la file d’envoi. |
| **Utilisateurs** | La liste des utilisateurs, pour retirer ceux que vous n’utilisez plus. |

### 12. Où sont vos données

- Scores, utilisateurs et réglages : `%APPDATA%\Kara-o-que`. Désinstaller le programme ne les supprime pas.
- Enregistrements et exports : dans les dossiers choisis dans **Réglages > Enregistrements**.
- Connexion au classement mondial : dans le **Gestionnaire d’identification de Windows**, une entrée par compte. Le mot de passe n’est jamais gardé, seulement le jeton qui renouvelle la connexion. **Se déconnecter** supprime l’entrée.
- Le classement mondial ne reçoit que le nom d’utilisateur, le pays (si vous en choisissez un), la chanson (artiste, titre, les notes qui comptent et le numéro USDB, s’il existe), le résumé du score et votre voix avec la courbe de ce que vous avez chanté, seulement avec votre autorisation. La musique et les paroles ne sont jamais envoyées. Détails dans [Confidentialité](PRIVACY.md#english).

### 13. Quand quelque chose ne va pas

- **La courbe n’apparaît pas ou se coupe souvent** : vérifiez le micro dans **Réglages > Audio** (il y a un indicateur de niveau) et baissez la **Sensibilité du micro**. Le panneau `D` montre en vert quand le détecteur entend la voix et en rouge ce qui l’a bloquée.
- **La courbe est en avance ou en retard sur les notes** : refaites **Calibrer le son**.
- **La courbe saute d’une octave** : laissez **Accepter n’importe quelle octave** activé.
- **La chanson ne change pas de tonalité, ne sépare pas la voix ou n’exporte pas de vidéo** : UVR manque. Cliquez sur **Installer UVR** dans le message lui-même ou dans **Réglages > Chansons et séparation** : le programme choisit la bonne version pour votre carte graphique, la télécharge et ouvre l’installateur. Vous pouvez aussi le télécharger depuis la [page d’UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Le micro ou le casque a été débranché** : le programme se met en pause et prévient. Rebranchez-le et appuyez sur `Espace` : la chanson reprend au début de la ligne.

## Compiler sous Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

Le script installe Rust, Flutter, Visual Studio Build Tools et le générateur du pont Rust ↔ Flutter. Build Tools demande les droits d'administrateur et occupe quelques Go sur le disque système. Dans un nouveau terminal :

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

L'installateur sort de `installer\build.ps1` (nécessite [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## Sous le capot

| Partie | Rôle |
| --- | --- |
| `crates/koq-core` | UltraStar, détection de hauteur (YIN), score, effets de voix. Sans E/S. |
| `crates/koq-audio` | Moteur audio (WASAPI), enregistrement, retour en direct, latence. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Décodage et volume, base SQLite et enregistrements, nouvelles chansons. |
| `crates/koq-api` | La seule partie visible par Flutter ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | L'interface Flutter. |
| `supabase/` | Le classement mondial : base, règles d'accès et la fonction qui vérifie chaque score. |

Kara-o-que? est la nouvelle version du [karaoké en Python](https://github.com/ContinenteCNC/Kara-oque).

## Soutenir

Kara-o-que? est gratuit et open source, et le restera. S'il vous a été utile et que vous souhaitez soutenir son développement, vous pouvez le faire sur [Ko-fi](https://ko-fi.com/continentecnc). C'est facultatif : rien dans le programme n'en dépend.

## Licence

[MIT](LICENSE). Aucune chanson n'accompagne le projet. Composants tiers dans [THIRD_PARTY.md](THIRD_PARTY.md).
