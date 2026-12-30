# Vision of Ancients — Build 001

Prototype Godot 4.x pour Android, en orientation paysage.

## Contenu
- Petit village isométrique : déplacement au toucher, maisons, arbres et PNJ.
- Zone de combat isométrique : trois héros, trois ennemis, déplacement sur grille, attaques au contact, tour ennemi et réinitialisation.
- Graphismes provisoires dessinés en code, sans ressources externes.

## Ouvrir le projet
1. Installer Godot 4.3 ou plus récent.
2. Importer ce dossier via `project.godot`.
3. Lancer la scène principale.
4. Utiliser le bouton en haut à droite pour passer du village au combat.

## Contrôles
- Village : toucher le sol pour marcher.
- Combat : toucher un héros pour le sélectionner, une case libre proche pour se déplacer, un ennemi adjacent pour attaquer. Boutons en bas pour attaquer, terminer le tour et recommencer.

## Limites du Build 001
Prototype de validation du déplacement et de la boucle tactique. Les graphismes sont temporaires et l'IA est très simple. Aucun APK n'est inclus : l'export Android nécessite les modèles d'export Godot et le SDK Android configurés.
