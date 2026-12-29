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
- 〰️ **Courbe continue de la voix**, qui passe de l’orange au vert à mesure que vous approchez de la note. On voit tout de suite si l’on chante juste.
- 🔥 **Cadrans d’élan et de couverture**, comme sur un tableau de bord : étincelles, fumée puis feu à mesure que vous chantez juste. Facile, moyen ou difficile, sans toucher au score.
- 🏆 **Score de 0 à 10 000**, notes dorées, classement par chanson et historique de chaque chanteur.
- 📈 **Progression par chanson** : un graphique avec chaque fois où vous l’avez chantée, pour voir le score et la justesse s’améliorer.
- 🌍 **Classement mondial facultatif** : créez un compte et envoyez les scores de votre choix au classement sur internet. Seul votre nom d'utilisateur y apparaît. Sans compte, tout fonctionne hors ligne. Chaque score part avec votre voix enregistrée, avec votre autorisation, et toute personne ayant un compte peut écouter les sessions des autres. [Confidentialité](PRIVACY.md#english).
- 🎙️ **Enregistrez votre voix** et réécoutez-la avec l'instrumental, avec réverbération, égaliseur et compresseur. Export en MP3 ou WAV. Ou exportez une **vidéo** MP4 avec la courbe, les paroles et le score qui monte.
- 🎚️ **Changez la tonalité** (de -6 à +6 demi-tons) et le **tempo** (de 50 % à 150 %) de la chanson, ensemble ou séparément, pour vous entraîner ou l'adapter à votre voix.
- 🔊 **Même volume pour toutes les chansons** et **retour de votre voix dans les enceintes**, en direct.
- 🎹 **Gammes d’entraînement** : le programme crée des gammes (majeure, mineures, pentatoniques, chromatique et modes) dans n’importe quelle tonalité et octave, jouées sur un piano à queue enregistré, et les ajoute à vos chansons. Les scores comptent dans le classement local et mondial.
- ✂️ **Nouvelles chansons** : sépare la voix de l'instrumental avec [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- 🎼 **Créez vos propres chansons** : à partir d’une vidéo YouTube ou d’un fichier, plus les paroles, le programme sépare la voix, cale chaque syllabe, mesure la hauteur et fait les notes. Ensuite, vous corrigez ce que vous voulez dans un éditeur de notes. Pour les chansons en portugais et en anglais.
- 🌐 **En 10 langues** : portugais, anglais, espagnol, français, allemand, italien, néerlandais, polonais, russe et ukrainien.

![Résultat : score, notes dorées, justesse moyenne et classement de la chanson](docs/img/resultado-en.png)

## Installer

L'installateur Windows (`Kara-o-que-Setup.exe`, ~33 Mo) ne demande pas les droits d'administrateur et propose d'installer Ultimate Vocal Remover, qui sépare la voix et change la tonalité. **Aucune chanson n'est fournie** : utilisez les vôtres. Téléchargez le dernier installateur dans [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Tutoriel

Un tour de tout ce que fait le programme, dans l’ordre où vous en aurez besoin. Le bas de chaque écran montre ce qu’on peut y faire : il suffit de cliquer.

### 1. Installer et ouvrir

1. Lancez `Kara-o-que-Setup.exe`. Il demande la langue, s’installe dans votre dossier utilisateur (sans droits d’administrateur) et propose d’installer **Ultimate Vocal Remover (UVR)**. UVR est facultatif, mais sans lui le programme ne change pas la tonalité et ne sépare pas la voix des nouvelles chansons. L’installateur suggère la bonne version pour votre carte graphique.
2. La barre latérale a quatre sections : **Chanter**, **Enregistrements**, **Scores** et **Réglages**. Cliquez sur l’une d’elles pour l’ouvrir. **Fermer le programme** se trouve en bas de la barre. Le plein écran s’active dans **Réglages > Apparence et langue**.
3. Utilisez un casque. Avec des enceintes, le micro entend la musique et le détecteur se trompe.
4. Quand une nouvelle version sort, le programme vous prévient à l’ouverture. Cliquez sur **Télécharger et installer** : il télécharge, vérifie et ouvre l’installateur. Vos chansons, scores, enregistrements et réglages restent tels quels.

### 2. Ajouter vos chansons

Le programme lit les chansons au format **UltraStar Deluxe** : un dossier par chanson, avec le `.txt` (notes et paroles) et l’audio qu’il indique.

1. Dans **Réglages > Chansons et séparation > Dossier des chansons**, choisissez le dossier où sont vos chansons. Les sous-dossiers sont inclus, et vous pouvez avoir plusieurs dossiers.
2. Dans **Chanter**, chaque chanson indique son état :
   - **Prête** : elle a la chanson, la voix séparée et l’instrumental.
   - **Sans voix séparée** : on peut la chanter, mais sans la courbe de la voix originale et sans baisser la voix.
   - **Sans audio** ou **Erreur dans le .txt** : le fichier audio manque ou le `.txt` contient une erreur (le message indique la ligne).
3. Le champ de recherche, en haut, cherche par titre, artiste ou un bout des paroles. Les filtres en haut affichent **Toutes**, **Prêtes**, **Duos**, **Jamais chantées**, **Avec record** et **Gammes**.

Pas encore de chansons ? Voyez l’étape 10.

![Chansons : la liste avec l’état de chacune](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Régler le son une fois

Dans **Réglages > Audio** :

- **Micro** et **Sortie audio** : choisissez vos appareils. Si l’un est débranché pendant que le programme est ouvert, il prévient et le reprend quand vous le rebranchez.
- **Calibrer le son** : appuyez un côté du casque contre le micro et restez silencieux 14 secondes. Le programme joue des sons courts et mesure le retard entre le son qui sort et celui qui revient par le micro. Ainsi votre courbe s’aligne sur les notes. Recommencez si vous changez de micro, de casque ou de carte son.
- **Compensation du retard** : le retard mesuré par la calibration ; vous pouvez l’ajuster à la main si la courbe semble encore en avance ou en retard.
- **Même volume pour toutes les chansons** : compense les chansons enregistrées plus fort ou plus faible (activé par défaut).
- **Mode audio** : la façon dont le son arrive à la carte son. **Windows standard** fonctionne avec les autres programmes. **Windows exclusif** (par défaut sur une nouvelle installation) réduit nettement le retard de votre voix dans le casque, mais les autres programmes n’ont plus de son tant qu’il est utilisé. **ASIO (avancé)** est destiné aux cartes avec leur propre pilote, ou avec [ASIO4ALL](https://asio4all.org/), qui est gratuit. Après un changement de mode ou de taille du bloc, calibrez le son.

![Réglages > Audio : micro, sortie, niveau de la voix, retard et calibration](docs/img/tutorial-en/11-configuracoes-audio.png)

Dans **Réglages > Micro et détection** :

- **Sensibilité du micro** : le volume minimal qui compte comme voix. Si la courbe disparaît quand vous chantez doucement, baissez-la ; si elle apparaît avec le bruit de la pièce, montez-la.
- **Accepter n’importe quelle octave** : chanter la même note une octave plus haut ou plus bas compte aussi (activé par défaut, comme dans UltraStar). Utile quand la voix de la chanson n’est pas dans le même registre que la vôtre.

### 4. Choisir la chanson et se préparer

Cliquez sur la chanson dans **Chanter** et l’écran **Avant de chanter** apparaît :

- **Tonalité** : de -6 à +6 demi-tons, pour que la chanson tienne dans votre voix. Les notes montent ou descendent avec elle. La première fois dans une nouvelle tonalité, UVR met environ une minute à préparer l’audio ; ensuite c’est gardé. Le programme retient la tonalité de chaque utilisateur pour chaque chanson.
- **Tempo** : de 50 % à 150 % de l’original, par pas de 5, sans changer la tonalité. Tonalité et tempo peuvent changer en même temps. Paroles, notes et score suivent la chanson. Comme pour la tonalité, la première fois prend environ une minute.
- Dans une autre tonalité ou un autre tempo, le score reste **seulement dans l’historique**, hors des classements local et mondial : le classement compare tout le monde sur la chanson originale.
- **Enregistrer ma voix** : garde votre voix, sans la musique, pour l’écouter plus tard. Il y a une limite d’espace (dans **Réglages > Enregistrements**) ; au-delà, les plus anciens enregistrements sont supprimés, et le programme prévient avant.
- **Musique** et **Voix originale** : le volume de chacune au départ. La voix originale, basse, sert de guide.
- **Entendre ma voix dans l’enceinte** : retour en direct de votre voix par la sortie du programme, avec les effets de **Voix et effets**. Désactivez-le si votre micro a déjà son propre retour.

Cliquez sur **Continuer** pour choisir qui chante, ou sur **Changer de chanson** pour revenir à la liste.

![Avant de chanter : enregistrer, retour, tonalité et volumes](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Qui chante ?

Après **Continuer**, le dernier écran avant de chanter demande qui chante, pour chaque chanson. Cliquez sur un utilisateur et la chanson commence. La dernière personne à avoir chanté est déjà choisie : pour elle, il suffit de cliquer sur **Chanter**. **Retour** ramène à **Avant de chanter**. Chaque **utilisateur** a ses scores, ses records et ses enregistrements.

- **Nouvel utilisateur** demande un compte du **classement mondial** : cliquez sur **Se connecter avec un compte** si vous en avez un, ou sur **Créer un compte**. L’utilisateur prend le nom d’utilisateur public du compte, et ses scores peuvent aller au classement de tout le monde. Plusieurs personnes peuvent être chacune dans son compte sur le même ordinateur.
- Pour chanter sans compte, utilisez l’**Invité**, toujours dans la liste : ses scores restent seulement dans l’historique.
- Un clic droit sur un utilisateur ouvre les options : **Se connecter à un compte** (un utilisateur local passe en ligne et garde tout son historique) et **Renommer**.
- Sur la carte, le nuage vert signifie compte connecté. Le nuage gris barré signifie que l’utilisateur a un compte mais que personne n’y est connecté sur cet ordinateur : les scores attendent dans la file jusqu’à la prochaine connexion.
- Pour retirer un utilisateur de la liste, passez par **Réglages > Utilisateurs**. Ses scores et enregistrements sont gardés, et ajouter le même nom ramène tout.

![Qui chante ? Utilisateurs locaux et un utilisateur avec compte (nuage vert)](docs/img/tutorial-en/01-usuarios.png)

### 6. En chantant

- Les **cases** sont les notes de la chanson : la hauteur de la case est la note, la longueur est la durée. Les cases **dorées** valent le double.
- La **courbe blanche** est votre voix, dessinée en permanence. Là où vous êtes juste, la case et la courbe changent de couleur : **vert** au centre de la note, puis **orange** près de la limite. Servez-vous de la couleur pour savoir si vous chantez juste. Pendant un vibrato, les rayures sont normales. Pour désactiver, utilisez **Couleurs de réussite** dans **Réglages > Volumes de départ**.
- Les **cadrans** dans le coin sont là pour le plaisir et ne changent pas le score. L’**élan** monte à chaque case réussie et baisse à chaque erreur ; la **couverture** indique quelle part des dernières cases vous avez chantée juste. Les cadrans et la courbe lancent des étincelles, puis de la fumée, puis du feu. En **difficile**, une erreur remet l’élan à zéro. La difficulté et la taille sont dans **Réglages > Volumes de départ** ; la difficulté est enregistrée avec la session, et ceux qui écoutent voient ce que vous avez vu.
- La **courbe de la voix originale** (quand la chanson a la voix séparée) montre ce que faisait le chanteur original. Cliquez sur **courbe originale**, en bas, pour l’afficher ou la masquer.
- Le bouton en haut à gauche **met en pause et reprend**.
- La **barre sous les paroles** montre toute la chanson. Cliquez sur un point pour y aller.
- En bas, les signes **−** et **+** à côté de **musique**, **voix originale** et **voix sur l’enceinte** changent chaque volume sans arrêter de chanter.
- Pour sortir en cours de route, cliquez sur **arrêter**, en bas. Le programme demande avant : vous pouvez continuer, **Recommencer** ou **Enregistrer et quitter**, par exemple.

![En chantant : la courbe blanche est la voix, les cases sont les notes](docs/img/cantar-en.png)

**Comment le score est calculé.** Plusieurs fois par seconde, le programme compare votre voix avec la note de cet instant. Vous êtes juste quand vous êtes à moins d’un demi-ton du centre de la note. Chaque note compte selon le temps passé dessus ; les dorées pèsent le double ; les notes *freestyle* et *rap* ne comptent pas. Le score final va de 0 à 10 000 et porte sur toute la chanson : sauter des passages ou s’arrêter avant le fait baisser. Si vous avez chanté moins de 80 % des notes, la session compte comme **entraînement**.

### 7. Résultat

À la fin s’affichent le score, les notes dorées, la justesse moyenne (à quel point vous êtes resté près du centre des notes), la meilleure ligne et le classement de la chanson.

- **Enregistrer et envoyer au classement mondial** est le bouton principal quand le score peut aller au classement mondial (l’utilisateur a un compte et dépasse son score déjà présent). Le score part avec votre voix enregistrée et la courbe de ce que vous avez chanté. Avant, une fenêtre explique ce qui part et, si la chanson a été créée ici, propose de partager aussi les notes et les paroles. Avec **Ne plus demander** cochée, la prochaine fois l’envoi est direct ; pour revenir en arrière, utilisez **Redemander** dans Réglages > Classement mondial.
- **Enregistrer seulement** (ou **Enregistrer**, quand le score ne peut pas aller au classement mondial) garde le score seulement sur votre ordinateur. **Abandonner** jette la session. Si vous avez sauté des passages, vous pouvez choisir **Enregistrer au classement** ou **Enregistrer hors classement** (seulement dans l’historique).
- **Rechanter** recommence la même chanson, avec la même personne.
- **Progression** montre le graphique de vos scores sur cette chanson (voir l’étape 8).

Seules les chansons entières, sans saut et qui ne sont pas un entraînement, comptent pour les records. Sauter en avant ou en arrière dans un passage sans notes, comme l’introduction ou un solo, ne compte pas comme un saut.

![Résultat : score, notes dorées, justesse moyenne et classement de la chanson](docs/img/resultado-en.png)

### 8. Scores

La section **Scores** a trois onglets ; cliquez sur l’un d’eux :

- **Historique** : toutes les sessions, de la plus récente à la plus ancienne. Le bouton en haut filtre par utilisateur. Cliquez sur une session pour écouter son enregistrement. Le nuage de chaque ligne indique l’état dans le classement mondial : peut être envoyée (gris), en file, envoyée (vert) ou refusée. Cliquez sur le nuage d’une session qui peut partir pour l’envoyer ; sur les autres, laissez la souris dessus pour savoir pourquoi.
- **Local** : les chansons avec la 1re place de cet ordinateur ; cliquez sur une chanson et son top s’affiche à côté, avec le bouton **Progression**.
- **Mondial** : le classement de tout le monde. À gauche, la liste générale des chansons avec combien de personnes les ont chantées et qui est 1er ; les boutons **Toutes** et **Seulement les miennes** filtrent la liste. À droite, le top 20 de la chanson choisie, avec les utilisateurs de cet ordinateur mis en avant et leur position même hors du top. Chaque personne apparaît avec son meilleur résultat. Le triangle à côté d’un score joue cette session avec la chanson de votre ordinateur ; il faut un compte. Si la chanson n’est pas sur l’ordinateur, le programme crée la gamme, télécharge la même version USDB ou joue la voix seule. **Retirer**, sur les scores des comptes de cet ordinateur, enlève toute la session du classement mondial : score, voix et courbe. **Partager**, sous **Notes et paroles**, apparaît pour les chansons que vous avez créées sur cet ordinateur avec un lien YouTube : si vous acceptez, toute personne qui écoute une session peut préparer la chanson sur son propre ordinateur. **Ne plus partager** la retire aussitôt.

**Progression** : dans **Local** ou sur le résultat, cliquez sur **Progression** pour voir un point pour chaque fois où vous avez chanté la chanson, avec la date en dessous, le record mis en avant et la ligne de tendance. Les boutons changent la mesure :

- **Score** : de 0 à 10 000.
- **Justesse** : la distance typique entre votre voix et la note. Plus c’est haut sur le graphique, plus vous êtes près.
- **Notes chantées** : sur combien de notes votre voix a été entendue.

Cliquez sur un point pour écouter l’enregistrement de ce jour-là. Les sessions qui ne se comparent pas sont estompées et hors de la ligne, avec la raison en dessous : chanson arrêtée en route, autre tonalité ou tempo, micro muet.

![Scores > Historique : les sessions et le nuage de chacune](docs/img/tutorial-en/09-placar-historico.png)

![Scores > Local](docs/img/tutorial-en/08-placar-recordes.png)

![Scores > Mondial : la liste générale et le top de la chanson, avec l’utilisateur de cet ordinateur mis en avant](docs/img/tutorial-en/10-placar-online.png)

### 9. Écouter les enregistrements

Dans la section **Enregistrements** (ou en cliquant sur une ligne de l’Historique), cliquez sur un enregistrement pour l’écouter :

- Joue votre voix avec l’instrumental, dans la tonalité où vous avez chanté, avec la courbe de votre voix.
- Le bouton en haut à gauche met en pause et reprend. Cliquez sur la barre sous les paroles pour aller à un autre point de la chanson.
- En bas, **−** et **+** changent le volume de votre voix, de la musique et de la voix originale, et **retour** ramène à la liste.
- Le bouton **Effets**, en haut, ouvre le panneau avec réverbération, égaliseur, compression et volume de la voix. Le fichier enregistré garde toujours votre voix originale ; les effets ne s’appliquent qu’à l’écoute et à l’export.
- Cliquez sur **exporter**, en bas, pour enregistrer la voix avec la musique ou la voix seule, en MP3 ou WAV, tel que ça joue (avec les volumes et effets du moment). Ou une **vidéo** MP4 (1080p ou 720p, à 60 ou 30 images par seconde) avec la courbe, les paroles et le score qui monte : cela prend quelques minutes et demande UVR.
- Pour supprimer un enregistrement, allez jusqu’à lui dans la liste avec les flèches du bas et cliquez sur **supprimer**. Le programme demande confirmation, et le score reste dans l’historique.
- **Chanson absente** : la chanson n’est plus sur l’ordinateur. À l’ouverture, le programme recrée la gamme ou propose de télécharger la même version USDB ; s’il ne connaît pas la version, il joue la voix seule.

![Enregistrements : les enregistrements de chaque utilisateur](docs/img/tutorial-en/06-gravacoes.png)

![Écoute d’un enregistrement, avec la courbe de la voix et le bouton des effets](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Nouvelles chansons

Dans **Chanter**, cliquez sur **Ajouter des chansons**. Il y a deux chemins : **Je l’ai déjà ou je veux la télécharger toute prête**, pour les chansons UltraStar qui existent déjà, et **Créer de zéro**, pour faire une chanson que personne n’a encore faite (voir plus bas).

![Ajouter des chansons : les deux chemins](docs/img/tutorial-en/13-adicionar-caminhos.png)

Dans **Je l’ai déjà ou je veux la télécharger toute prête** :

1. **Chercher sur USDB** cherche dans [USDB](https://usdb.animux.de/), le site des notes et paroles UltraStar, sans quitter le programme (compte gratuit du site nécessaire ; on peut le créer depuis le programme). **Ouvrir USDB** ouvre le site dans le navigateur, si vous préférez y télécharger le `.txt`.
2. **Ouvrir le dossier** ouvre le dossier d’entrée. Mettez-y le `.txt`.
3. **Préparer** : le programme télécharge l’audio YouTube indiqué dans le `.txt` (balise `#VIDEO`), sépare la voix de l’instrumental avec UVR et place la chanson prête dans votre dossier de chansons. La barre montre la progression et le temps restant.

![Ajouter des chansons : USDB, dossier d’entrée et préparer](docs/img/tutorial-en/05-adicionar-musicas.png)

**Chercher sur USDB** : connectez-vous avec votre compte du site (**Se souvenir sur ce PC** garde le mot de passe dans le Gestionnaire d’identification de Windows ; ensuite le champ n’affiche que des points et le programme attend que vous cliquiez sur **Se connecter**). Cherchez par artiste et titre ; **Plus d’options de recherche** donne les mêmes champs que le site (édition, langue, genre, année, créateur, ordre, chansons par page, seulement avec notes dorées, seulement vérifiées [SC]). Cliquez sur une chanson pour la mettre dans la **file** : le programme attend le compte à rebours demandé par le site avant chaque téléchargement, comme dans le navigateur (ceux qui ont envoyé leurs propres chansons à USDB attendent moins), et le `.txt` va tout seul dans le dossier d’entrée. Avec **Préparer automatiquement les nouvelles chansons** (Réglages > Chansons et séparation, activé par défaut), chaque chanson part directement en préparation : les audios YouTube se téléchargent ensemble (jusqu’à 5 par défaut) et la voix est séparée une chanson à la fois. La file continue si vous quittez l’écran ou fermez le programme. Elle est réduite à une ligne ; cliquez sur son titre pour voir la liste.

![Chercher sur USDB : plus d’options et la file avec le compte à rebours du site](docs/usdb/3-buscar-en.png)

> **USDB à vos risques.** Kara-o-que? ne fait pas partie d’USDB et attend encore l’autorisation de l’équipe du site. Le programme se comporte comme une personne qui utilise le site : il ne cherche et ne télécharge que ce que vous demandez, une requête à la fois avec au moins 1 seconde d’écart, respecte l’attente de chaque téléchargement et s’arrête si le site refuse ou change. Pour tout désactiver, mettez `"usdb": {"enabled": false}` dans le `config.json` du dossier de données.

La première fois, il demande à télécharger **yt-dlp** et **Deno** (68 Mo, pour lire YouTube) et le modèle de séparation (913 Mo), toujours depuis les sites officiels et en vérifiant chaque fichier. Ne téléchargez que des chansons que vous avez le droit d’utiliser ; l’audio reste sur votre ordinateur.

**Vidéo avec restriction d’âge ?** Dans **Réglages > Chansons et séparation > Compte YouTube**, choisissez le navigateur où vous êtes connecté à YouTube (**Firefox** est le plus fiable ; sous Windows, Chrome et Edge bloquent souvent la lecture) ou un fichier `cookies.txt` exporté par une extension. La connexion ne sert que pendant le téléchargement ; le programme ne garde ni n’envoie rien.

Dans **Réglages > Chansons et séparation > Modèle de séparation**, vous pouvez changer le modèle UVR. Celui par défaut est MB-Roformer-Kim ; les autres modèles s’installent par UVR lui-même. Avec une carte graphique NVIDIA, une chanson de 4 minutes prend environ une minute et demie ; avec le processeur seul, beaucoup plus.

![Réglages > Chansons et séparation : dossiers, UVR et compte YouTube](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Créer de zéro** : cliquez sur **Créer une chanson** et remplissez :

1. Collez le **Lien YouTube** et cliquez sur **Lire la vidéo** : le programme remplit le titre et l’artiste et cherche déjà les paroles dans la base libre [LRCLIB](https://lrclib.net/). Si elles n’y sont pas, collez-les, une phrase par ligne. Vous pouvez aussi utiliser un fichier audio de votre ordinateur.
2. Cliquez sur **Créer**. Le programme sépare la voix avec UVR, écoute ce qui est chanté et montre les paroles complètes, avec les refrains répétés. Vérifiez-les et cliquez sur **Faire les notes**.
3. La chanson prête apparaît dans **Chanter**. Cliquez sur **Modifier les notes**, sur sa ligne, pour la corriger : faites glisser une note pour changer sa hauteur ou sa place, faites glisser ses extrémités pour changer sa durée, et faites un clic droit pour la supprimer. Chaque correction est enregistrée aussitôt, et **Revenir aux notes du programme** les annule toutes. Le même bouton existe pour les chansons de l’USDB et celles que vous avez apportées : le fichier d’origine ne change pas, et vos corrections deviennent une version « modifiée » avec son propre classement.

La première fois, le programme télécharge les modèles d’analyse depuis [Hugging Face](https://huggingface.co/) : 1,62 Go pour écouter les paroles et 1,26 Go par langue. Ils restent sur votre ordinateur, et toute l’analyse s’y fait. Avec une carte graphique, il faut quelques minutes par chanson. Les notes sont bonnes, mais pas parfaites : écoutez-les et corrigez-les. **Critères de l’analyse** est pour ceux qui veulent changer les nombres de l’analyse.

![Créer une chanson : le lien, les paroles et la langue](docs/img/tutorial-en/14-criar-musica.png)

![Éditeur de notes : les cases, la courbe de la voix et les paroles](docs/img/tutorial-en/15-editor-de-notas.png)

**Gammes d’entraînement** : dans **Chanter**, cliquez sur **Créer une gamme** et choisissez la gamme (majeure, mineure naturelle, harmonique ou mélodique, pentatonique majeure ou mineure, chromatique, ou les modes dorien, phrygien, lydien, mixolydien et locrien), la tonique, l’octave, l’étendue (1 ou 2 octaves), le sens (montante, descendante, ou monte et descend), la durée de chaque note, l’espace entre les notes, les répétitions, la **pause pour respirer** entre elles (de 0,5 à 5 secondes) et le son : **Piano** (le [Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) d’Alexander Holm, CC-BY 3.0, accordé par le programme au tempérament égal) ou **Synthétique**. L’écran montre les notes et la durée totale. **Créer et ouvrir** fait le reste : le programme écrit le `.txt` UltraStar et l’audio dans `Gammes d’entraînement`, dans votre dossier de chansons, et ouvre la gamme pour chanter. Une gamme avec les mêmes notes et durées n’est pas recréée : celle qui existe s’ouvre. Les gammes qui ne diffèrent que par la pause partagent le même classement. Les scores sur une gamme comptent dans le classement local et peuvent aller au classement mondial, comme pour toute chanson.

### 11. Les réglages, un par un

| Catégorie | Ce qu’elle contient |
| --- | --- |
| **Audio** | Micro, sortie audio, calibrer le son, même volume pour toutes les chansons. |
| **Micro et détection** | Sensibilité, accepter n’importe quelle octave. |
| **Voix et effets** | Retour de la voix dans l’enceinte et son volume ; réverbération (petite salle, scène ou église), égaliseur (graves, médiums, aigus), compression, couper le grondement grave et le volume de la voix enregistrée. Valables pour le retour en direct et pour l’écoute et l’export des enregistrements. |
| **Volumes de départ** | Les volumes de la musique, de la voix originale et de votre voix au début du chant et à l’écoute des enregistrements ; afficher la courbe originale ; cadrans d’élan et de couverture, avec leur difficulté et leur taille ; couleurs de réussite ; relier les courts trous de la courbe. |
| **Enregistrements** | Commencer avec l’enregistrement activé, espace maximal, dossiers des enregistrements et d’export. |
| **Chansons et séparation** | Dossiers de chansons, UVR et modèle de séparation, compte YouTube. |
| **Apparence et langue** | Langue (10 choix ou celle de Windows), plein écran, version. |
| **Classement mondial** | Envoyer tous les scores automatiquement, un seul interrupteur pour tous les comptes (désactivé par défaut), et la file d’envoi. |
| **Utilisateurs** | La liste des utilisateurs, pour retirer ceux que vous n’utilisez plus. |

### 12. Où sont vos données

- Scores, utilisateurs et réglages : `%APPDATA%\Kara-o-que`. Désinstaller le programme ne les supprime pas.
- Enregistrements et exports : dans les dossiers choisis dans **Réglages > Enregistrements**.
- Connexion au classement mondial : dans le **Gestionnaire d’identification de Windows**, une entrée par compte. Le mot de passe n’est jamais gardé, seulement le jeton qui renouvelle la connexion. **Se déconnecter** supprime l’entrée.
- Le classement mondial ne reçoit que le nom d’utilisateur, le pays (si vous en choisissez un), la chanson (artiste, titre, les notes qui comptent et le numéro USDB, s’il existe), le résumé du score et votre voix avec la courbe de ce que vous avez chanté, seulement avec votre autorisation. Le son n’est jamais envoyé. Les paroles ne le sont que si vous partagez les notes d’une chanson créée dans le programme. Détails dans [Confidentialité](PRIVACY.md#english).

### 13. Quand quelque chose ne va pas

- **La courbe n’apparaît pas ou se coupe souvent** : vérifiez le micro dans **Réglages > Audio** (il y a un indicateur de niveau) et baissez la **Sensibilité du micro**. Quand vous chantez, le point à côté de votre nom devient vert lorsque le programme entend votre voix.
- **La courbe est en avance ou en retard sur les notes** : refaites **Calibrer le son**.
- **La courbe saute d’une octave** : laissez **Accepter n’importe quelle octave** activé.
- **La chanson ne change pas de tonalité, ne sépare pas la voix ou n’exporte pas de vidéo** : UVR manque. Cliquez sur **Installer UVR** dans le message lui-même ou dans **Réglages > Chansons et séparation** : le programme choisit la bonne version pour votre carte graphique, la télécharge et ouvre l’installateur. Vous pouvez aussi le télécharger depuis la [page d’UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Le micro ou le casque a été débranché** : le programme se met en pause et prévient. Rebranchez-le et cliquez sur le bouton de reprise, en haut à gauche : la chanson reprend au début de la ligne.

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
| `crates/koq-core` | UltraStar, détection de hauteur (SwiftF0), score, effets de voix. Sans E/S. |
| `crates/koq-audio` | Moteur audio (WASAPI), enregistrement, retour en direct, latence. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Décodage et volume, base SQLite et enregistrements, nouvelles chansons. |
| `crates/koq-studio`, `koq-hear`, `koq-create` | Créer des chansons : l’analyse qui fait les notes, les réseaux qui écoutent la voix et la file. |
| `crates/koq-api` | La seule partie visible par Flutter ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | L'interface Flutter. |
| `supabase/` | Le classement mondial : base, règles d'accès et la fonction qui vérifie chaque score. |

Kara-o-que? est la nouvelle version du [karaoké en Python](https://github.com/ContinenteCNC/Kara-oque).

## Soutenir

Kara-o-que? est gratuit et open source, et le restera. S'il vous a été utile et que vous souhaitez soutenir son développement, vous pouvez le faire sur [Ko-fi](https://ko-fi.com/continentecnc). C'est facultatif : rien dans le programme n'en dépend.

## Licence

[MIT](LICENSE). Aucune chanson n'accompagne le projet. Composants tiers dans [THIRD_PARTY.md](THIRD_PARTY.md).
