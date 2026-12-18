#!/usr/bin/env bash
# Mode expert de l'escape game de Noël : missions 10 à 15
# À lancer avec : sudo ./expert.sh   (après install.sh, ou en cours de partie)
set -e
if [ "$(id -u)" -ne 0 ] || [ -z "$SUDO_USER" ]; then
  echo "Lancez ce script avec sudo depuis votre compte : sudo ./expert.sh"; exit 1
fi
CODES=/usr/local/share/lutin/codes
[ -f "$CODES" ] || { echo "Installez d'abord le jeu : sudo ./install.sh"; exit 1; }
U="$SUDO_USER"; H=$(getent passwd "$U" | cut -d: -f6); E="$H/atelier/expert"
d() { echo "$1" | base64 -d | rev; }

rm -rf "$E" /var/lib/pole-nord
mkdir -p "$E/entrepot" "$E/colis" "$E/listes"

# 10. un seul paquet appartient au groupe des lutins
getent group lutins >/dev/null || groupadd lutins
for i in $(seq 1 400); do echo "paquet $i : rien d'intéressant" > "$E/entrepot/paquet-$i.txt"; done
echo "Paquet des lutins, code : $(d VE9MRVJHCg==)" > "$E/entrepot/paquet-217.txt"

# 11. un seul prénom n'apparaît qu'une fois
prenoms=(emma louis jade gabriel louise arthur alice jules ambre leo rose adam anna hugo lina noah mia nathan chloe tom ines paul zoe raphael)
{ for r in 1 2 3; do for p in "${prenoms[@]}"; do for k in $(seq 1 $(( (${#p} + r) % 4 + 2 ))); do echo "$p"; done; done; done
  d Tk9DT0xGCg== | tr '[:upper:]' '[:lower:]'; } | shuf > "$E/invites.txt"

# 12. un colis dans un colis dans un colis
T=$(mktemp -d)
echo "Tout au fond du colis, le code : $(d WFVPSAo=)" > "$T/code.txt"
tar -czf "$T/papier-cadeau.tar.gz" -C "$T" code.txt
tar -czf "$T/carton.tar.gz" -C "$T" papier-cadeau.tar.gz
tar -czf "$E/colis/colis-mystere.tar.gz" -C "$T" carton.tar.gz
rm -rf "$T"

# 13. deux versions de la liste, une seule ligne change
for i in $(seq 1 600); do echo "$i. ${prenoms[$((i % 24))]} : sage, cadeau prévu"; done > "$E/listes/liste-v1.txt"
sed "388s/.*/388. nathan : sage, code $(d Tk9SUkFNCg==)/" "$E/listes/liste-v1.txt" > "$E/listes/liste-v2.txt"

chown -R "$U:$U" "$E"
chgrp lutins "$E/entrepot/paquet-217.txt"

# 14. un service suspect
cat > /etc/systemd/system/lutin-farceur.service <<EOF
[Unit]
Description=Lutin farceur (escape game de Noel)

[Service]
ExecStart=/bin/bash -c 'echo "Hi hi, vous ne trouverez jamais mon code : $(d VFJFVk5JUEFTCg==)"; exec sleep infinity'

[Install]
WantedBy=multi-user.target
EOF
if [ -d /run/systemd/system ]; then
  systemctl daemon-reload
  systemctl enable --now lutin-farceur.service >/dev/null 2>&1
fi

# 15. une aiguille dans une botte de foin, réservée à l'administrateur
mkdir -p /var/lib/pole-nord
for i in $(seq 1 150); do
  dir="/var/lib/pole-nord/$((i % 6))/$((i % 5))"; mkdir -p "$dir"
  head -c $(( 1000 + (i * 37) % 3000 )) /dev/urandom | base64 > "$dir/flocon-$i.dat"
done
f="/var/lib/pole-nord/3/2/flocon-final.dat"
printf '%s\n' "Le dernier code est $(d TEVPTlhVRVlPSgo=)" > "$f"
head -c $(( 2026 - $(stat -c %s "$f") )) /dev/zero | tr '\0' '*' >> "$f"
while [ -n "$(find /var/lib/pole-nord -size 2026c ! -name flocon-final.dat)" ]; do
  find /var/lib/pole-nord -size 2026c ! -name flocon-final.dat -exec sh -c 'echo x >> "$1"' _ {} \;
done
chmod -R go= /var/lib/pole-nord

# codes : les 9 premiers + les 6 du mode expert
head -n 9 "$CODES" > "$CODES.tmp"
for c in VE9MRVJHCg== Tk9DT0xGCg== WFVPSAo= Tk9SUkFNCg== VFJFVk5JUEFTCg== TEVPTlhVRVlPSgo=; do
  echo -n "$(d $c)" | sha256sum | cut -d' ' -f1; done >> "$CODES.tmp"
mv "$CODES.tmp" "$CODES"; chmod 644 "$CODES"
install -m 755 "$(dirname "$0")/lutin" /usr/local/bin/lutin
echo
echo "  Le mode expert est prêt : 6 missions de plus."
echo "  Tapez : lutin"
echo
