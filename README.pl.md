<div align="center">

# 🎤 Kara-o-que?

<a href="https://github.com/ContinenteCNC/kara-o-que-app/releases/latest/download/Kara-o-que-Setup.exe"><img src="docs/img/baixar-pl.png" width="560" alt="Pobierz tutaj Kara-o-que? dla Windows"></a>

**Karaoke, które pokazuje twój głos takim, jaki jest naprawdę: jako ciągłą krzywą, a nie tylko „w ramce albo obok”.**

Odtwarza piosenki UltraStar Deluxe · Rust + Flutter · Windows · Darmowe i otwarte

[Português](README.md) · [English](README.en.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · **Polski** · [Русский](README.ru.md) · [Українська](README.uk.md)

![Podczas śpiewania: biała krzywa to głos, prostokąty to nuty](docs/img/cantar-en.png)

</div>

## Po co kolejne karaoke?

W zwykłych grach karaoke każda nuta to tak albo nie: trafiłeś w ramkę albo nie. **Kara-o-que?** rysuje wysokość twojego głosu **cały czas**, jak oscyloskop dla głosu. Widzisz wibrato, spóźnione wejście na nutę, przejście z jednej nuty na drugą i o ile byłeś za wysoko lub za nisko. Jeśli chcesz się poprawić, widzisz dokładnie gdzie.

## Co robi

- 🎶 **Odtwarza twoje piosenki UltraStar** (`.txt` + audio) takie, jakie są, w podfolderach.
- 〰️ **Ciągła krzywa wysokości**, która przechodzi od pomarańczowego do zielonego, im bliżej jesteś nuty. Od razu widać, czy śpiewasz czysto.
- 🔥 **Wskaźniki rozpędu i pokrycia**, jak na desce rozdzielczej auta: iskry, dym, a potem ogień, gdy trafiasz w nuty. Łatwy, średni lub trudny, bez wpływu na wynik.
- 🏆 **Wynik od 0 do 10 000**, złote nuty, tabela każdej piosenki i historia każdego użytkownika.
- 📈 **Postępy w każdej piosence**: wykres z każdym razem, gdy ją śpiewasz, żeby widzieć, jak poprawiają się wynik i czystość.
- 🌍 **Opcjonalny ranking światowy**: załóż konto i wysyłaj wybrane wyniki do tabeli w internecie. Na jednym komputerze kilka osób może być zalogowanych, każda na swoje konto. Widać tam tylko twoją nazwę użytkownika. Bez konta wszystko działa offline. Każdy wynik idzie z nagraniem twojego głosu, za twoją zgodą, a każdy, kto ma konto, może słuchać sesji innych. [Prywatność](PRIVACY.md#english).
- 🎙️ **Nagrywaj swój głos** i odsłuchuj go z podkładem, z pogłosem, korektorem i kompresorem. Eksport do MP3 lub WAV. Możesz też wyeksportować **wideo** MP4 z krzywą, tekstem i rosnącym wynikiem.
- 🎚️ **Zmień tonację** (od -6 do +6 półtonów) i **tempo** (od 50% do 150%) piosenki, razem lub osobno, żeby ćwiczyć albo dopasować ją do głosu.
- 🔊 **Ta sama głośność dla każdej piosenki** i **odsłuch głosu na żywo** w głośnikach.
- 🎹 **Gamy do ćwiczeń**: program tworzy gamy (durową, molowe, pentatoniki, chromatyczną i skale modalne) od dowolnego dźwięku i w dowolnej oktawie, grane na nagranym fortepianie koncertowym, i dodaje je do twoich piosenek. Wyniki liczą się w rankingu lokalnym i światowym.
- ✂️ **Nowe piosenki**: oddziela głos od podkładu za pomocą [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- 🎼 **Twórz własne piosenki**: z filmu YouTube albo z pliku, plus tekst, program oddziela głos, dopasowuje każdą sylabę, mierzy wysokość i robi nuty. Potem poprawiasz, co chcesz, w edytorze nut. Dla piosenek po portugalsku i angielsku.
- 🌐 **W 10 językach**: portugalskim, angielskim, hiszpańskim, francuskim, niemieckim, włoskim, niderlandzkim, polskim, rosyjskim i ukraińskim.

![Wynik: punkty, złote nuty, średnia czystość i tabela piosenki](docs/img/resultado-en.png)

## Instalacja

Instalator dla Windows (`Kara-o-que-Setup.exe`, ~33 MB) nie wymaga uprawnień administratora i proponuje instalację Ultimate Vocal Remover, który oddziela głos i zmienia tonację. **Nie zawiera piosenek**: użyj własnych. Najnowszy instalator pobierzesz z [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Poradnik

Przegląd wszystkiego, co robi program, w kolejności, w jakiej będzie ci potrzebne. Na dole każdego ekranu widać, co można na nim zrobić: wystarczy kliknąć.

### 1. Instalacja i uruchomienie

1. Uruchom `Kara-o-que-Setup.exe`. Zapyta o język, zainstaluje się w folderze użytkownika (bez uprawnień administratora) i zaproponuje instalację **Ultimate Vocal Remover (UVR)**. UVR jest opcjonalny, ale bez niego program nie zmieni tonacji ani nie oddzieli głosu w nowych piosenkach. Instalator sam proponuje wersję pasującą do twojej karty graficznej.
2. Pasek boczny ma cztery sekcje: **Śpiewaj**, **Nagrania**, **Wyniki** i **Ustawienia**. Kliknij jedną z nich, aby ją otworzyć. **Zamknij program** jest na dole paska. Pełny ekran włącza się w **Ustawienia > Wygląd i język**.
3. Używaj słuchawek. Przy głośnikach mikrofon słyszy muzykę i detektor się myli.
4. Gdy wyjdzie nowa wersja, program powie o tym po otwarciu. Kliknij **Pobierz i zainstaluj**: pobierze instalator, sprawdzi go i otworzy. Twoje piosenki, wyniki, nagrania i ustawienia zostaną bez zmian.

### 2. Dodawanie piosenek

Program czyta piosenki w formacie **UltraStar Deluxe**: jeden folder na piosenkę, z plikiem `.txt` (nuty i tekst) i dźwiękiem, który wskazuje.

1. W **Ustawienia > Piosenki i separacja > Folder piosenek** wybierz folder z piosenkami. Podfoldery też się liczą, a folderów może być kilka.
2. W sekcji **Śpiewaj** każda piosenka pokazuje swój stan:
   - **Gotowa**: ma piosenkę, oddzielony głos i podkład.
   - **Bez oddzielonego głosu**: można ją śpiewać, ale bez krzywej oryginalnego głosu i bez ściszania wokalu.
   - **Bez dźwięku** lub **Błąd w .txt**: brakuje pliku audio albo `.txt` ma błąd (komunikat podaje wiersz).
3. Pole wyszukiwania u góry szuka po tytule, wykonawcy lub fragmencie tekstu. Filtry u góry pokazują **Wszystkie**, **Gotowe**, **Duety**, **Nigdy nie śpiewane**, **Z rekordem** i **Gamy**.

Nie masz jeszcze piosenek? Zobacz krok 10.

![Piosenki: lista ze stanem każdej z nich](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Jednorazowe ustawienie dźwięku

W **Ustawienia > Dźwięk**:

- **Mikrofon** i **Wyjście audio**: wybierz swoje urządzenia. Jeśli któreś zostanie odłączone przy otwartym programie, program to zgłosi i wróci do niego po ponownym podłączeniu.
- **Kalibruj dźwięk**: przyłóż jedną stronę słuchawek do mikrofonu i zachowaj ciszę przez 14 sekund. Program odtwarza krótkie dźwięki i mierzy opóźnienie między wyjściem dźwięku a jego powrotem przez mikrofon. Dzięki temu twoja krzywa trafia w nuty. Powtórz po zmianie mikrofonu, słuchawek lub karty dźwiękowej.
- **Kompensacja opóźnienia**: opóźnienie zmierzone przez kalibrację; możesz je poprawić ręcznie, jeśli krzywa nadal wydaje się za wczesna lub za późna.
- **Ta sama głośność dla wszystkich piosenek**: wyrównuje piosenki nagrane głośniej lub ciszej (domyślnie włączone).
- **Tryb dźwięku**: jak dźwięk trafia do karty. **Windows zwykły** działa razem z innymi programami. **Windows wyłączny** (domyślny w nowej instalacji) znacznie zmniejsza opóźnienie twojego głosu w słuchawkach, ale inne programy nie mają wtedy dźwięku. **ASIO (zaawansowane)** jest dla kart z własnym sterownikiem lub z darmowym [ASIO4ALL](https://asio4all.org/). Po zmianie trybu lub rozmiaru bloku skalibruj dźwięk.

![Ustawienia > Dźwięk: mikrofon, wyjście, poziom głosu, opóźnienie i kalibracja](docs/img/tutorial-en/11-configuracoes-audio.png)

W **Ustawienia > Mikrofon i wykrywanie**:

- **Czułość mikrofonu**: minimalna głośność, która liczy się jako głos. Jeśli krzywa znika, gdy śpiewasz cicho, zmniejsz ją; jeśli pojawia się przy hałasie w pokoju, zwiększ.
- **Akceptuj każdą oktawę**: ta sama nuta oktawę wyżej lub niżej też się liczy (domyślnie włączone, jak w UltraStar). Przydatne, gdy głos w piosence leży w innej skali niż twój.

### 4. Wybór piosenki i przygotowanie

Kliknij piosenkę w sekcji **Śpiewaj**, a pojawi się ekran **Przed śpiewaniem**:

- **Tonacja**: od -6 do +6 półtonów, żeby piosenka pasowała do głosu. Nuty przesuwają się razem z nią. Za pierwszym razem w nowej tonacji UVR potrzebuje około minuty na przygotowanie dźwięku; potem jest zapamiętany. Program pamięta tonację każdego użytkownika dla każdej piosenki.
- **Tempo**: od 50% do 150% oryginału, co 5, bez zmiany tonacji. Tonację i tempo można zmienić jednocześnie. Tekst, nuty i wynik nadążają za piosenką. Jak przy tonacji, pierwszy raz trwa około minuty.
- W innej tonacji lub tempie wynik zostaje **tylko w historii**, poza rankingiem lokalnym i światowym: ranking porównuje wszystkich śpiewających oryginalną piosenkę.
- **Nagrywaj mój głos**: zapisuje twój głos, bez muzyki, do odsłuchania później. Jest limit miejsca (w **Ustawienia > Nagrania**); po jego przekroczeniu najstarsze nagrania są usuwane, a program uprzedza o tym wcześniej.
- **Muzyka** i **Oryginalny głos**: głośność każdego na starcie. Cichy oryginalny głos służy za przewodnika.
- **Słysz mój głos w głośniku**: odsłuch głosu na żywo przez wyjście programu, z efektami z **Głos i efekty**. Wyłącz, jeśli twój mikrofon ma własny odsłuch.

Kliknij **Dalej**, aby wybrać, kto śpiewa, albo **Zmień piosenkę**, aby wrócić do listy.

![Przed śpiewaniem: nagrywanie, odsłuch, tonacja i głośności](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Kto śpiewa?

Po **Dalej** ostatni ekran przed śpiewaniem pyta przy każdej piosence, kto śpiewa. Kliknij użytkownika, a piosenka się zacznie. Osoba, która śpiewała ostatnio, jest już wybrana: wtedy wystarczy kliknąć **Śpiewaj**. **Wstecz** prowadzi do ekranu **Przed śpiewaniem**. Każdy **użytkownik** ma swoje wyniki, rekordy i nagrania.

- **Nowy użytkownik** prosi o konto **rankingu światowego**: kliknij **Zaloguj się kontem**, jeśli już je masz, albo **Utwórz konto**. Użytkownik przyjmuje publiczną nazwę konta, a jego wyniki mogą trafiać do wspólnej tabeli. Na jednym komputerze kilka osób może być zalogowanych, każda na swoje konto.
- Aby śpiewać bez konta, wybierz użytkownika **Gość**, który zawsze jest na liście: jego wyniki zostają tylko w historii.
- Prawy przycisk myszy na użytkowniku otwiera opcje: **Zaloguj się na konto** (użytkownik lokalny przechodzi do trybu online i zachowuje całą historię) i **Zmień nazwę**.
- Na karcie zielona chmurka oznacza połączone konto. Szara, przekreślona chmurka oznacza, że użytkownik ma konto, ale nikt nie jest na nie zalogowany na tym komputerze: wyniki czekają w kolejce do następnego logowania.
- Aby usunąć użytkownika z listy, użyj **Ustawienia > Użytkownicy**. Jego wyniki i nagrania zostają, a dodanie tej samej nazwy przywraca wszystko.

![Kto śpiewa? Użytkownicy lokalni i użytkownik z kontem (zielona chmurka)](docs/img/tutorial-en/01-usuarios.png)

### 6. Śpiewanie

- **Prostokąty** to nuty piosenki: wysokość prostokąta to wysokość dźwięku, długość to czas trwania. **Złote** prostokąty liczą się podwójnie.
- **Biała krzywa** to twój głos, rysowany cały czas. Tam, gdzie trafiasz, prostokąt i krzywa zmieniają kolor: **zielony** w samym środku nuty, przechodzący w **pomarańczowy** blisko granicy trafienia. Po kolorze widać, czy śpiewasz czysto. Paski przy vibrato są normalne. Aby to wyłączyć, użyj **Kolory trafień** w **Ustawienia > Głośności startowe**.
- **Wskaźniki** w rogu są tylko dla zabawy i nie zmieniają wyniku. **Rozpęd** rośnie z każdym trafionym polem i spada z każdym błędem; **pokrycie** to część ostatnich pól zaśpiewana czysto. Wskaźniki i krzywa sypią iskrami, potem dymią, potem płoną. Na poziomie **trudnym** jeden błąd zeruje rozpęd. Trudność i rozmiar są w **Ustawienia > Głośności startowe**; trudność zapisuje się z sesją, więc słuchający widzi to samo co ty.
- **Krzywa oryginalnego głosu** (gdy piosenka ma oddzielony głos) pokazuje, jak śpiewał oryginalny wykonawca. Kliknij **oryginalna krzywa** na dole, aby ją pokazać lub ukryć.
- Przycisk w lewym górnym rogu **wstrzymuje i wznawia**.
- **Pasek pod tekstem** pokazuje całą piosenkę. Kliknij dowolne miejsce, aby do niego przejść.
- Na dole znaki **−** i **+** obok **muzyka**, **oryginalny głos** i **głos w głośniku** zmieniają każdą głośność bez przerywania śpiewu.
- Aby wyjść w trakcie, kliknij **zatrzymaj** na dole. Program najpierw pyta: można śpiewać dalej albo wybrać na przykład **Zacznij od nowa** lub **Zapisz i wyjdź**.

![Podczas śpiewania: biała krzywa to głos, prostokąty to nuty](docs/img/cantar-en.png)

**Jak liczony jest wynik.** Wiele razy na sekundę program porównuje twój głos z nutą z tej chwili. Trafiasz, gdy jesteś mniej niż pół półtonu od środka nuty. Każda nuta liczy się według czasu, przez jaki na niej byłeś; złote ważą podwójnie; nuty *freestyle* i *rap* się nie liczą. Wynik końcowy wynosi od 0 do 10 000 i obejmuje całą piosenkę: pomijanie fragmentów lub wcześniejsze zakończenie go obniża. Jeśli zaśpiewałeś mniej niż 80% nut, sesja liczy się jako **ćwiczenie**.

### 7. Wynik

Na końcu widać wynik, złote nuty, średnią czystość (jak blisko środka nut byłeś), najlepszą linię i tabelę piosenki.

- **Zapisz i wyślij do rankingu światowego** to główny przycisk, gdy wynik może trafić do rankingu światowego (użytkownik ma konto, a wynik jest lepszy od tego, który już tam ma). Wynik idzie razem z nagraniem twojego głosu i krzywą tego, co zostało zaśpiewane. Najpierw okno wyjaśnia, co jest wysyłane, a przy piosence stworzonej tutaj proponuje udostępnić też nuty i tekst. Gdy **Nie pytaj ponownie** jest zaznaczone, następnym razem wynik idzie od razu; aby to cofnąć, użyj **Pytaj znowu** w Ustawienia > Ranking światowy.
- **Tylko zapisz** (albo **Zapisz**, gdy wynik nie może trafić do rankingu światowego) zachowuje wynik tylko na twoim komputerze. **Odrzuć** wyrzuca sesję. Jeśli pominięto fragmenty, można wybrać **Zapisz w rankingu** albo **Zapisz poza rankingiem** (tylko w historii).
- **Zaśpiewaj ponownie** zaczyna tę samą piosenkę od nowa, z tą samą osobą.
- **Postępy** pokazuje wykres twoich wyników w tej piosence (zobacz krok 8).

Do rekordów liczą się tylko całe piosenki, bez pominięć i niebędące ćwiczeniem. Przeskoczenie w przód lub w tył przez fragment bez nut, na przykład wstępu lub solówki, nie liczy się jako pominięcie.

![Wynik: punkty, złote nuty, średnia czystość i tabela piosenki](docs/img/resultado-en.png)

### 8. Wyniki

Sekcja **Wyniki** ma trzy karty; kliknij jedną z nich:

- **Historia**: wszystkie sesje, od najnowszej. Przycisk u góry filtruje według użytkownika. Kliknij sesję, aby posłuchać jej nagrania. Chmurka w każdym wierszu pokazuje stan w rankingu światowym: można wysłać (szara), w kolejce, wysłana (zielona) lub odrzucona. Kliknij chmurkę sesji, którą można wysłać, aby ją wysłać; przy pozostałych zatrzymaj na niej mysz, aby poznać powód.
- **Lokalny**: piosenki z 1. miejscem na tym komputerze; kliknij piosenkę, a obok pojawi się jej czołówka z przyciskiem **Postępy**.
- **Świat**: tabela wszystkich. Po lewej ogólna lista piosenek z liczbą osób, które je śpiewały, i tym, kto jest 1.; przyciski **Wszystkie** i **Tylko moje** filtrują listę. Po prawej top 20 wybranej piosenki, z wyróżnionymi użytkownikami tego komputera i ich miejscem także poza czołówką. Każda osoba pojawia się ze swoim najlepszym wynikiem. Trójkąt obok wyniku odtwarza tę sesję z piosenką z twojego komputera; potrzebne jest konto. Jeśli piosenki nie ma na komputerze, program tworzy gamę, pobiera tę samą wersję z USDB albo odtwarza sam głos. **Usuń**, przy wynikach kont z tego komputera, usuwa z rankingu światowego całą sesję: wynik, głos i krzywą. **Udostępnij**, w części **Nuty i tekst**, pojawia się przy piosenkach stworzonych na tym komputerze z linkiem do YouTube: za twoją zgodą każdy, kto posłucha sesji, może przygotować piosenkę na swoim komputerze. **Przestań udostępniać** usuwa ją od razu.

**Postępy**: na karcie **Lokalny** lub na ekranie wyniku kliknij **Postępy**, aby zobaczyć punkt za każdy raz, gdy śpiewano piosenkę, z datą pod spodem, wyróżnionym rekordem i linią trendu. Przyciski zmieniają miarę:

- **Wynik**: od 0 do 10 000.
- **Czystość**: typowa odległość głosu od nuty. Im wyżej na wykresie, tym bliżej.
- **Zaśpiewane nuty**: przy ilu nutach było słychać twój głos.

Kliknij punkt, aby posłuchać nagrania z tego dnia. Sesje, których nie da się porównać, są przygaszone i poza linią, z powodem pod spodem: piosenka przerwana w połowie, inna tonacja lub tempo, wyciszony mikrofon.

![Wyniki > Historia: sesje i chmurka każdej z nich](docs/img/tutorial-en/09-placar-historico.png)

![Wyniki > Lokalny](docs/img/tutorial-en/08-placar-recordes.png)

![Wyniki > Świat: ogólna lista i czołówka piosenki, z wyróżnionym użytkownikiem tego komputera](docs/img/tutorial-en/10-placar-online.png)

### 9. Odsłuch nagrań

W sekcji **Nagrania** kliknij nagranie (albo wiersz na karcie Historia), aby go posłuchać:

- Odtwarza twój głos z podkładem, w tonacji, w której śpiewałeś, z krzywą twojego głosu.
- Przycisk w lewym górnym rogu wstrzymuje i wznawia. Kliknij pasek pod tekstem, aby przejść do innego miejsca piosenki.
- Na dole **−** i **+** zmieniają głośność twojego głosu, muzyki i oryginalnego głosu, a **wstecz** wraca do listy.
- Przycisk **Efekty** u góry otwiera panel z pogłosem, korektorem, kompresją i głośnością głosu. Nagrany plik zawsze zachowuje twój oryginalny głos; efekty działają tylko przy odsłuchu i eksporcie.
- Kliknij **eksportuj** na dole, aby zapisać głos z muzyką albo sam głos, jako MP3 lub WAV, tak jak teraz brzmi (z bieżącymi głośnościami i efektami). Albo **wideo** MP4 (1080p lub 720p, 60 lub 30 klatek na sekundę) z krzywą, tekstem i rosnącym wynikiem: trwa to kilka minut i wymaga zainstalowanego UVR.
- Aby usunąć nagranie, przejdź do niego na liście strzałkami na dole i kliknij **usuń**. Program prosi o potwierdzenie, a wynik zostaje w historii.
- **Brak piosenki**: piosenki nie ma już na komputerze. Przy otwieraniu program tworzy gamę od nowa albo proponuje pobranie tej samej wersji z USDB; jeśli nie zna wersji, odtwarza sam głos.

![Nagrania: nagrania każdego użytkownika](docs/img/tutorial-en/06-gravacoes.png)

![Odsłuch nagrania, z krzywą głosu i przyciskiem efektów](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Nowe piosenki

W sekcji **Śpiewaj** kliknij **Dodaj piosenki**. Są dwie drogi: **Mam już piosenkę albo chcę pobrać gotową**, dla piosenek UltraStar, które już istnieją, i **Utwórz od zera**, aby zrobić piosenkę, której nikt jeszcze nie zrobił (patrz niżej).

![Dodaj piosenki: dwie drogi](docs/img/tutorial-en/13-adicionar-caminhos.png)

W **Mam już piosenkę albo chcę pobrać gotową**:

1. **Szukaj w USDB** szuka w [USDB](https://usdb.animux.de/), stronie z nutami i tekstami UltraStar, bez wychodzenia z programu (wymaga darmowego konta na stronie; można je założyć w programie). **Otwórz USDB** otwiera stronę w przeglądarce, jeśli wolisz pobrać `.txt` tam.
2. **Otwórz folder** otwiera folder wejściowy. Umieść tam `.txt`.
3. **Przygotuj**: program pobiera dźwięk z YouTube wskazany w `.txt` (znacznik `#VIDEO`), oddziela głos od podkładu za pomocą UVR i umieszcza gotową piosenkę w twoim folderze piosenek. Pasek pokazuje postęp i pozostały czas.

![Dodaj piosenki: USDB, folder wejściowy i przygotowanie](docs/img/tutorial-en/05-adicionar-musicas.png)

**Szukaj w USDB**: zaloguj się kontem ze strony (**Zapamiętaj na tym PC** zapisuje hasło w Menedżerze poświadczeń Windows; potem pole pokazuje tylko kropki, a program czeka, aż klikniesz **Zaloguj**). Szukaj po wykonawcy i tytule; **Więcej opcji wyszukiwania** daje te same pola co strona (edycja, język, gatunek, rok, autor, kolejność, utwory na stronę, tylko ze złotymi nutami, tylko sprawdzone [SC]). Kliknij utwór, aby dodać go do **kolejki**: program czeka przed każdym pobraniem odliczanie, którego wymaga strona, jak w przeglądarce (kto wysłał własne utwory do USDB, czeka krócej), a `.txt` sam trafia do folderu wejściowego. Z **Automatycznie przygotowuj nowe utwory** (Ustawienia > Piosenki i separacja, domyślnie włączone) każdy utwór od razu idzie do przygotowania: dźwięki z YouTube pobierają się równocześnie (domyślnie do 5), a głos jest oddzielany po jednym utworze. Kolejka działa dalej, gdy wyjdziesz z ekranu lub zamkniesz program. Jest zwinięta do jednej linii; kliknij tytuł, aby zobaczyć listę.

![Szukaj w USDB: więcej opcji i kolejka z odliczaniem strony](docs/usdb/3-buscar-en.png)

> **USDB na własne ryzyko.** Kara-o-que? nie należy do USDB i wciąż czeka na zgodę zespołu strony. Program zachowuje się jak osoba korzystająca ze strony: szuka i pobiera tylko to, o co prosisz, jedno zapytanie naraz z co najmniej 1 sekundą przerwy, szanuje czas oczekiwania każdego pobrania i zatrzymuje się, gdy strona odmówi lub się zmieni. Aby wszystko wyłączyć, wpisz `"usdb": {"enabled": false}` w `config.json` w folderze danych.

Za pierwszym razem prosi o pobranie **yt-dlp** i **Deno** (68 MB, do czytania YouTube) oraz modelu separacji (913 MB), zawsze z oficjalnych stron i ze sprawdzeniem każdego pliku. Pobieraj tylko piosenki, do których masz prawo; dźwięk zostaje na twoim komputerze.

**Film z ograniczeniem wiekowym?** W **Ustawienia > Piosenki i separacja > Konto YouTube** wybierz przeglądarkę, w której jesteś zalogowany do YouTube (**Firefox** jest najpewniejszy; w Windows Chrome i Edge zwykle blokują odczyt) albo plik `cookies.txt` wyeksportowany rozszerzeniem. Logowanie jest używane tylko podczas pobierania; program niczego nie zapisuje ani nie wysyła.

W **Ustawienia > Piosenki i separacja > Model separacji** możesz zmienić model UVR. Domyślny to MB-Roformer-Kim; inne modele instaluje się przez sam UVR. Z kartą graficzną NVIDIA 4-minutowa piosenka zajmuje około półtorej minuty; na samym procesorze znacznie dłużej.

![Ustawienia > Piosenki i separacja: foldery, UVR i konto YouTube](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Utwórz od zera**: kliknij **Utwórz piosenkę** i wypełnij:

1. Wklej **Link YouTube** i kliknij **Odczytaj film**: program wpisuje tytuł i wykonawcę i od razu szuka tekstu w wolnej bazie [LRCLIB](https://lrclib.net/). Jeśli go tam nie ma, wklej tekst, jedna fraza w wierszu. Możesz też użyć pliku dźwiękowego z komputera.
2. Kliknij **Utwórz**. Program oddziela głos za pomocą UVR, słucha, co jest śpiewane, i pokazuje pełny tekst z powtórzonymi refrenami. Sprawdź go i kliknij **Zrób nuty**.
3. Gotowa piosenka pojawia się w sekcji **Śpiewaj**. Kliknij **Edytuj nuty** w jej wierszu, aby ją poprawić: przeciągnij nutę, aby zmienić wysokość lub miejsce, przeciągnij jej końce, aby zmienić długość, i kliknij prawym przyciskiem, aby usunąć. Każda poprawka zapisuje się od razu, a **Wróć do nut programu** cofa wszystkie. Ten sam przycisk jest przy piosenkach z USDB i tych dodanych przez Ciebie: oryginalny plik się nie zmienia, a poprawki tworzą wersję „edytowana” z własną tabelą wyników.

Za pierwszym razem program pobiera modele analizy z [Hugging Face](https://huggingface.co/): 1,62 GB do słuchania tekstu i 1,26 GB dla każdego języka. Zostają na komputerze i cała analiza odbywa się na nim. Z kartą graficzną trwa to kilka minut na piosenkę. Nuty wychodzą dobre, ale nie idealne: posłuchaj i popraw. **Kryteria analizy** są dla osób, które chcą zmieniać liczby analizy.

![Utwórz piosenkę: link, tekst i język](docs/img/tutorial-en/14-criar-musica.png)

![Edytor nut: pola, krzywa głosu i tekst](docs/img/tutorial-en/15-editor-de-notas.png)

**Gamy do ćwiczeń**: w sekcji **Śpiewaj** kliknij **Utwórz gamę** i wybierz gamę (durową, molową naturalną, harmoniczną lub melodyczną, pentatonikę durową lub molową, chromatyczną albo skale dorycką, frygijską, lidyjską, miksolidyjską i lokrycką), tonikę, oktawę, zakres (1 lub 2 oktawy), kierunek (w górę, w dół albo w górę i w dół), długość każdej nuty, odstęp między nutami, powtórzenia, **przerwę na oddech** między nimi (od 0,5 do 5 sekund) i dźwięk: **Fortepian** ([Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) Alexandra Holma, CC-BY 3.0, nastrojony przez program w stroju równomiernie temperowanym) lub **Syntetyczny**. Ekran pokazuje nuty i łączny czas. **Utwórz i otwórz** robi resztę: program zapisuje `.txt` UltraStar i dźwięk w `Gamy do ćwiczeń`, w twoim folderze piosenek, i otwiera gamę do śpiewania. Gama z tymi samymi nutami i czasami nie jest tworzona ponownie: otwiera się istniejąca. Gamy, które różnią się tylko przerwą, mają wspólny ranking. Wyniki na gamach liczą się w rankingu lokalnym i mogą trafić do światowego, jak w każdej piosence.

### 11. Ustawienia po kolei

| Kategoria | Co zawiera |
| --- | --- |
| **Dźwięk** | Mikrofon, wyjście audio, kalibracja dźwięku, ta sama głośność dla wszystkich piosenek. |
| **Mikrofon i wykrywanie** | Czułość, akceptuj każdą oktawę. |
| **Głos i efekty** | Odsłuch głosu w głośniku i jego głośność; pogłos (mały pokój, scena lub kościół), korektor (basy, środek, soprany), kompresja, wycięcie niskiego dudnienia i głośność nagranego głosu. Działają przy odsłuchu na żywo oraz przy odsłuchu i eksporcie nagrań. |
| **Głośności startowe** | Głośności muzyki, oryginalnego głosu i twojego głosu na początku śpiewania i przy odsłuchu nagrań; pokazywanie oryginalnej krzywej; wskaźniki rozpędu i pokrycia, z trudnością i rozmiarem; kolory trafień; łączenie krótkich przerw krzywej. |
| **Nagrania** | Zaczynanie z włączonym nagrywaniem, maksymalne miejsce, foldery nagrań i eksportu. |
| **Piosenki i separacja** | Foldery piosenek, UVR i model separacji, konto YouTube. |
| **Wygląd i język** | Język (10 do wyboru lub język Windows), pełny ekran, wersja. |
| **Ranking światowy** | Automatyczne wysyłanie wszystkich wyników, jeden przełącznik dla wszystkich kont (domyślnie wyłączone), i kolejka wysyłania. |
| **Użytkownicy** | Lista użytkowników, aby usunąć tych, których już nie używasz. |

### 12. Gdzie są twoje dane

- Wyniki, użytkownicy i ustawienia: `%APPDATA%\Kara-o-que`. Odinstalowanie programu ich nie usuwa.
- Nagrania i eksporty: w folderach wybranych w **Ustawienia > Nagrania**.
- Logowanie do rankingu światowego: w **Menedżerze poświadczeń Windows**, jeden wpis na konto. Hasło nigdy nie jest zapisywane, tylko token odnawiający logowanie. **Wyloguj** usuwa wpis.
- Do rankingu światowego trafia tylko nazwa użytkownika, kraj (jeśli go wybierzesz), piosenka (wykonawca, tytuł, punktowane nuty i numer w USDB, jeśli jest), podsumowanie wyniku oraz twój głos z krzywą tego, co zostało zaśpiewane, tylko za twoją zgodą. Dźwięk nigdy nie jest wysyłany. Tekst tylko wtedy, gdy udostępnisz nuty piosenki stworzonej w programie. Szczegóły w [Prywatność](PRIVACY.md#english).

### 13. Gdy coś nie działa

- **Krzywa się nie pojawia lub często się urywa**: sprawdź mikrofon w **Ustawienia > Dźwięk** (jest wskaźnik poziomu) i zmniejsz **Czułość mikrofonu**. Podczas śpiewania kropka obok twojej nazwy robi się zielona, gdy program słyszy twój głos.
- **Krzywa wyprzedza nuty lub się spóźnia**: powtórz **Kalibruj dźwięk**.
- **Krzywa przeskakuje o oktawę**: zostaw włączone **Akceptuj każdą oktawę**.
- **Piosenka nie zmienia tonacji, nie oddziela głosu lub nie eksportuje wideo**: brakuje UVR. Kliknij **Zainstaluj UVR** w samym komunikacie lub w **Ustawienia > Piosenki i separacja**: program wybierze właściwą wersję dla twojej karty graficznej, pobierze ją i otworzy instalator. Możesz też pobrać go ze [strony UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Odłączono mikrofon lub słuchawki**: program wstrzymuje się i to zgłasza. Podłącz je ponownie i kliknij przycisk wznowienia w lewym górnym rogu: piosenka wraca od początku linii.

## Kompilacja w Windows

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1 -Root D:\dev -BuildTools
```

Skrypt instaluje Rust, Flutter, Visual Studio Build Tools i generator mostu Rust ↔ Flutter. Build Tools prosi o uprawnienia administratora i zajmuje kilka GB na dysku systemowym. W nowym terminalu:

```powershell
cargo test --workspace
cd app
flutter run -d windows
```

Instalator powstaje z `installer\build.ps1` (wymaga [Inno Setup 6](https://jrsoftware.org/isinfo.php)).

## W środku

| Część | Co robi |
| --- | --- |
| `crates/koq-core` | UltraStar, wykrywanie wysokości (SwiftF0), punktacja, efekty głosu. Bez I/O. |
| `crates/koq-audio` | Silnik dźwięku (WASAPI), nagrywanie, odsłuch na żywo, opóźnienie. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Dekodowanie i głośność, baza SQLite i nagrania, nowe piosenki. |
| `crates/koq-studio`, `koq-hear`, `koq-create` | Tworzenie piosenek: analiza, która robi nuty, sieci, które słuchają głosu, i kolejka. |
| `crates/koq-api` | Jedyna część widoczna dla Fluttera ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | Interfejs we Flutterze. |
| `supabase/` | Ranking światowy: baza danych, zasady dostępu i funkcja sprawdzająca każdy wynik. |

Kara-o-que? to nowa wersja [karaoke w Pythonie](https://github.com/ContinenteCNC/Kara-oque).

## Wsparcie

Kara-o-que? jest darmowy i otwartoźródłowy, i tak zostanie. Jeśli ci się przydał i chcesz wesprzeć jego rozwój, możesz to zrobić przez [Ko-fi](https://ko-fi.com/continentecnc). To dobrowolne: nic w programie od tego nie zależy.

## Licencja

[MIT](LICENSE). Projekt nie zawiera piosenek. Podziękowania dla autorów zewnętrznych w [THIRD_PARTY.md](THIRD_PARTY.md).
