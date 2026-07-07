# Note de reprise — Magazine Infos (module rédacteurs)

## Où on en est (au 2026-07-07)

### ✅ Terminé
- **Flutter 3.44.5** installé dans `C:\src\flutter` (ajouté au PATH utilisateur)
- **Git** installé
- **Android SDK** : licences acceptées, image système téléchargée
- **Émulateur** `Pixel_7a` créé et fonctionnel (VT-x activé dans le BIOS)
- **Projet** `C:\Users\Lenovo\magazine_infos` créé avec la structure demandée
- **Code complet écrit** (les 4 fichiers) + dépendances `sqflite` / `path`
- `flutter analyze` : **0 erreur**

### ⏳ Reste à faire
1. **Lancer l'app** sur l'émulateur (le build Gradle était en cours, ~90% fait — le cache est déjà rempli, donc le prochain build sera rapide)
2. **Tester le CRUD** : ajout / liste / modification / suppression
3. **Captures d'écran** de chaque fonctionnalité
4. (Optionnel) zip + dépôt GitHub pour la remise

## Comment reprendre (commandes)

Ouvrir un terminal (PowerShell). Si `flutter` n'est pas reconnu, redémarre le terminal (le PATH est enregistré).

```powershell
# 1. Démarrer l'émulateur
& "$env:LOCALAPPDATA\Android\sdk\emulator\emulator.exe" -avd Pixel_7a

# 2. Lancer l'app (dans le dossier du projet)
cd C:\Users\Lenovo\magazine_infos
flutter run
```

Une fois l'app lancée : `r` = hot reload, `R` = restart, `q` = quitter.

## Structure du projet
```
lib/
  main.dart                       -> MonApplication (thème rose, home: RedacteurInterface)
  modele/redacteur.dart           -> classe Redacteur (id, nom, prenom, email) + toMap/fromMap/sansId
  services/database_manager.dart  -> singleton SQLite (redacteurs.db) : CRUD complet
  views/redacteur_interface.dart  -> écran principal : formulaire + liste + dialogues modif/suppr
```

## Notes techniques
- JDK utilisé : celui d'Android Studio (`C:\Program Files\Android\Android Studio\jbr`)
- Émulateur : nécessite VT-x activé dans le BIOS (déjà fait)
