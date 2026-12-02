# La gravité — spécification

Date : 01/12/2026 · Statut : approuvée le 01/12 · S'ajoute à la spec principale [`2026-10-15-pokepet-design.md`](2026-10-15-pokepet-design.md).

## 1. Pourquoi

Aujourd'hui, on pose le compagnon où l'on veut, même au milieu de l'écran, et il y reste. Bérenger veut qu'il ait un poids : lâché en hauteur, il retombe ; lancé d'un geste de la souris, il part avec l'élan, fait une courbe, rebondit et se pose. C'est pour le plaisir du geste, en option.

## 2. Ce qu'on construit

- **Un réglage « Gravité »** dans l'onglet Réglages, **éteint par défaut**, retenu d'un lancement à l'autre (clé `gravite`).
- **Gravité éteinte** : rien ne change, ni le glisser ni la position retenue.
- **Gravité allumée** :
  - **Le sol** est le bas de la zone utile de l'écran où se trouve le compagnon (au-dessus du Dock), à la hauteur de la position par défaut : les pieds du sprite à 47 points du bas (`DefaultPlacement.bottomMargin`). Position par défaut et atterrissage tombent donc au même niveau. *(choix de Claude)*
  - **Lâché sans élan**, il tombe droit.
  - **Lancé**, il part avec les trois quarts de la vitesse de la souris au moment du lâcher (mesurée sur les ~0,1 s précédentes, plafonnée ; adouci le 02/12, le lancer partait trop vite), décrit une parabole, **rebondit sur les bords gauche, droit et haut** de l'écran où il a été lâché, puis sur le sol avec des rebonds de plus en plus petits, et s'arrête.
  - **On peut le rattraper en plein vol** : cliquer dessus arrête le vol et reprend le glisser.
  - Pendant le vol, ni balade ni geste (comme pendant le glisser) ; l'animation reste celle du moment.
  - **Sa maison** (le point d'où partent ses balades) devient l'endroit où il atterrit ; c'est cette position qui est retenue, pas celle du lâcher.
  - **Allumer la gravité** le fait tomber tout de suite de là où il est. L'éteindre le laisse où il est.
  - **Au lancement**, si la position retenue est en hauteur (d'avant la gravité), il tombe.
  - **Après un changement de taille**, il se recale sur le sol (une chute de quelques points).

## 3. Non-objectifs

- Se poser sur les fenêtres (façon Shimeji) : écarté le 01/12, le sol est le bas de l'écran.
- Traverser d'un écran à l'autre en vol : un lancer rebondit sur les bords de l'écran où il a été lâché. Le glisser, lui, passe toujours d'un écran à l'autre.
- Une animation propre au vol ou à l'atterrissage : `Hurt`, `Hop` et `Rotate` disent « échoué », « en attente » et « fini » ; on n'en détourne aucune. À ajouter plus tard si le vol paraît raide.

## 4. Approches

| Approche | Ce qu'elle donne | Retenue |
|---|---|---|
| **Physique maison** dans `PokepetCore` | position + vitesse + gravité, rebonds amortis, avancée à chaque image par la boucle à 60 Hz qui existe déjà ; testable sans écran ; rattrapable en vol | **oui** (choisie le 01/12) |
| Physique SpriteKit | demande une scène plein écran ; mal adaptée à une petite fenêtre qui bouge | non |
| Courbe Core Animation précalculée | rebonds factices, difficile à interrompre en vol | non |

## 5. Ce qui change

- **`app/PokepetCore/Flight.swift`** (nouveau) : l'état d'un vol (position du coin bas-gauche de la fenêtre, vitesse) et son pas de temps, dans une zone donnée (murs, plafond, sol). Pur, sans AppKit.
- **`app/PokepetCore/ThrowVelocity.swift`** (nouveau) : la vitesse du lancer à partir des derniers points de la souris, plafonnée.
- **`Preferences`** : `gravity: Bool`, clé `gravite`, faux par défaut.
- **`MouseGestures`** : garde les derniers points du glisser ; au lâcher, transmet la vitesse.
- **`Loops`** : démarre, avance et termine le vol ; calcule le sol par écran avec `DefaultPlacement` ; retient la position à l'atterrissage. Si `Loops` dépasse une taille raisonnable, la conduite du vol va dans son propre fichier côté app.
- **`SettingsTab` / `PopoverModel`** : l'interrupteur « Gravité ».
- **Tests** : `tests/app/PokepetCore/FlightTests.swift`, `ThrowVelocityTests.swift`, et le nouveau réglage dans `PreferencesTests.swift`.

## 6. Laissé au constructeur

Les constantes, à régler à l'essai : gravité de l'ordre de 2 500 pt/s² (une chute d'un écran en moins d'une seconde), rebond sur les murs ×0,6, sur le sol ×0,4 avec un frottement horizontal, arrêt sous ~150 pt/s, lancer à 75 % de la vitesse de la souris, plafonné à 2 200 pt/s (réglé le 02/12 ; au départ 100 % et 3 000 pt/s).
