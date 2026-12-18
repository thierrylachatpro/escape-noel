#!/usr/bin/env bash
# Installation de l'escape game de Noël — à lancer avec : sudo ./install.sh
set -e
if [ "$(id -u)" -ne 0 ] || [ -z "$SUDO_USER" ]; then
  echo "Lancez ce script avec sudo depuis votre compte : sudo ./install.sh"; exit 1
fi
U="$SUDO_USER"; H=$(getent passwd "$U" | cut -d: -f6); A="$H/atelier"
d() { echo "$1" | base64 -d | rev; }   # les codes ne sont pas écrits en clair

rm -rf "$A" "$H/.lutin" /opt/pole-nord
mkdir -p "$A/hotte" "$A/coffre" "$A/sacs"

# 1. étiquette cachée
echo "Code : $(d TklQQVMK)" > "$A/.etiquette"

# 2. la hotte : beaucoup de lettres, une seule de Lucie
prenoms=(emma louis jade gabriel louise arthur alice jules ambre leo rose adam anna hugo lina noah mia nathan chloe tom ines paul zoe raphael)
coul=(rouge vert or argent blanc)
n=0
for c in "${coul[@]}"; do for s in a b c d; do for k in 1 2 3; do
  mkdir -p "$A/hotte/$c/$s/$k"
  for p in "${prenoms[@]:$(( (n*7) % 20 )):4}"; do
    echo "Cher Père Noël, je voudrais un vélo. Signé $p" > "$A/hotte/$c/$s/$k/lettre-de-$p-$n.txt"
  done; n=$((n+1))
done; done; done
echo "Cher Père Noël, voici le code des lutins : $(d RUROQUxSSVVHCg==)" > "$A/hotte/argent/c/2/lettre-de-lucie.txt"

# 3 et 4. le registre des cadeaux
cadeaux=("vélo" "chocolat noir" "puzzle" "livre" "chocolat blanc" "console" "peluche" "jeu de société" "chocolat au lait" "trottinette" "pull" "ballon" "luge")
villes=(Amiens Abbeville Albert Doullens Péronne Montdidier Ham Corbie)
awk -v n=5000 -v c="$(IFS='|'; echo "${cadeaux[*]}")" -v v="$(IFS='|'; echo "${villes[*]}")" -v p="$(IFS='|'; echo "${prenoms[*]}")" '
BEGIN { nc=split(c,C,"|"); nv=split(v,V,"|"); np=split(p,P,"|");
  for (i=1;i<=n;i++) printf "%04d | %-8s | %-10s | %s\n", i, P[(i*7)%np+1], V[(i*3)%nv+1], C[(i*i+3*i)%nc+1] }' > "$A/registre.txt"
sed -i "3141s/.*/3141 | rudolph  | Pôle Nord  | renne-rouge : le code est $(d VUFFTklBUlQK)/" "$A/registre.txt"
nb=$(grep -c chocolat "$A/registre.txt")

# 5. le coffre fermé
echo "Le code du coffre est $(d RUxJT1RFCg==)" > "$A/coffre/secret.txt"
chmod 000 "$A/coffre/secret.txt"

# 6. le message codé
echo "Bravo ! Le code est $(d RUVOSU1FSEMK)" | base64 > "$A/message.txt"

# 7. les sacs
for s in chaussettes:40 mandarines:120 jouets:300 bonbons:80 cartes:15 rubans:60 ; do
  head -c $(( ${s#*:} * 1024 )) /dev/zero > "$A/sacs/${s%%:*}.dat"; done
head -c $(( 900 * 1024 )) /dev/zero > "$A/sacs/$(d RVRPTExJUEFQCg== | tr '[:upper:]' '[:lower:]').dat"

# 8. la liste du Père Noël
mkdir -p /opt/pole-nord
echo "Liste du Père Noël — code : $(d RUhDVUIK)" > /opt/pole-nord/liste.txt
chmod 700 /opt/pole-nord; chmod 600 /opt/pole-nord/liste.txt

# 9. le journal
mots=(ANNULE REPORTE NEIGE RETARD BROUILLARD)
for i in $(seq 1 2000); do
  if [ $((i % 250)) -eq 0 ]; then echo "2026-12-$(printf %02d $((i/250+10))) 0$((i%9)):00 DEPART traineau prevu ${mots[$((i/250 % 5))]}"
  else echo "2026-12-$(printf %02d $((i/100+1))) $((i%24)):$((i%60)) lutin-$((i%12)) emballage cadeau $i termine"; fi
done > "$A/journal.log"
echo "2026-12-24 23:59 DEPART traineau confirme $(d VElVTklNCg==)" >> "$A/journal.log"
for i in $(seq 2001 2040); do echo "2026-12-24 23:$((i%60)) lutin-$((i%12)) rangement atelier $i termine"; done >> "$A/journal.log"

chown -R "$U:$U" "$A"

# codes de validation (empreintes uniquement)
mkdir -p /usr/local/share/lutin
{ for c in TklQQVMK RUROQUxSSVVHCg== VUFFTklBUlQK; do echo -n "$(d $c)" | sha256sum | cut -d' ' -f1; done
  echo -n "$nb" | sha256sum | cut -d' ' -f1
  for c in RUxJT1RFCg== RUVOSU1FSEMK RVRPTExJUEFQCg== RUhDVUIK VElVTklNCg==; do echo -n "$(d $c)" | sha256sum | cut -d' ' -f1; done
} > /usr/local/share/lutin/codes
chmod 644 /usr/local/share/lutin/codes
install -m 755 "$(dirname "$0")/lutin" /usr/local/bin/lutin
bash "$(dirname "$0")/expert.sh" >/dev/null   # missions 10 à 15
echo
echo "  L'atelier des lutins est prêt."
echo "  1. Supprimez le dossier du jeu : cd ~ && rm -rf escape-noel"
echo "  2. Puis tapez : lutin"
echo
