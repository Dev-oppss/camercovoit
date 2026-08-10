# covoit

`covoit` est une application Flutter de covoiturage mobile, conçue pour les conducteurs et les passagers.

## Fonctionnalités

- Authentification Supabase : email/OTP et Google Sign-In
- Rôles conducteur/passager
- Publication et recherche d’offres de trajet
- Géocodage d’adresses et recherche par position
- Chat intégré entre passagers et conducteurs
- Suivi de trajet pour les courses en cours
- Profils utilisateur et gestion des préférences

## Prérequis

- Flutter installé : https://flutter.dev/docs/get-started/install
- Android Studio ou Xcode pour mobiles
- Un projet Supabase actif

## Installation locale

1. Clonez le dépôt :

```bash
git clone https://github.com/Dev-oppss/camercovoit.git
cd covoit
```

2. Installez les dépendances :

```bash
flutter pub get
```

3. Configurez Supabase dans `lib/globals/app_constants.dart` :

- `supabaseUrl`
- `supabaseAnonKey`
- `supabaseRedirectUrl` doit rester `io.supabase.flutter://login-callback/`

4. Lancez l’application :

```bash
flutter run
```

## Configuration Supabase

### 1. Créez un projet Supabase

- Ouvrez supabase.com
- Créez un nouveau projet
- Notez l’URL du projet et la clé publique (anon key)

### 2. Activez l’authentification

- Dans Supabase Studio, allez dans `Authentication > Providers`
- Activez `Google`
- Ajoutez l’URL de redirection mobile :

```text
io.supabase.flutter://login-callback/
```

- Si vous utilisez Google OAuth, ajoutez les identifiants client dans Google Cloud Console :
  - Créez un écran de consentement OAuth
  - Créez des identifiants OAuth 2.0
  - Copiez l’ID client et le secret dans Supabase

### 3. Configurez les URL personnalisées

- Ajoutez `io.supabase.flutter://login-callback/` dans `Authentication > Settings > Redirect URLs`

### 4. Créez les tables nécessaires

Le projet utilise notamment les tables suivantes :

- `profiles`
- `trajets`
- `demandes`
- `paiements`
- `messages`
- `notifications`
- `vehicules`

> La structure exacte de ces tables doit correspondre aux champs attendus par le code du projet.

## Configuration mobile

### Android

Le fichier `android/app/src/main/AndroidManifest.xml` contient l’intent filter nécessaire pour gérer le callback de redirection Supabase.

### iOS

Le fichier `ios/Runner/Info.plist` contient le schéma d’URL `io.supabase.flutter` nécessaire pour le callback mobile.

## Architectures principales

- `lib/pages/` contient les écrans utilisateur
- `lib/models/` contient les modèles de données de l’application
- `lib/integrations/supabase_service.dart` contient la logique d’accès Supabase et le géocodage
- `lib/globals/app_state.dart` contient l’état global de l’application

## Conseils de développement

- Utilisez une branche dédiée pour chaque amélioration
- Vérifiez les variables Supabase avant d’exécuter l’application
- Testez l’authentification Google et l’OTP sur un appareil mobile réel

## Git

- Le dépôt ignore déjà les fichiers générés Flutter et les données locales
- Vérifiez `git status` avant de committer

## Ressources

- Flutter : https://flutter.dev/docs
- Supabase : https://supabase.com/docs
- Flutter Map : https://docs.fluttermap.dev

