#!/bin/sh
# Podłącza OPIS sprzed 0.7.15 do kanału aktualizacji i od razu aktualizuje. Potem wystarcza przycisk „Zaktualizuj system i programy”.
#   curl -fsSL https://111bioly.github.io/opis-aktualizacje/start.sh | sudo sh
set -eu
start() {
  export DEBIAN_FRONTEND=noninteractive
  A=https://111bioly.github.io/opis-aktualizacje
  [ "$(id -u)" = 0 ] || { echo "Uruchom to polecenie z sudo."; exit 1; }
  [ "$(dpkg --print-architecture)" = amd64 ] && dpkg -s opisos-wyglad >/dev/null 2>&1 || { echo "To nie jest komputer z OPIS."; exit 1; }
  mkdir -p /usr/share/keyrings
  curl -fsSL "$A/opis.gpg" -o /usr/share/keyrings/opis.gpg
  chmod 644 /usr/share/keyrings/opis.gpg
  printf 'Types: deb\nURIs: %s\nSuites: opis\nComponents: main\nArchitectures: amd64\nSigned-By: /usr/share/keyrings/opis.gpg\n' "$A" > /etc/apt/sources.list.d/opis.sources
  echo "Robię punkt przywracania. To może potrwać kilka minut, nie wyłączaj komputera."
  /usr/lib/opis/punkt utworz || true
  apt-get update
  apt-get install -y --only-upgrade -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold opisos-wyglad opis-singarena
  echo; echo "Gotowe: OPIS $(dpkg-query -W -f '${Version}' opisos-wyglad). Uruchom komputer ponownie."
}
start
