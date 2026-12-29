#!/bin/bash
# Pobiera najnowszy ClipToPixel, sprawdza sumę kontrolną i uruchamia instalator.
# Sam rozpoznaje system: Debian dostaje wersję na serwer, SteamOS wersję na Steam Decka.
# Użycie:  curl -fsSL https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main/steamos.sh | bash
#   albo:  wget -qO- https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main/linux.sh | bash
pobierz(){ if command -v curl >/dev/null; then curl -fsSL "$1" -o "$2"; else wget -q "$1" -O "$2"; fi; }
main(){
  local U="${CTP_ZRODLO:-https://raw.githubusercontent.com/pressess00/ClipToPixel-app/main}" T S P K ID="" JAK
  ID="$(. "${CTP_OS:-/etc/os-release}" 2>/dev/null; echo "${ID:-}")"
  if [ "$ID" = debian ]; then P=ClipToPixel_Debian.sh K=debian_sha256; echo "To jest Debian: instaluję wersję na serwer."; else P=ClipToPixel_SteamOS.sh K=steamos_sha256; fi
  T="$(mktemp -d)" || exit 1; trap 'rm -rf "$T"' EXIT
  echo "Pobieram ClipToPixel…"
  pobierz "$U/wersja.json" "$T/wersja.json" && pobierz "$U/pobierz/$P" "$T/$P" || { echo "Nie udało się pobrać. Sprawdź internet i spróbuj jeszcze raz."; exit 1; }
  S="$(sed -n 's/.*"'$K'": *"\([0-9a-f]*\)".*/\1/p' "$T/wersja.json")"
  echo "$S  $T/$P" | sha256sum -c --quiet - || { echo "Pobrany plik nie zgadza się z sumą kontrolną. Spróbuj później."; exit 1; }
  JAK=(bash "$T/$P")
  if [ "$ID" = debian ] && [ "$(id -u)" != 0 ]; then
    if command -v sudo >/dev/null && id -nG | grep -qw sudo; then echo "Podaj swoje hasło (znaków nie widać):"; JAK=(sudo bash "$T/$P"); else echo "Podaj hasło użytkownika root (znaków nie widać):"; JAK=(su -c "bash '$T/$P'"); fi
  fi
  if [ -r /dev/tty ] && [ -t 1 ]; then "${JAK[@]}" </dev/tty; else "${JAK[@]}"; fi
}
main
