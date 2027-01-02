# ClipToPixel

Mały ekran dotykowy obok monitora: temperatura, obciążenie, zegar, motywy i przyciski, które otwierają programy, gry i strony albo zmieniają głośność.

![Motywy i przyciski](ekrany.png)

## Instalacja

**1. Podłącz ekran do komputera.** Sam powie, co dalej: pokaże się dysk **CLIPTOPIXEL**.

**2. Otwórz ten dysk i kliknij `KLIKNIJ MNIE - Windows`.** Gotowe.

Program sam się zainstaluje, w razie potrzeby zaktualizuje ekran i poprowadzi przez resztę. Na górze okna zawsze jest jeden następny krok.

<details><summary>Nie widzę dysku albo wolę pobrać ręcznie</summary>

Pobierz [ClipToPixel.exe](https://github.com/pressess00/ClipToPixel-app/raw/main/pobierz/ClipToPixel.exe) i uruchom. Jeśli Windows ostrzeże przed nieznanym wydawcą, kliknij „Więcej informacji” i „Uruchom mimo to”. Program nie ma płatnego podpisu, stąd to ostrzeżenie.
</details>

### Steam Deck

W trybie pulpitu otwórz program **Konsole**, wklej tę linię i naciśnij Enter:

```
curl -fsSL https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main/steamos.sh | bash
```

System raz poprosi o hasło, żeby dopuścić program do portu USB.

### Serwer z Debianem

Zaloguj się na serwer i wpisz:

```
wget -qO- https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main/linux.sh | bash
```

Skrypt sam rozpoznaje system: na Debianie instaluje nakładkę na serwer, na Steam Decku zwykłą wersję.

![Tablica serwera, przyciski i konsola](serwer.png)

- **Tablica**: zajętość dysków, data ostatniej kopii, stan chmury (Nextcloud), adres IP, temperatura.
- **Przyciski**: stuknij tablicę. Są tam `chmura start`, `chmura stop`, `kopia`, konsola i obracanie ekranu.
- **Adresy IP**: przycisk „Adresy IP” pokazuje przez minutę adresy serwera, porty usług i gier oraz urządzenia z sieci Tailscale. Strony zmieniają się same albo po kolejnym stuknięciu przycisku.
- **Dom**: stany i przyciski urządzeń z Home Assistanta, który działa na tym samym serwerze. Zamków i alarmu z ekranu nie da się przełączyć.

#### Dysk na chmurę

`dysk.sh` pokazuje dyski w komputerze, mówi, co na nich jest, i przygotowuje wybrany na chmurę:

```
wget https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main/dysk.sh
sudo bash dysk.sh
```

- Gdy znajdzie Windowsa, ostrzega i proponuje pusty dysk. Windows może zostać.
- Dysku z Debianem i dysku na kopie zapasowe nie da się wybrać.
- Wybrany dysk kasuje w całości, dopiero po wpisaniu `KASUJ`, a przy Windowsie `KASUJ WINDOWS`.

#### Wygaszacz

Po 5 minutach bez dotyku na ekranie serwera zostaje sama godzina w ciemniejszym kolorze. Stuknięcie przywraca tablicę. Czas, rodzaj zegara, jasność i kolor zmienisz w pilocie: „Więcej”, „Ułóż przyciski i stan”, część „Wygaszacz”.

Ciemniejsze są cyfry. Podświetlenie tego modułu świeci zawsze tak samo, bo połączenia z opisu poniżej nie mają linii do jego sterowania.

#### Ściąga z komendami

`help` na serwerze pokazuje komendy do ekranu, chmury, gier, sieci i aktualizacji. To samo pokazuje `pomoc`, przycisk „Pomoc” na małym ekranie oraz „Więcej”, „Komendy na serwer” w pilocie. `help cd` i inne zapytania z nazwą działają w bashu jak zwykle.

#### Kamera

Przycisk „Kamera” na małym ekranie pokazuje obraz na żywo, do 8 klatek na sekundę. Dotknięcie zamyka podgląd, po 5 minutach zamyka się sam. Przytrzymanie palca obraca sam obraz o ćwierć obrotu, a tablica i przyciski zostają bez zmian. W pilocie ten sam przycisk otwiera większy obraz. Kamerę podaje [go2rtc](https://github.com/AlexxIT/go2rtc) działające na tym samym serwerze (porty 1984 i 8554); gdy jest tam kamera, przycisk pojawia się sam. Jeśli kamerę dodasz później, wpisz `sudo ekran kamera`, a komenda doinstaluje `ffmpeg`. Obraz nie wychodzi poza dom i Tailscale.

#### Pilot w telefonie

Otwórz `http://ADRES-SERWERA:8090` w domu albo przez Tailscale i wpisz kod, który pokaże mały ekran. Bez ekranu kod pokaże `sudo ekran kod`. Pilot pokazuje stan serwera i ma te same przyciski co mały ekran: gry, chmurę, kopię, pauzę reklam i urządzenia z Home Assistanta. Działa też w przeglądarce laptopa i telewizora.

- Telefon wpisuje kod raz na rok, osobno dla adresu domowego i adresu z Tailscale.
- Wyłączenie serwera i gry, w której ktoś jest, wymaga potwierdzenia.
- Każdy, kto poda kod, może sterować serwerem. Nie dawaj go znajomym od gier.

#### Układanie ekranu z telefonu

W pilocie wybierz „Więcej”, a potem „Ułóż przyciski i stan”. Na stronie widać żywy podgląd ekranu. Możesz dodawać kafelki, przeciągać je, zmieniać nazwy, ikony i kolory oraz połączyć Home Assistanta.

- Układ jest zapisany na serwerze. Ekran sam pobiera zmiany, także po ponownym podłączeniu.
- Hasło do Home Assistanta nie jest zapisywane, na serwerze zostaje tylko klucz sesji. `sudo ekran dom wyloguj` go usuwa.
- Gdy ekran jest odłączony, kod pokaże `sudo ekran kod`.
- **Konsola**: podłącz klawiaturę USB i pisz. Pierwszy klawisz sam otwiera konsolę na ekranie, dotknięcie wraca do tablicy. W poziomie mieści się 60×20 znaków, w pionie 40×30. Logowanie i hasło są takie jak na monitorze.
- Ekran ze starszym programem dostanie nowy sam.
- Komendy: `ekran` pokazuje stan, `sudo ekran aktualizuj` instaluje nową wersję, `sudo ekran usun` usuwa program.

#### Blokada reklam

`sudo dodatki reklamy` instaluje [AdGuard Home](https://github.com/AdguardTeam/AdGuardHome) z polskimi listami i listą oszustów CERT Polska. Potem wskaż serwer jako DNS: w panelu Tailscale (adres `100.x`, także poza domem) albo w ustawieniach DHCP routera (adres domowy, cała sieć).

- Na ekranie pojawia się wiersz „Reklamy” i przycisk „Pauza reklam” na 10 minut. Jeśli masz już własny układ, dodaj je na stronie ustawień ekranu.
- `sudo dodatki` pokazuje stan, `sudo dodatki reklamy haslo` login do statystyk na porcie 8053, `sudo dodatki reklamy usun` usuwa blokadę.
- Reklam wewnątrz YouTube blokada DNS nie usuwa. Gdy serwer jest wyłączony, urządzenia, które używają tylko jego DNS, nie otworzą stron.

#### Serwery gier

`sudo gry instaluj` pyta po kolei o Minecraft Java, Terrarię, Valheim, Quake 3 Arena, Unreal Tournament 2004, Medal of Honor: Allied Assault i Soldata. Zainstalowana gra dostaje przycisk na ekranie.

- Stuknięcie włącza grę, drugie zapisuje świat i wyłącza. Gdy ktoś gra, trzeba stuknąć dwa razy.
- Tablica pokazuje liczbę graczy, a przy małej ilości wolnego RAM gra się nie włączy.
- Gry nie startują same. Działają na osobnym koncie bez uprawnień, a zapora wpuszcza tylko sieć domową i Tailscale.
- Światy są w `/var/lib/gry`. Ich spójna kopia trafia co pół godziny do `/opt/m900/gry`, skąd zabiera ją `kopia`.
- Quake 3 wymaga własnego pliku `pak0.pk3`. Wgraj go do swojego katalogu na serwerze przed instalacją.
- Medal of Honor: Allied Assault (sama podstawka, silnik OpenMoHAA) wymaga folderu `main` z własnej kopii gry. Skopiuj go do swojego katalogu na serwerze.
- Soldat to wersja 1.7.1.1, ta sama co na Steamie. Ustawienia są w `/opt/gry/soldat/soldat.ini`.
- `sudo gry` pokazuje, co działa, adres i hasło do Valheima. `sudo gry wpisz minecraft op Nick` daje graczowi uprawnienia. Ponowne `sudo gry instaluj <gra>` ją aktualizuje.

Pliki gier pobierają się z oficjalnych źródeł: Mojang, terraria.org, Steam, ioquake3.org, OldUnreal, OpenMoHAA i soldat.pl.

Przyciski korzystają z komend `chmura` i `kopia` z `/usr/local/bin`. Dyski rozpoznaje po etykietach CHMURA i KOPIA.

### Dobrze wiedzieć

- Program startuje razem z komputerem i sam wykrywa ekran. Dysk CLIPTOPIXEL już się wtedy nie pokazuje.
- Nowe wersje znajduje sam, instaluje je dopiero po kliknięciu. Sumy kontrolne są w [wersja.json](wersja.json).
- Odinstalowanie na Windows: Ustawienia → Aplikacje → ClipToPixel.

## Obsługa

| Dotyk | Co robi |
| --- | --- |
| Stuknięcie | przyciski (za pierwszym razem 4 krzyżyki do ustawienia dotyku) |
| Przytrzymanie 1 s | następny motyw |
| Przytrzymanie 4 s | obrót o 180° |

Przyciski i motywy zmieniasz w programie, który otwiera ikona ClipToPixel na pulpicie. Każdą zmianę przycisków można cofnąć.

### Ikona gry albo programu

Gdy uruchomisz grę lub program, mały ekran sam pokaże jego ikonę i nazwę. Temperatura jest po lewej, ikona po prawej. Na Steam Decku działa to z grami ze Steama i z oknami w trybie pulpitu.

### Muzyka

![Sześć grafik do muzyki](muzyka.png)

Gdy gra muzyka, mały ekran sam pokazuje grafikę w jej rytmie i w kolorach okładki, z tytułem i wykonawcą.

| Dotyk | Co robi |
| --- | --- |
| Stuknięcie | następna z 6 grafik |
| Dwa szybkie stuknięcia | pauza, kolejne dwa: graj dalej |
| Przesunięcie w bok | następny albo poprzedni utwór |
| Przesunięcie w górę i w dół | głośność |
| Przytrzymanie 1 s | przyciski |

Program do muzyki wybierasz przyciskiem „Muzyka…”, albo zostawiasz „Dowolny, który akurat gra”. Dźwięk służy tylko do poruszania grafiką: nie jest nagrywany ani nigdzie wysyłany. Grafikę możesz tam też wyłączyć.

### Gry, Steam i Discord

![Licznik klatek, pobieranie i mikrofon](dodatki.png)

- **Licznik klatek (FPS)** pokazuje się sam w grze. Na Windowsie trzeba raz kliknąć „Gry i Discord…”, „Pozwól liczyć klatki”, a potem wylogować się i zalogować. Jeśli działa RivaTuner, licznik bierze klatki od niego i zgoda nie jest potrzebna. Na Steam Decku działa sam, w trybie gry i na pulpicie, i niczego nie dokłada do gry.
- **Pobieranie ze Steam** pokazuje się samo. Steam nie podaje postępu innym programom, więc procent jest przybliżony.
- **Discord** pokazuje mikrofon, gdy jesteś w rozmowie, i imiona osób, które właśnie mówią. Dotknięcie mikrofonu wycisza i włącza. Raz trzeba połączyć konto, kroki są w „Gry i Discord…”. Działa z programem Discord, nie ze stroną w przeglądarce. Gdy zamkniesz ClipToPixel, Discord wraca do poprzedniego ustawienia mikrofonu.

### Gdy duży ekran zgaśnie

Mały pokazuje wtedy tylko godzinę, przygaszoną i na czarnym tle. W programie wybierzesz zegar cyfrowy albo analogowy oraz kolor: jak motyw (w Matriksie zielony) albo własny.

Przytrzymanie palca przez pół sekundy zapala duży ekran, a krótkie dotknięcie nic nie robi. Uśpiony komputer też obudzi, jeśli podczas snu nie odcina prądu od USB i pozwala budzić się klawiaturą.

## Budowa ekranu

Potrzebne są RP2040-Zero i ekran Waveshare 3,5" RPi LCD (A).

| RP2040-Zero | Pin ekranu | | RP2040-Zero | Pin ekranu |
| --- | --- | --- | --- | --- |
| 5V | 2 | | GP5 | 24 |
| 3V3 | 1 | | GP6 | 18 |
| GND | 6 | | GP7 | 22 |
| GP2 | 23 | | GP8 | 26 |
| GP3 | 19 | | GP9 | 11 |
| GP4 | 21 | | | |

Nowa, pusta płytka: uruchom program, przytrzymaj guzik BOOT i podłącz USB. Program zobaczy pusty ekran i zaproponuje wgranie. Ręcznie: skopiuj [ClipToPixel_plytka.uf2](https://github.com/pressess00/ClipToPixel-app/raw/main/pobierz/ClipToPixel_plytka.uf2) na dysk RPI-RP2.

## Licencje

Litery w konsoli: Terminus Font, © Dimitar Zhekov, licencja SIL Open Font License 1.1.
