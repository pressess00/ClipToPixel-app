#!/bin/bash
# Pobiera najnowszy ClipToPixel na SteamOS, sprawdza sumę kontrolną i uruchamia instalator.
# Użycie:  curl -fsSL https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main/steamos.sh | bash
main(){
  local U="${CTP_ZRODLO:-https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main}" T S
  T="$(mktemp -d)" || exit 1; trap 'rm -rf "$T"' EXIT
  echo "Pobieram ClipToPixel…"
  curl -fsSL "$U/wersja.json" -o "$T/wersja.json" && curl -fL --progress-bar "$U/pobierz/ClipToPixel_SteamOS.sh" -o "$T/ClipToPixel_SteamOS.sh" || { echo "Nie udało się pobrać. Sprawdź internet i spróbuj jeszcze raz."; exit 1; }
  S="$(sed -n 's/.*"steamos_sha256": *"\([0-9a-f]*\)".*/\1/p' "$T/wersja.json")"
  echo "$S  $T/ClipToPixel_SteamOS.sh" | sha256sum -c --quiet - || { echo "Pobrany plik nie zgadza się z sumą kontrolną. Spróbuj później."; exit 1; }
  if [ -r /dev/tty ] && [ -t 1 ]; then bash "$T/ClipToPixel_SteamOS.sh" </dev/tty; else bash "$T/ClipToPixel_SteamOS.sh"; fi
}
main
