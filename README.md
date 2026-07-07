# Magazine Infos — Gestion des rédacteurs

Application Flutter de gestion des rédacteurs d'un magazine, avec **stockage local SQLite** (package `sqflite`, sans backend en ligne). CRUD complet : ajout, liste, modification, suppression.

## Fonctionnalités

- **Création** : formulaire (nom, prénom, email) avec validation
- **Lecture** : liste triée par nom, chargée automatiquement au démarrage
- **Modification** : dialogue pré-rempli
- **Suppression** : avec dialogue de confirmation
- **Persistance** : les données survivent au redémarrage (SQLite)

### Bonus
- Recherche locale (icône loupe dans l'AppBar)
- Validation email plus stricte (regex)
- Bouton « tout supprimer » avec confirmation
- SnackBar de retour après chaque action

## Structure du projet

```
lib/
  main.dart                       # MonApplication (thème rose, point d'entrée)
  modele/
    redacteur.dart                # Modèle Redacteur (toMap / fromMap / sansId)
  services/
    database_manager.dart         # Singleton SQLite : CRUD sur redacteurs.db
  views/
    redacteur_interface.dart      # Écran principal + dialogues modif/suppression
```

## Dépendances

- `sqflite` — base de données SQLite locale
- `path` — construction du chemin de la base

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Captures d'écran

Voir le dossier [`captures/`](captures/) : écran initial, ajout, liste, modification, suppression, recherche, validation email.
