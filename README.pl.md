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
- 〰️ **Ciągła krzywa wysokości**, ze wskazówką stroju i „trafieniami na zielono”, żeby od razu widzieć, co się liczyło.
- 🔥 **Wskaźniki rozpędu i pokrycia**, jak na desce rozdzielczej auta: iskry, dym, a potem ogień, gdy trafiasz w nuty. Łatwy, średni lub trudny, bez wpływu na wynik.
- 🏆 **Wynik od 0 do 10 000**, złote nuty, tabela każdej piosenki i historia każdego użytkownika.
- 🌍 **Opcjonalny ranking światowy**: załóż konto i wysyłaj wybrane wyniki do tabeli w internecie. Na jednym komputerze kilka osób może być zalogowanych, każda na swoje konto. Widać tam tylko twoją nazwę użytkownika. Bez konta wszystko działa offline. Każdy wynik idzie z nagraniem twojego głosu, za twoją zgodą, a każdy, kto ma konto, może słuchać sesji innych. [Prywatność](PRIVACY.md#english).
- 🎙️ **Nagrywaj swój głos** i odsłuchuj go z podkładem, z pogłosem, korektorem i kompresorem. Eksport do MP3 lub WAV. Możesz też wyeksportować **wideo** MP4 z krzywą, tekstem i rosnącym wynikiem.
- 🎚️ **Zmień tonację** (od -6 do +6 półtonów) i **tempo** (od 50% do 150%) piosenki, razem lub osobno, żeby ćwiczyć albo dopasować ją do głosu.
- 🔊 **Ta sama głośność dla każdej piosenki** i **odsłuch głosu na żywo** w głośnikach.
- 🎹 **Gamy do ćwiczeń**: program tworzy gamy (durową, molowe, pentatoniki, chromatyczną i skale modalne) od dowolnego dźwięku i w dowolnej oktawie, grane na nagranym fortepianie koncertowym, i dodaje je do twoich piosenek. Wyniki liczą się w rankingu lokalnym i światowym.
- ✂️ **Nowe piosenki**: oddziela głos od podkładu za pomocą [Ultimate Vocal Remover](https://github.com/Anjok07/ultimatevocalremovergui).
- ⌨️ **Wszystko klawiaturą lub myszą**, w 10 językach: portugalskim, angielskim, hiszpańskim, francuskim, niemieckim, włoskim, niderlandzkim, polskim, rosyjskim i ukraińskim.

![Wynik: punkty, złote nuty, średnia czystość i tabela piosenki](docs/img/resultado-en.png)

## Instalacja

Instalator dla Windows (`Kara-o-que-Setup.exe`, ~18 MB) nie wymaga uprawnień administratora i proponuje instalację Ultimate Vocal Remover, który oddziela głos i zmienia tonację. **Nie zawiera piosenek**: użyj własnych. Najnowszy instalator pobierzesz z [Releases](https://github.com/ContinenteCNC/kara-o-que-app/releases/latest).

## Poradnik

Przegląd wszystkiego, co robi program, w kolejności, w jakiej będzie ci potrzebne. Wszystko działa klawiaturą lub myszą; każdy ekran pokazuje na dole swoje klawisze.

### 1. Instalacja i uruchomienie

1. Uruchom `Kara-o-que-Setup.exe`. Zapyta o język, zainstaluje się w folderze użytkownika (bez uprawnień administratora) i zaproponuje instalację **Ultimate Vocal Remover (UVR)**. UVR jest opcjonalny, ale bez niego program nie zmieni tonacji ani nie oddzieli głosu w nowych piosenkach. Instalator sam proponuje wersję pasującą do twojej karty graficznej.
2. Ekran startowy ma cztery sekcje: **Piosenki**, **Nagrania**, **Wyniki** i **Ustawienia**. `Ctrl+1` do `Ctrl+4` przechodzą do każdej z nich z dowolnego ekranu. `F11` włącza i wyłącza pełny ekran. **Zamknij program** jest na dole paska bocznego.
3. Używaj słuchawek. Przy głośnikach mikrofon słyszy muzykę i detektor się myli.
4. Gdy wyjdzie nowa wersja, program powie o tym po otwarciu. Kliknij **Pobierz i zainstaluj**: pobierze instalator, sprawdzi go i otworzy. Twoje piosenki, wyniki, nagrania i ustawienia zostaną bez zmian.

### 2. Dodawanie piosenek

Program czyta piosenki w formacie **UltraStar Deluxe**: jeden folder na piosenkę, z plikiem `.txt` (nuty i tekst) i dźwiękiem, który wskazuje.

1. W **Ustawienia > Piosenki i separacja > Folder piosenek** wybierz folder z piosenkami. Podfoldery też się liczą, a folderów może być kilka.
2. W sekcji **Piosenki** każda piosenka pokazuje swój stan:
   - **Gotowa**: ma piosenkę, oddzielony głos i podkład.
   - **Bez oddzielonego głosu**: można ją śpiewać, ale bez krzywej oryginalnego głosu i bez ściszania wokalu.
   - **Bez dźwięku** lub **Błąd w .txt**: brakuje pliku audio albo `.txt` ma błąd (komunikat podaje wiersz).
3. `Ctrl+F` szuka po tytule, wykonawcy lub fragmencie tekstu. Filtry u góry pokazują **Wszystkie**, **Gotowe**, **Duety**, **Nigdy nie śpiewane**, **Z rekordem** i **Gamy**.

Nie masz jeszcze piosenek? Zobacz krok 10.

![Piosenki: lista ze stanem każdej z nich](docs/img/tutorial-en/02-escolher-musica.png)

### 3. Jednorazowe ustawienie dźwięku

W **Ustawienia > Dźwięk**:

- **Mikrofon** i **Wyjście audio**: wybierz swoje urządzenia. Jeśli któreś zostanie odłączone przy otwartym programie, program to zgłosi i wróci do niego po ponownym podłączeniu.
- **Kalibruj dźwięk**: przyłóż jedną stronę słuchawek do mikrofonu i zachowaj ciszę przez 14 sekund. Program odtwarza krótkie dźwięki i mierzy opóźnienie między wyjściem dźwięku a jego powrotem przez mikrofon. Dzięki temu twoja krzywa trafia w nuty. Powtórz po zmianie mikrofonu, słuchawek lub karty dźwiękowej.
- **Kompensacja opóźnienia**: opóźnienie zmierzone przez kalibrację; możesz je poprawić ręcznie, jeśli krzywa nadal wydaje się za wczesna lub za późna.
- **Ta sama głośność dla wszystkich piosenek**: wyrównuje piosenki nagrane głośniej lub ciszej (domyślnie włączone).

![Ustawienia > Dźwięk: mikrofon, wyjście, poziom głosu, opóźnienie i kalibracja](docs/img/tutorial-en/11-configuracoes-audio.png)

W **Ustawienia > Mikrofon i wykrywanie**:

- **Czułość mikrofonu**: minimalna głośność, która liczy się jako głos. Jeśli krzywa znika, gdy śpiewasz cicho, zmniejsz ją; jeśli pojawia się przy hałasie w pokoju, zwiększ.
- **Akceptuj każdą oktawę**: ta sama nuta oktawę wyżej lub niżej też się liczy (domyślnie włączone, jak w UltraStar). Przydatne, gdy głos w piosence leży w innej skali niż twój.
- **Surowość wykrywania**: dla zaawansowanych. Wyższa dokładniej śledzi głos, z większą liczbą błędów oktawy. Domyślnie 0,15.

### 4. Wybór piosenki i przygotowanie

Wybierz piosenkę w sekcji **Piosenki** (`Enter` lub kliknięcie), a pojawi się ekran **Przed śpiewaniem**. `Tab` przechodzi między polami, a `←` `→` ustawiają:

- **Tonacja**: od -6 do +6 półtonów, żeby piosenka pasowała do głosu (`+` i `−` też ją zmieniają). Nuty przesuwają się razem z nią. Za pierwszym razem w nowej tonacji UVR potrzebuje około minuty na przygotowanie dźwięku; potem jest zapamiętany. Program pamięta tonację każdego użytkownika dla każdej piosenki.
- **Tempo**: od 50% do 150% oryginału, co 5 (`,` i `.` też je zmieniają), bez zmiany tonacji. Tonację i tempo można zmienić jednocześnie. Tekst, nuty i wynik nadążają za piosenką. Jak przy tonacji, pierwszy raz trwa około minuty.
- W innej tonacji lub tempie wynik zostaje **tylko w historii**, poza rankingiem lokalnym i światowym: ranking porównuje wszystkich śpiewających oryginalną piosenkę.
- **Nagrywaj mój głos** (`G`): zapisuje twój głos, bez muzyki, do odsłuchania później. Jest limit miejsca (w **Ustawienia > Nagrania**); po jego przekroczeniu najstarsze nagrania są usuwane, a program uprzedza o tym wcześniej.
- **Muzyka** i **Oryginalny głos**: głośność każdego na starcie. Cichy oryginalny głos służy za przewodnika.
- **Słysz mój głos w głośniku**: odsłuch głosu na żywo przez wyjście programu, z efektami z **Głos i efekty**. Wyłącz, jeśli twój mikrofon ma własny odsłuch.

`Enter` przechodzi do wyboru, kto śpiewa. `Esc` wraca do wyboru piosenki.

![Przed śpiewaniem: nagrywanie, odsłuch, tonacja i głośności](docs/img/tutorial-en/03-antes-de-cantar.png)

### 5. Kto śpiewa?

Po **Dalej** ostatni ekran przed śpiewaniem pyta przy każdej piosence, kto śpiewa. Osoba, która śpiewała ostatnio, jest już wybrana: `Enter` lub kliknięcie użytkownika zaczyna piosenkę. `Esc` wraca do ekranu **Przed śpiewaniem**. Każdy **użytkownik** ma własne wyniki, rekordy i nagrania.

- **N** (*Nowy użytkownik*) prosi o konto: zaloguj się na istniejące albo utwórz nowe. Aby śpiewać bez konta, wybierz **Gościa**, który zawsze jest na liście: jego wyniki zostają tylko w historii.
- **E** (*Zaloguj się kontem*) i **C** (*Utwórz konto*) używają konta **rankingu światowego**. Użytkownik przyjmuje publiczną nazwę konta, a jego wyniki mogą trafiać do wspólnej tabeli. Na jednym komputerze kilka osób może być zalogowanych, każda na swoje konto.
- Prawy przycisk myszy na użytkowniku (lub klawisz **Menu**) otwiera opcje: **Zaloguj się na konto** (użytkownik lokalny przechodzi do trybu online i zachowuje całą historię) i **Zmień nazwę**.
- Na karcie zielona chmurka oznacza połączone konto. Szara, przekreślona chmurka oznacza, że użytkownik ma konto, ale nikt nie jest na nie zalogowany na tym komputerze: wyniki czekają w kolejce do następnego logowania.
- Aby usunąć użytkownika z listy, użyj **Ustawienia > Użytkownicy**. Jego wyniki i nagrania zostają, a dodanie tej samej nazwy przywraca wszystko.

![Kto śpiewa? Użytkownicy lokalni i użytkownik z kontem (zielona chmurka)](docs/img/tutorial-en/01-usuarios.png)

### 6. Śpiewanie

- **Prostokąty** to nuty piosenki: wysokość prostokąta to wysokość dźwięku, długość to czas trwania. **Złote** prostokąty liczą się podwójnie.
- **Biała krzywa** to twój głos, rysowany cały czas. Z włączonymi **Trafieniami na zielono** prostokąt i krzywa zielenieją tam, gdzie trafiasz.
- **Wskazówka stroju** pokazuje od -1 do +1 półtonu względem środka nuty: powyżej środka śpiewasz za wysoko, poniżej za nisko. Na początku jest wyłączona; `P` ją pokazuje.
- **Wskaźniki** w rogu są tylko dla zabawy i nie zmieniają wyniku. **Rozpęd** rośnie z każdym trafionym polem i spada z każdym błędem; **pokrycie** to część ostatnich pól zaśpiewana czysto. Wskaźniki i krzywa sypią iskrami, potem dymią, potem płoną. Na poziomie **trudnym** jeden błąd zeruje rozpęd. Trudność i rozmiar są w **Ustawienia > Głośności startowe**; trudność zapisuje się z sesją, więc słuchający widzi to samo co ty.
- **Krzywa oryginalnego głosu** (gdy piosenka ma oddzielony głos) pokazuje, jak śpiewał oryginalny wykonawca.

![Podczas śpiewania: biała krzywa to głos, prostokąty to nuty](docs/img/cantar-en.png)

Klawisze w trakcie piosenki:

| Klawisz | Co robi |
| --- | --- |
| `Spacja` | Pauza i wznowienie |
| `←` `→` | Linia wstecz lub do przodu |
| `M`, `V`, `G` | Ściszają muzykę, oryginalny głos lub twój głos w głośniku (z `Shift` pogłaśniają) |
| `C` | Pokazuje lub ukrywa krzywą oryginalnego głosu |
| `P` | Pokazuje lub ukrywa wskazówkę stroju |
| `L` | Włącza lub wyłącza trafienia na zielono |
| `D` | Panel diagnostyczny: poziom mikrofonu, co słyszy detektor i używane ustawienia |
| `Esc` lub `R` | Pauza z pytaniem: kontynuuj, zacznij od nowa, zapisz i wyjdź albo wyjdź |

**Jak liczony jest wynik.** Wiele razy na sekundę program porównuje twój głos z nutą z tej chwili. Trafiasz, gdy jesteś mniej niż pół półtonu od środka nuty. Każda nuta liczy się według czasu, przez jaki na niej byłeś; złote ważą podwójnie; nuty *freestyle* i *rap* się nie liczą. Wynik końcowy wynosi od 0 do 10 000 i obejmuje całą piosenkę: pomijanie fragmentów lub wcześniejsze zakończenie go obniża. Jeśli zaśpiewałeś mniej niż 80% nut, sesja liczy się jako **ćwiczenie**.

### 7. Wynik

Na końcu widać wynik, złote nuty, średnią czystość (jak blisko środka nut byłeś), najlepszą linię i tabelę piosenki.

- **S** zapisuje w rankingu. **F** zapisuje poza rankingiem (zostaje w historii, ale nie liczy się do rekordów). **D** odrzuca.
- **O** wysyła do rankingu światowego (gdy użytkownik ma konto). Wynik idzie razem z nagraniem twojego głosu i krzywą tego, co zostało zaśpiewane, a program najpierw pyta; bez głosu wynik nie idzie. Jeśli masz tam już taki sam lub wyższy wynik, przycisk jest szary.
- **C** śpiewa ponownie.

Do rekordów liczą się tylko całe piosenki, bez pominięć i niebędące ćwiczeniem.

![Wynik: punkty, złote nuty, średnia czystość i tabela piosenki](docs/img/resultado-en.png)

### 8. Wyniki

Sekcja **Wyniki** ma trzy karty (`Tab` przełącza):

- **Historia**: wszystkie sesje, od najnowszej. `←` `→` filtrują według użytkownika. `Enter` odtwarza nagranie z tej sesji. Chmurka w każdym wierszu pokazuje stan w rankingu światowym: można wysłać (szara), w kolejce, wysłana (zielona) lub odrzucona; **O** wysyła wybraną sesję, a przy sesji, której nie można wysłać, wyjaśnia dlaczego.
- **Lokalny**: piosenki z 1. miejscem na tym komputerze; `↑` `↓` wybierają i pojawia się czołówka piosenki. **O** otwiera tę samą piosenkę w rankingu światowym.
- **Świat**: tabela wszystkich. Po lewej ogólna lista piosenek z liczbą osób, które je śpiewały, i tym, kto jest 1.; `←` `→` przełączają między **Wszystkie** i **Tylko moje**. Po prawej top 20 wybranej piosenki, z wyróżnionymi użytkownikami tego komputera i ich miejscem także poza czołówką. Każda osoba pojawia się ze swoim najlepszym wynikiem. Trójkąt obok wyniku (lub **O**) odtwarza tę sesję z piosenką z twojego komputera; potrzebne jest konto. Jeśli piosenki nie ma na komputerze, program tworzy gamę, pobiera tę samą wersję z USDB albo odtwarza sam głos. **Usuń** (lub `Del`), przy wynikach kont z tego komputera, usuwa z rankingu światowego całą sesję: wynik, głos i krzywą.

![Wyniki > Historia: sesje i chmurka każdej z nich](docs/img/tutorial-en/09-placar-historico.png)

![Wyniki > Lokalny](docs/img/tutorial-en/08-placar-recordes.png)

![Wyniki > Świat: ogólna lista i czołówka piosenki, z wyróżnionym użytkownikiem tego komputera](docs/img/tutorial-en/10-placar-online.png)

### 9. Odsłuch nagrań

W sekcji **Nagrania** (lub `Enter` na wierszu Historii):

- Odtwarza twój głos z podkładem, w tonacji, w której śpiewałeś, z krzywą twojego głosu.
- `G`, `M` i `V` zmieniają głośność twojego głosu, muzyki i oryginalnego głosu. `←` `→` przeskakują o linię. `C` pokazuje oryginalną krzywą.
- `T` włącza i wyłącza **efekty** (pogłos, korektor, kompresję i dodatkową głośność głosu). `F` ustawia efekty. Nagrany plik zawsze zachowuje twój oryginalny głos; efekty działają tylko przy odsłuchu i eksporcie.
- `E` **eksportuje**: głos i muzykę albo sam głos, jako MP3 lub WAV, tak jak teraz brzmi (z bieżącymi głośnościami i efektami). Albo **wideo** MP4 (1080p lub 720p, 60 lub 30 klatek na sekundę) z krzywą, tekstem i rosnącym wynikiem: trwa to kilka minut i wymaga zainstalowanego UVR.
- `Delete` usuwa nagranie po potwierdzeniu. Wynik zostaje w historii.
- **Brak piosenki**: piosenki nie ma już na komputerze. Przy otwieraniu program tworzy gamę od nowa albo proponuje pobranie tej samej wersji z USDB; jeśli nie zna wersji, odtwarza sam głos.

![Nagrania: nagrania każdego użytkownika](docs/img/tutorial-en/06-gravacoes.png)

![Odsłuch nagrania, z klawiszami głośności, efektów i eksportu](docs/img/tutorial-en/07-ouvir-gravacao.png)

### 10. Nowe piosenki

W **Piosenki > Dodaj piosenki** (`Ctrl+N`):

1. **B** szuka w [USDB](https://usdb.animux.de/), stronie z nutami i tekstami UltraStar, bez wychodzenia z programu (wymaga darmowego konta na stronie; można je założyć w programie). **U** otwiera stronę w przeglądarce, jeśli wolisz pobrać `.txt` tam.
2. **P** otwiera **folder wejściowy**. Umieść tam `.txt`.
3. **Enter** przygotowuje: program pobiera dźwięk z YouTube wskazany w `.txt` (znacznik `#VIDEO`), oddziela głos od podkładu za pomocą UVR i umieszcza gotową piosenkę w twoim folderze piosenek. Pasek pokazuje postęp i pozostały czas.

![Dodaj piosenki: USDB, folder wejściowy i przygotowanie](docs/img/tutorial-en/05-adicionar-musicas.png)

**Szukaj w USDB**: zaloguj się kontem ze strony (**Zapamiętaj na tym PC** zapisuje hasło w Menedżerze poświadczeń Windows; potem pole pokazuje tylko kropki, a program czeka, aż klikniesz **Zaloguj**). Szukaj po wykonawcy i tytule; **Więcej opcji wyszukiwania** daje te same pola co strona (edycja, język, gatunek, rok, autor, kolejność, utwory na stronę, tylko ze złotymi nutami, tylko sprawdzone [SC]). Kliknij utwór, aby dodać go do **kolejki**: program czeka przed każdym pobraniem odliczanie, którego wymaga strona, jak w przeglądarce (kto wysłał własne utwory do USDB, czeka krócej), a `.txt` sam trafia do folderu wejściowego. Z **Automatycznie przygotowuj nowe utwory** (Ustawienia > Piosenki i separacja, domyślnie włączone) każdy utwór od razu idzie do przygotowania: dźwięki z YouTube pobierają się równocześnie (domyślnie do 5), a głos jest oddzielany po jednym utworze. Kolejka działa dalej, gdy wyjdziesz z ekranu lub zamkniesz program. Jest zwinięta do jednej linii; kliknij tytuł, aby zobaczyć listę.

![Szukaj w USDB: więcej opcji i kolejka z odliczaniem strony](docs/usdb/3-buscar-en.png)

> **USDB na własne ryzyko.** Kara-o-que? nie należy do USDB i wciąż czeka na zgodę zespołu strony. Program zachowuje się jak osoba korzystająca ze strony: szuka i pobiera tylko to, o co prosisz, jedno zapytanie naraz z co najmniej 1 sekundą przerwy, szanuje czas oczekiwania każdego pobrania i zatrzymuje się, gdy strona odmówi lub się zmieni. Aby wszystko wyłączyć, wpisz `"usdb": {"enabled": false}` w `config.json` w folderze danych.

Za pierwszym razem prosi o pobranie **yt-dlp** i **Deno** (68 MB, do czytania YouTube) oraz modelu separacji (913 MB), zawsze z oficjalnych stron i ze sprawdzeniem każdego pliku. Pobieraj tylko piosenki, do których masz prawo; dźwięk zostaje na twoim komputerze.

**Film z ograniczeniem wiekowym?** W **Ustawienia > Piosenki i separacja > Konto YouTube** wybierz przeglądarkę, w której jesteś zalogowany do YouTube (**Firefox** jest najpewniejszy; w Windows Chrome i Edge zwykle blokują odczyt) albo plik `cookies.txt` wyeksportowany rozszerzeniem. Logowanie jest używane tylko podczas pobierania; program niczego nie zapisuje ani nie wysyła.

W **Ustawienia > Piosenki i separacja > Model separacji** możesz zmienić model UVR. Domyślny to MB-Roformer-Kim; inne modele instaluje się przez sam UVR. Z kartą graficzną NVIDIA 4-minutowa piosenka zajmuje około półtorej minuty; na samym procesorze znacznie dłużej.

![Ustawienia > Piosenki i separacja: foldery, UVR i konto YouTube](docs/img/tutorial-en/12-configuracoes-musicas.png)

**Gamy do ćwiczeń**: w **Piosenki > Utwórz gamę** (`Ctrl+E`) wybierasz gamę (durową, molową naturalną, harmoniczną lub melodyczną, pentatonikę durową lub molową, chromatyczną albo skale dorycką, frygijską, lidyjską, miksolidyjską i lokrycką), tonikę, oktawę, zakres (1 lub 2 oktawy), kierunek (w górę, w dół albo w górę i w dół), długość każdej nuty, odstęp między nutami, powtórzenia i dźwięk: **Fortepian** ([Salamander Grand Piano](https://archive.org/details/SalamanderGrandPianoV3) Alexandra Holma, CC-BY 3.0, nastrojony przez program w stroju równomiernie temperowanym) lub **Syntetyczny**. Ekran pokazuje nuty i łączny czas. **C** ją tworzy: program zapisuje `.txt` UltraStar i dźwięk w `Gamy do ćwiczeń`, w twoim folderze piosenek, i otwiera gamę do śpiewania. Gama z tymi samymi nutami i czasami nie jest tworzona ponownie: otwiera się istniejąca. Wyniki na gamach liczą się w rankingu lokalnym i mogą trafić do światowego, jak w każdej piosence.

### 11. Ustawienia po kolei

| Kategoria | Co zawiera |
| --- | --- |
| **Dźwięk** | Mikrofon, wyjście audio, kalibracja dźwięku, ta sama głośność dla wszystkich piosenek. |
| **Mikrofon i wykrywanie** | Czułość, akceptuj każdą oktawę, surowość wykrywania. |
| **Głos i efekty** | Odsłuch głosu w głośniku i jego głośność; pogłos (mały pokój, scena lub kościół), korektor (basy, środek, soprany), kompresja, wycięcie niskiego dudnienia i głośność nagranego głosu. Działają przy odsłuchu na żywo oraz przy odsłuchu i eksporcie nagrań. |
| **Głośności startowe** | Głośności muzyki, oryginalnego głosu i twojego głosu na początku śpiewania i przy odsłuchu nagrań; pokazywanie oryginalnej krzywej i wskazówki; wskaźniki rozpędu i pokrycia, z trudnością i rozmiarem; trafienia na zielono; łączenie krótkich przerw krzywej. |
| **Nagrania** | Zaczynanie z włączonym nagrywaniem, maksymalne miejsce, foldery nagrań i eksportu. |
| **Piosenki i separacja** | Foldery piosenek, UVR i model separacji, konto YouTube. |
| **Wygląd i język** | Język (10 do wyboru lub język Windows), pełny ekran, wersja. |
| **Ranking światowy** | Automatyczne wysyłanie wszystkich wyników, jeden przełącznik dla wszystkich kont (domyślnie wyłączone), i kolejka wysyłania. |
| **Użytkownicy** | Lista użytkowników, aby usunąć tych, których już nie używasz. |

### 12. Gdzie są twoje dane

- Wyniki, użytkownicy i ustawienia: `%APPDATA%\Kara-o-que`. Odinstalowanie programu ich nie usuwa.
- Nagrania i eksporty: w folderach wybranych w **Ustawienia > Nagrania**.
- Logowanie do rankingu światowego: w **Menedżerze poświadczeń Windows**, jeden wpis na konto. Hasło nigdy nie jest zapisywane, tylko token odnawiający logowanie. **Wyloguj** usuwa wpis.
- Do rankingu światowego trafia tylko nazwa użytkownika, kraj (jeśli go wybierzesz), piosenka (wykonawca, tytuł, punktowane nuty i numer w USDB, jeśli jest), podsumowanie wyniku oraz twój głos z krzywą tego, co zostało zaśpiewane, tylko za twoją zgodą. Muzyka i tekst nigdy nie są wysyłane. Szczegóły w [Prywatność](PRIVACY.md#english).

### 13. Gdy coś nie działa

- **Krzywa się nie pojawia lub często się urywa**: sprawdź mikrofon w **Ustawienia > Dźwięk** (jest wskaźnik poziomu) i zmniejsz **Czułość mikrofonu**. Panel `D` pokazuje na zielono, kiedy detektor słyszy głos, a na czerwono, co go zablokowało.
- **Krzywa wyprzedza nuty lub się spóźnia**: powtórz **Kalibruj dźwięk**.
- **Krzywa przeskakuje o oktawę**: zostaw włączone **Akceptuj każdą oktawę**.
- **Piosenka nie zmienia tonacji, nie oddziela głosu lub nie eksportuje wideo**: brakuje UVR. Kliknij **Zainstaluj UVR** w samym komunikacie lub w **Ustawienia > Piosenki i separacja**: program wybierze właściwą wersję dla twojej karty graficznej, pobierze ją i otworzy instalator. Możesz też pobrać go ze [strony UVR](https://github.com/Anjok07/ultimatevocalremovergui/releases).
- **Odłączono mikrofon lub słuchawki**: program wstrzymuje się i to zgłasza. Podłącz je ponownie i naciśnij `Spacja`: piosenka wraca od początku linii.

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
| `crates/koq-core` | UltraStar, wykrywanie wysokości (YIN), punktacja, efekty głosu. Bez I/O. |
| `crates/koq-audio` | Silnik dźwięku (WASAPI), nagrywanie, odsłuch na żywo, opóźnienie. |
| `crates/koq-media`, `koq-store`, `koq-prep` | Dekodowanie i głośność, baza SQLite i nagrania, nowe piosenki. |
| `crates/koq-api` | Jedyna część widoczna dla Fluttera ([flutter_rust_bridge](https://github.com/fzyzcjy/flutter_rust_bridge)). |
| `app/` | Interfejs we Flutterze. |
| `supabase/` | Ranking światowy: baza danych, zasady dostępu i funkcja sprawdzająca każdy wynik. |

Kara-o-que? to nowa wersja [karaoke w Pythonie](https://github.com/ContinenteCNC/Kara-oque).

## Wsparcie

Kara-o-que? jest darmowy i otwartoźródłowy, i tak zostanie. Jeśli ci się przydał i chcesz wesprzeć jego rozwój, możesz to zrobić przez [Ko-fi](https://ko-fi.com/continentecnc). To dobrowolne: nic w programie od tego nie zależy.

## Licencja

[MIT](LICENSE). Projekt nie zawiera piosenek. Podziękowania dla autorów zewnętrznych w [THIRD_PARTY.md](THIRD_PARTY.md).
