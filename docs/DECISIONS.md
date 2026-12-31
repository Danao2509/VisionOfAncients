# Décisions techniques

## 2026-12-31 — Préparation du test Android

- Le projet est importé par Godot 4.3 et la scène principale démarre en mode headless sans erreur de script.
- Le premier export Android a échoué avant de produire un APK : modèles d'export Godot absents, Java SDK non configuré et keystore debug absent.
- Contournement retenu : installer les modèles d'export Godot 4.3 dans le runner, installer/configurer OpenJDK 17 et générer un keystore debug CI temporaire.
- Le workflow `.github/workflows/build001-validation.yml` a été ajusté en conséquence.
- Décision de contrôle : le workflow est désormais déclenché uniquement par `workflow_dispatch`, afin qu'un commit documentaire ou une modification ordinaire ne lance pas un build sans demande explicite.
- Aucun changement de moteur ni d'idée de jeu n'a été effectué.
- Le run #7, lancé automatiquement par le commit du brief avant la désactivation du déclenchement sur push, reste un contrôle de l'ancienne configuration. Il ne valide pas encore les nouvelles corrections.


## 2026-12-31 — Nouvelle direction artistique isométrique 3D

- Direction artistique validée par l'utilisateur à partir de sa référence visuelle : RPG tactique 3D isométrique, caméra orthographique, fortifications médiévales en pierre, tours, toits, passerelles et escaliers en bois, terrains à plusieurs hauteurs.
- Le prototype Godot passe d'un rendu Node2D dessiné à une scène Node3D procédurale, compatible avec l'export Android GL Compatibility.
- La première maquette 3D comprend une carte de Valclair, un donjon fortifié, des plateformes surélevées, des éléments de décor, six unités, une grille bleue de déplacement et violette d'attaque, et les commandes de combat tactique.
- Le moteur reste Godot ; Higgsfield 3D Jutsu est utilisé en parallèle comme atelier de scène 3D et de référence de production.
- Le présent build est une maquette jouable de direction artistique, pas encore un niveau final avec modèles de personnages détaillés.
