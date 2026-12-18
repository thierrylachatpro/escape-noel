# Escape game de Noël

Les lutins ont caché sur votre serveur les codes dont le Père Noël a besoin pour partir. Retrouvez les 15 codes le plus vite possible, uniquement avec le terminal : 9 missions, puis 6 missions en mode expert.

## Installation

```
git clone https://github.com/thierrylachatpro/escape-noel.git
cd escape-noel
sudo ./install.sh
cd ~ && rm -rf escape-noel
lutin
```

## Vous avez déjà fini les 9 premières missions ?

Ajoutez le mode expert sans perdre votre partie ni votre chrono :

```
git clone https://github.com/thierrylachatpro/escape-noel.git
cd escape-noel
sudo bash expert.sh
cd ~ && rm -rf escape-noel
lutin
```

## Règles

- `lutin` affiche la mission en cours ; `lutin CODE` valide un code ; `lutin aide` donne un indice (2 minutes de pénalité).
- Interdit de lire les scripts du jeu ou de fouiller dans `/usr/local/share/lutin` : ce serait de la triche.
- Le chronomètre démarre au premier `lutin`.
