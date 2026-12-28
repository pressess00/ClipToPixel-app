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

- **Licznik klatek (FPS)** pokazuje się sam w grze. Na Windowsie trzeba raz kliknąć „Gry i Discord…”, „Pozwól liczyć klatki”, a potem wylogować się i zalogować. Jeśli działa RivaTuner, licznik bierze klatki od niego i zgoda nie jest potrzebna. Na Steam Decku w trybie gry działa sam. Na pulpicie trzeba raz kliknąć „Licz klatki na pulpicie” w oknie ClipToPixel: Steam uruchomi się jeszcze raz, a klatki policzy MangoHud. Działa z większością gier, ale nie z każdą.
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
