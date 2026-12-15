# Escape game de Noël

Les lutins ont caché sur votre serveur les codes dont le Père Noël a besoin pour partir. Retrouvez les 9 codes le plus vite possible, uniquement avec le terminal.

## Installation

```
git clone <adresse du dépôt>
cd escape-noel
sudo ./install.sh
cd ~ && rm -rf escape-noel
lutin
```

## Règles

- `lutin` affiche la mission en cours ; `lutin CODE` valide un code ; `lutin aide` donne un indice (2 minutes de pénalité).
- Interdit de lire les scripts du jeu ou de fouiller dans `/usr/local/share/lutin` : ce serait de la triche.
- Le chronomètre démarre au premier `lutin`.
