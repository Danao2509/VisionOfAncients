# Décisions techniques

## 2026-12-31 — Préparation du test Android

- Le projet est importé par Godot 4.3 et la scène principale démarre en mode headless sans erreur de script.
- Le premier export Android a échoué avant de produire un APK : modèles d'export Godot absents, Java SDK non configuré et keystore debug absent.
- Contournement retenu : installer les modèles d'export Godot 4.3 dans le runner, installer/configurer OpenJDK 17 et générer un keystore debug CI temporaire.
- Le workflow `.github/workflows/build001-validation.yml` a été ajusté en conséquence.
- Décision de contrôle : le workflow est désormais déclenché uniquement par `workflow_dispatch`, afin qu'un commit documentaire ou une modification ordinaire ne lance pas un build sans demande explicite.
- Aucun changement de moteur ni d'idée de jeu n'a été effectué.
- Le run #7, lancé automatiquement par le commit du brief avant la désactivation du déclenchement sur push, reste un contrôle de l'ancienne configuration. Il ne valide pas encore les nouvelles corrections.
