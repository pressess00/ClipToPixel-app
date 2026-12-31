#!/usr/bin/env bash
# Pozwala wybrać dysk na chmurę i go przygotowuje (etykieta CHMURA).
# Uruchom na Debianie:  sudo bash dysk.sh
# Dysku z Debianem nie rusza. Bez wpisania KASUJ niczego nie zmienia.
set -Eeuo pipefail
G=$'\033[1;32m'; Z=$'\033[1;33m'; C=$'\033[1;31m'; N=$'\033[0m'
[[ -t 1 ]] || { G=; Z=; C=; N=; }
stop() { printf '\n%s\nNic nie zostało skasowane.\n' "$*"; exit 1; }
pytaj() { local o; read -r -p "$1" o </dev/tty || o=; printf '%s' "$o"; }

[[ $EUID -eq 0 ]] || stop "Uruchom przez sudo:  sudo bash $0"
for k in lsblk findmnt wipefs sfdisk mkfs.ext4 udevadm blkid; do command -v "$k" >/dev/null || stop "Brakuje programu $k. Wpisz: sudo apt install -y fdisk e2fsprogs"; done
udevadm settle
if [[ -n $(blkid -L CHMURA || true) ]]; then stop "Dysk na chmurę już jest: $(blkid -L CHMURA). Drugi nie jest potrzebny."; fi

T=$(mktemp -d); trap 'umount "$T" 2>/dev/null || true; rmdir "$T" 2>/dev/null || true' EXIT
zajrzyj() { # partycja plik...: czy na partycji (tylko do odczytu) jest któryś z plików; 2 = nie da się zajrzeć
  local c=$1 p w=1 op=ro; shift
  case $(lsblk -dno FSTYPE "$c") in ext[34]) op=ro,noload ;; xfs) op=ro,norecovery ;; btrfs) op=ro,rescue=nologreplay ;; esac   # nawet dziennika nie dotykamy
  mount -o "$op" "$c" "$T" 2>/dev/null || mount -t ntfs3 -o ro "$c" "$T" 2>/dev/null || return 2
  for p in "$@"; do if [[ -e $T/$p ]]; then w=0; fi; done
  umount "$T"; return $w
}
grub_w_mbr() { grep -qa GRUB < <(head -c 440 "/dev/$1" 2>/dev/null); }

# ---- gdzie stoi Debian i czy ma u siebie program startowy
debian=$(for m in / /boot /boot/efi /home /var; do
  z=$(findmnt -no SOURCE "$m" 2>/dev/null || true)
  [[ -z $z ]] || lsblk -nslo NAME,TYPE "${z%%\[*}" 2>/dev/null | awk '$2 == "disk" { print $1 }'
done | sort -u)
[[ -n $debian ]] || stop "Nie umiem ustalić, na którym dysku jest Debian."
rozruch=
if [[ -d /sys/firmware/efi ]]; then if [[ -d /boot/efi/EFI/debian ]]; then rozruch=1; fi
else for n in $debian; do if grub_w_mbr "$n"; then rozruch=1; fi; done; fi

# ---- co jest na dysku: ustawia rodzaj i opis
zbadaj() {
  local d=$1 c fs lab typ w linux='' pliki='' ntfs=''
  rodzaj=pliki; opis=''
  if grep -qxF "$d" <<<"$debian"; then rodzaj=blok; opis="tu stoi Debian"; return; fi
  if grep -qxF KOPIA < <(lsblk -nro LABEL "/dev/$d"); then rodzaj=blok; opis="dysk na kopie zapasowe"; return; fi
  if [[ -n $(lsblk -nro MOUNTPOINTS "/dev/$d" | tr -d '[:space:]') ]] || grep -qE '^(lvm|crypt|raid|dm|mpath)' < <(lsblk -nro TYPE "/dev/$d"); then rodzaj=blok; opis="teraz używany przez system"; return; fi
  if [[ -z $rozruch ]] && grub_w_mbr "$d"; then rodzaj=blok; opis="leży tu program startowy Debiana"; return; fi
  if [[ $(lsblk -nro NAME "/dev/$d" | wc -l) == 1 && -z $(wipefs -nO UUID,LABEL,TYPE --noheadings "/dev/$d" 2>/dev/null | grep -vwE 'gpt|dos|PMBR' || true) ]]; then rodzaj=pusty; opis="pusty"; return; fi
  if grep -qiE 'bitlocker|e3c9e316-0b5c-4db8-817d-f92df00215ae' < <(lsblk -nro FSTYPE,PARTTYPE "/dev/$d"); then rodzaj=windows; fi
  while IFS='|' read -r c typ fs lab; do
    [[ $typ == part || $typ == disk ]] || continue
    case $fs in
      '') continue ;;
      vfat)
        w=0; zajrzyj "$c" EFI/debian || w=$?
        if [[ -z $rozruch && $w != 1 ]]; then rodzaj=blok; opis="może tu leżeć program startowy Debiana"; return; fi
        if zajrzyj "$c" EFI/Microsoft; then rodzaj=windows; else pliki+=", vfat${lab:+ „$lab”}"; fi ;;
      ntfs|BitLocker)
        w=0; zajrzyj "$c" Windows/System32 bootmgr || w=$?
        if [[ $w == 0 ]]; then rodzaj=windows; elif [[ $w == 2 ]]; then ntfs=1; fi
        pliki+=", $fs${lab:+ „$lab”}" ;;
      ext[234]|btrfs|xfs) if zajrzyj "$c" etc/os-release usr/lib/os-release @/etc/os-release @rootfs/etc/os-release root/etc/os-release; then linux=1; fi; pliki+=", $fs${lab:+ „$lab”}" ;;
      *) pliki+=", $fs${lab:+ „$lab”}" ;;
    esac
  done < <(lsblk -npo NAME,TYPE,FSTYPE,LABEL -P "/dev/$d" | sed -E 's/^NAME="([^"]*)" TYPE="([^"]*)" FSTYPE="([^"]*)" LABEL="([^"]*)"$/\1|\2|\3|\4/')
  if [[ $rodzaj == windows ]]; then opis="WINDOWS"
  elif [[ -n $linux ]]; then rodzaj=system; opis="inny Linux"
  elif [[ -n $ntfs ]]; then rodzaj=system; opis="pliki albo Windows, nie da się zajrzeć"
  elif [[ -n $pliki ]]; then opis="ma partycje: ${pliki#, }"
  else opis="ma partycje, których nie umiem odczytać"; fi
}

# ---- lista
nazwy=(); rodzaje=(); opisy=(); pewne=(); puste=(); okna=()
echo; echo "Dyski w tym komputerze:"; echo
while read -r d typ ro rozm; do
  [[ $typ == disk && $ro == 0 && $d != zram* && $d != fd* ]] || continue
  ((rozm >= 16000000000)) || continue   # pendrive z instalatorem i puste czytniki kart pomijamy
  zbadaj "$d"
  gdzie=wewnętrzny; if [[ $(lsblk -dno TRAN "/dev/$d") == usb ]]; then gdzie=USB; fi
  info="$d, $(lsblk -dno SIZE "/dev/$d" | tr -d ' '), $gdzie, $(lsblk -dno MODEL "/dev/$d" | xargs -r || true)"
  info=${info%, }
  if [[ $rodzaj == blok ]]; then printf '     %s: %s, nie ruszam\n' "$info" "$opis"; continue; fi
  nazwy+=("$d"); rodzaje+=("$rodzaj"); opisy+=("$opis"); pewne+=("$(lsblk -dno SIZE,SERIAL,WWN,PTUUID -b "/dev/$d")")
  kol=$Z; if [[ $rodzaj == pusty ]]; then kol=$G; puste+=("${#nazwy[@]}"); elif [[ $rodzaj == windows ]]; then kol=$C; okna+=("$d"); fi
  printf '  %d) %s: %s%s%s\n' "${#nazwy[@]}" "$info" "$kol" "$opis" "$N"
done < <(lsblk -dbnro NAME,TYPE,RO,SIZE)
echo

numery=$(printf ' lub %s' ${puste[@]+"${puste[@]}"}); numery=${numery# lub }
((${#nazwy[@]})) || stop "Nie ma tu drugiego dysku, który można wziąć na chmurę. Podłącz dysk i uruchom skrypt jeszcze raz."
if ((${#okna[@]})); then
  echo "${Z}Uwaga: na dysku ${okna[*]} jest Windows.${N}"
  if ((${#puste[@]})); then echo "Możesz go zostawić i wziąć pusty dysk, numer ${numery}."
  elif ((${#nazwy[@]} > ${#okna[@]})); then echo "Możesz go zostawić i wybrać inny dysk z listy."
  else echo "Innego dysku nie ma. Jeśli Windows ma zostać, wciśnij Enter, podłącz drugi dysk i uruchom skrypt jeszcze raz."; fi
  echo
elif ((${#puste[@]})); then echo "Pusty dysk ma numer ${numery}."; echo; fi

o=$(pytaj "Który dysk na chmurę? Wpisz numer, sam Enter = żaden: ")
[[ -n $o ]] || stop "Nie wybrano dysku."
[[ $o =~ ^[0-9]{1,2}$ ]] && ((10#$o >= 1 && 10#$o <= ${#nazwy[@]})) || stop "Nie ma takiego numeru na liście."
i=$((10#$o - 1)); d=${nazwy[$i]}; r=${rodzaje[$i]}

# ---- potwierdzenie
echo; lsblk -o NAME,SIZE,FSTYPE,LABEL "/dev/$d"; echo
haslo=KASUJ
case $r in
  pusty) echo "Dysk $d wygląda na pusty. Zostanie sformatowany na chmurę." ;;
  windows) haslo="KASUJ WINDOWS"; echo "${C}Na tym dysku jest Windows. Zniknie razem ze wszystkimi plikami i już się nie uruchomi.${N}"; echo "Tego nie da się cofnąć." ;;
  *) echo "${C}Ten dysk nie jest pusty: ${opisy[$i]}. Wszystko na nim zniknie.${N}"; echo "Tego nie da się cofnąć." ;;
esac
[[ $(pytaj "Wpisz $haslo, żeby skasować dysk $d, sam Enter = rezygnuję: ") == "$haslo" ]] || stop "Zrezygnowano."
# Dysk mógł zostać przepięty, kiedy skrypt czekał na odpowiedź.
[[ $(lsblk -dno SIZE,SERIAL,WWN,PTUUID -b "/dev/$d" 2>/dev/null) == "${pewne[$i]}" && -z $(lsblk -nro MOUNTPOINTS "/dev/$d" | tr -d '[:space:]') ]] || stop "Dysk $d zmienił się w międzyczasie. Uruchom skrypt jeszcze raz."

mapfile -t czesci < <(lsblk -nrpo NAME,TYPE "/dev/$d" | awk '$2 == "part" { print $1 }')
for c in ${czesci[@]+"${czesci[@]}"}; do wipefs -qaf "$c"; done
wipefs -qaf "/dev/$d"
echo 'type=linux' | sfdisk -q --wipe always --wipe-partitions always --label gpt "/dev/$d" >/dev/null
udevadm settle
czesc=$(lsblk -nrpo NAME,TYPE "/dev/$d" | awk '$2 == "part" { print $1; exit }')
[[ -n $czesc ]] || { echo "Dysk skasowany, ale nie widzę nowej partycji. Uruchom serwer ponownie i włącz skrypt jeszcze raz." >&2; exit 1; }
mkfs.ext4 -q -F -m 1 -L CHMURA "$czesc"
udevadm settle
if [[ $r == windows || $r == system ]] && command -v update-grub >/dev/null; then update-grub >/dev/null 2>&1 || true; fi

echo; echo "${G}Gotowe. Dysk chmury:${N}"
lsblk -o NAME,SIZE,FSTYPE,LABEL "/dev/$d"
echo; echo "Teraz uruchom:  sudo bash m900-setup.sh"
echo "Skrypt rozpozna ten dysk i nie będzie go już kasował."
