# Guide des Erreurs TestFlight - GiveEats Manager

Ce document liste toutes les erreurs rencontrées et leurs solutions pour automatiser les futurs builds TestFlight.

## CHECKLIST PRÉ-BUILD (À vérifier systématiquement)

### 1. Numéro de Build
⚠️ **TOUJOURS demander explicitement** : "Quel numéro de build dois-je utiliser ?"
- Les builds sont immuables sur App Store Connect
- Si build N existe déjà → erreur "duplicate build number"
- Dernier build connu : **16**

**Fichier à vérifier** : Aucun (passé en paramètre `--build-number=X`)

### 2. Configuration des Storyboards

#### Erreur : "Failed Registering Bundle Identifier" + "No profiles found"
**Cause** : Références storyboard corrompues dans `project.pbxproj`

**Vérification** :
```bash
grep -A3 "PBXVariantGroup" ios/Runner.xcodeproj/project.pbxproj
```
Les sections `children` doivent contenir les références `Base`.

**Correction** : S'assurer que les `PBXVariantGroup` ont des children non vides :
```
97C146FA1CF9000F007C117D /* Main.storyboard */ = {
    isa = PBXVariantGroup;
    children = (
        97C146FB1CF9000F007C117D /* Base */,
    );
    ...
};
```

#### Erreur : "The document could not be opened. (com.apple.InterfaceBuilder error -1)"
**Cause** : `targetRuntime` incorrect dans les fichiers storyboard

**Fichiers concernés** :
- `ios/Runner/Base.lproj/Main.storyboard`
- `ios/Runner/Base.lproj/LaunchScreen.storyboard`

**Correction** : Remplacer :
```xml
<!-- INCORRECT -->
targetRuntime="AppleSDK"

<!-- CORRECT -->
targetRuntime="iOS.CocoaTouch"
```

Avec toolsVersion compatible Xcode 26 :
```xml
toolsVersion="17150"
targetRuntime="iOS.CocoaTouch"
```

### 3. Configuration Podfile

#### Erreur : "Unable to find a target named `RunnerTests`"
**Cause** : Référence à `RunnerTests` dans Podfile mais la cible n'existe pas dans Xcode

**Fichier** : `ios/Podfile`

**Vérification** : Rechercher et supprimer si présent :
```ruby
target 'RunnerTests' do
  inherit! :search_paths
end
```

### 4. Équipe de Développement

#### Erreur : "No profiles for 'X' were found" ou "Failed Registering Bundle Identifier"
**Cause** : `DEVELOPMENT_TEAM` vide dans project.pbxproj

**Vérification** :
```bash
grep "DEVELOPMENT_TEAM" ios/Runner.xcodeproj/project.pbxproj
```

**Valeur attendue** : `T4JXTT5RL2`

**Correction** (remplacer toutes les occurrences) :
```
DEVELOPMENT_TEAM = T4JXTT5RL2;
```

### 5. Bundle ID

#### Erreur : "The app identifier X cannot be registered to your development team because it is not available"
**Cause** : Bundle ID déjà utilisé ou mal configuré

**Valeur actuelle valide** : `com.giveats.manager.ios2026`

**Vérification** :
```bash
grep "PRODUCT_BUNDLE_IDENTIFIER" ios/Runner.xcodeproj/project.pbxproj
```

### 6. Nom de l'Application

**Valeur attendue** : `Giveats Manager` (pas "GiveEats Manager")

**Fichier** : `ios/Runner/Info.plist`

**Clés à vérifier** :
- `CFBundleDisplayName`
- `CFBundleName`

### 7. Icône de l'Application

**Source** : `/Users/user/Downloads/icon.png`
**Destination** : `assets/images/app_icon.png`

**Configuration pubspec.yaml** :
```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/app_icon.png"
  remove_alpha_ios: true  # ⚠️ OBLIGATOIRE pour Apple
```

**Commande** :
```bash
flutter pub run flutter_launcher_icons
```

### 8. Permissions (Info.plist)

Vérifier la présence de ces clés obligatoires pour les plugins utilisés :

```xml
<key>NSCameraUsageDescription</key>
<string>La caméra est utilisée pour scanner les QR codes des tables et prendre des photos de vos plats.</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Permet de sélectionner des images de vos plats et de votre restaurant.</string>

<key>NSMicrophoneUsageDescription</key>
<string>Le microphone peut être utilisé pour certaines fonctionnalités audio si activées par l'utilisateur.</string>

<key>NSLocationWhenInUseUsageDescription</key>
<string>La localisation permet d'afficher les restaurants proches.</string>
```

### 9. Plateforme iOS

**Fichier** : `ios/Podfile`

**Doit être** : `platform :ios, '13.0'` (décommenté)

---

## SCRIPT DE VÉRIFICATION PRÉ-BUILD

```bash
#!/bin/bash
echo "=== Vérification pré-build TestFlight ==="

# 1. Vérifier numéro de build
read -p "Quel numéro de build utiliser ? (dernier: 16) " BUILD_NUMBER

# 2. Vérifier storyboards
echo "Vérification des storyboards..."
grep -q 'targetRuntime="AppleSDK"' ios/Runner/Base.lproj/*.storyboard && echo "❌ ERREUR: targetRuntime incorrect" || echo "✅ targetRuntime OK"

# 3. Vérifier DEVELOPMENT_TEAM
grep -q "DEVELOPMENT_TEAM = T4JXTT5RL2" ios/Runner.xcodeproj/project.pbxproj && echo "✅ Development Team OK" || echo "❌ ERREUR: Development Team manquant"

# 4. Vérifier Bundle ID
grep -q "com.giveats.manager.ios2026" ios/Runner.xcodeproj/project.pbxproj && echo "✅ Bundle ID OK" || echo "❌ ERREUR: Bundle ID incorrect"

# 5. Vérifier nom de l'app
grep -q "Giveats Manager" ios/Runner/Info.plist && echo "✅ Display Name OK" || echo "❌ ERREUR: Display Name incorrect"

# 6. Vérifier remove_alpha_ios
grep -q "remove_alpha_ios: true" pubspec.yaml && echo "✅ remove_alpha_ios OK" || echo "❌ ERREUR: remove_alpha_ios manquant"

echo ""
echo "Si tout est ✅, lancer:"
echo "flutter build ipa --build-number=$BUILD_NUMBER"
```

---

## COMMANDE COMPLÈTE DE BUILD

```bash
# 1. Nettoyage
flutter clean

# 2. Dépendances
flutter pub get

# 3. Icônes
flutter pub run flutter_launcher_icons

# 4. Pods
cd ios && rm -rf Pods Podfile.lock && pod install --repo-update && cd ..

# 5. Build (remplacer X par le numéro demandé)
flutter build ipa --build-number=X

# 6. Ouvrir dans Xcode
open -a Xcode build/ios/archive/Runner.xcarchive
```

---

## ERREURS COURANTES & SOLUTIONS RAPIDES

| Erreur | Solution |
|--------|----------|
| "Invalid bundle. LaunchScreen storyboard file" | Corriger PBXVariantGroup children dans project.pbxproj |
| "Storyboard file X was not found" | Vérifier targetRuntime="iOS.CocoaTouch" dans les .storyboard |
| "No profiles for X were found" | Vérifier DEVELOPMENT_TEAM = T4JXTT5RL2 |
| "Unable to find target RunnerTests" | Supprimer le bloc RunnerTests du Podfile |
| "duplicate build number" | Incrémenter le build number (--build-number=X+1) |
| "App icon must be opaque" | Vérifier remove_alpha_ios: true dans pubspec.yaml |

---

## NOTES IMPORTANTES

1. **Storyboards** : La corruption des références (UUIDs manquants dans PBXVariantGroup) est une erreur récurrente après des reset de projet. Toujours vérifier.

2. **Build Number** : Ne JAMAIS deviner. Toujours demander explicitement à l'utilisateur.

3. **Nom de l'app** : "Giveats Manager" (sans E majuscule dans Eats). Vérifier dans Info.plist (CFBundleDisplayName ET CFBundleName).

4. **Xcode 26** : Nécessite toolsVersion="17150" et targetRuntime="iOS.CocoaTouch" dans les storyboards.

5. **RunnerTests** : Si le projet Flutter n'a pas de tests, supprimer la référence du Podfile.

---

**Dernière mise à jour** : Build 16
**Prochain build suggéré** : 17 (si erreur) ou demander explicitement
