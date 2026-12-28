# ClipToPixel

Mały ekran dotykowy obok monitora: temperatura, obciążenie, zegar, motywy i przyciski, które otwierają programy, gry i strony albo zmieniają głośność.

![Motywy i przyciski](ekrany.png)

## Instalacja

Podłącz ekran. Jeśli komputer go jeszcze nie zna, po kilkunastu sekundach pokaże się pendrive **CLIPTOPIXEL**. Otwórz go i kliknij plik dla swojego systemu. Gdy program już działa, pendrive się nie pokazuje.

**Windows 10 i 11:** pobierz [ClipToPixel.exe](https://github.com/pressess00/ClipToPixel-app/raw/main/pobierz/ClipToPixel.exe) i uruchom. Windows może ostrzec przed nieznanym wydawcą, bo program nie ma płatnego podpisu.

**Steam Deck (SteamOS):** w trybie pulpitu otwórz Konsole i wklej:

```
curl -fsSL https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main/steamos.sh | bash
```

System raz poprosi o hasło, żeby dopuścić program do portu USB.

**Nowe wersje** program znajduje sam. Instaluje je dopiero, gdy klikniesz. Sumy kontrolne plików są w [wersja.json](wersja.json).

## Obsługa

| Dotyk | Co robi |
| --- | --- |
| Stuknięcie | przyciski (za pierwszym razem 4 krzyżyki do ustawienia dotyku) |
| Przytrzymanie 1 s | następny motyw |
| Przytrzymanie 4 s | obrót o 180° |

Przyciski, motywy i generator własnych motywów są w programie: na Windows w ikonie przy zegarze, na SteamOS w ikonie na pulpicie.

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

Pierwsze wgranie: przytrzymaj BOOT, podłącz USB i skopiuj [ClipToPixel_plytka.uf2](https://github.com/pressess00/ClipToPixel-app/raw/main/pobierz/ClipToPixel_plytka.uf2) na dysk RPI-RP2. Później wystarczy „Zaktualizuj płytkę” w programie.
