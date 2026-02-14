# GiveEats Manager - Guide de Build Rapide (15 min)

## Pré-requis
- Flutter SDK 3.x (Dart 3.10+)
- Xcode 15+ (pour iOS)
- Android Studio / Android SDK (pour Android)
- Compte Apple Developer (pour iOS release)
- Compte Google Play Console (pour Android release)

---

## 1. Cloner et préparer (2 min)

```bash
git clone <repo-url> giveats-manager
cd giveats-manager
flutter pub get
```

## 2. Vérifier l'environnement (1 min)

Le fichier `lib/config/env.dart` est déjà configuré en **production** :
- API : `https://admin.giveats.fr/api`
- Mercure : `https://admin.giveats.fr/.well-known/mercure`

Pour utiliser l'environnement de démo, modifier `_current` en `Environment.development` dans `lib/config/env.dart`.

## 3. Build Android APK (5 min)

### APK de debug (test rapide)
```bash
flutter build apk --debug
```
Fichier : `build/app/outputs/flutter-apk/app-debug.apk`

### APK de release (production)
```bash
flutter build apk --release --no-tree-shake-icons
```
Fichier : `build/app/outputs/flutter-apk/app-release.apk`

### App Bundle pour Google Play
```bash
flutter build appbundle --release --no-tree-shake-icons
```
Fichier : `build/app/outputs/bundle/release/app-release.aab`

### Signing (pour Play Store)
1. Créer un keystore :
```bash
keytool -genkey -v -keystore ~/giveats-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias giveats
```
2. Créer `android/key.properties` :
```properties
storePassword=<mot_de_passe>
keyPassword=<mot_de_passe>
keyAlias=giveats
storeFile=/chemin/vers/giveats-upload.jks
```
3. Modifier `android/app/build.gradle` - remplacer `signingConfigs.debug` par la config de signing :
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            // ...
        }
    }
}
```

## 4. Build iOS (5 min)

### Préparer
```bash
cd ios && pod install && cd ..
```

### Build archive
```bash
flutter build ipa --release --no-tree-shake-icons
```
Fichier : `build/ios/ipa/giveats_takeats.ipa`

### Via Xcode (recommandé)
1. Ouvrir `ios/Runner.xcworkspace` dans Xcode
2. Sélectionner le scheme "Runner"
3. Product > Archive
4. Distribute App > App Store Connect

### Configuration iOS déjà en place :
- Bundle ID : `com.giveats.manager`
- Nom affiché : "GiveEats Manager"
- iOS minimum : 12.0
- Permissions : Caméra, Photos, Microphone (descriptions en français)
- Orientations : Portrait + Landscape (iPhone et iPad)
- Icônes : Toutes les tailles générées

## 5. Build Web (2 min)

```bash
flutter build web --release --no-tree-shake-icons
```
Fichier : `build/web/` (déployer ce dossier sur votre serveur)

---

## Identifiants de l'app

| Plateforme | Identifiant |
|-----------|------------|
| Android   | `com.giveats.app` |
| iOS       | `com.giveats.manager` |
| Version   | `1.0.0+1` |

## Configuration déjà en place

- **Android** : minSdk 21, targetSdk 36, ProGuard activé, MultiDex activé
- **iOS** : iOS 12.0+, toutes orientations iPad/iPhone
- **Permissions Android** : Internet, Vibration, Caméra, Notifications, Storage
- **Permissions iOS** : Caméra, Photos, Microphone
- **Icônes** : Générées pour toutes les résolutions Android et iOS
- **ProGuard** : Règles pour Flutter, Dio, SecureStorage, GoogleFonts, ExoPlayer
- **Obfuscation Android** : minifyEnabled + shrinkResources activés en release

## Dépannage rapide

| Problème | Solution |
|----------|----------|
| Erreur CocoaPods | `cd ios && pod deintegrate && pod install` |
| Erreur Gradle | `cd android && ./gradlew clean` |
| Icônes manquantes | `flutter build` avec `--no-tree-shake-icons` |
| Erreur de signing iOS | Vérifier le Team ID dans Xcode > Signing & Capabilities |
| Erreur minSdk | Vérifier que minSdk est bien 21 dans `android/app/build.gradle` |
