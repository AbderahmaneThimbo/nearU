# NearU

NearU est une application Flutter de chat entre utilisateurs à proximité (temps réel) avec Firebase, Google Maps et géolocalisation.

## Prérequis
- Flutter 3.24+
- Compte Firebase (Firestore, Auth, Storage, Cloud Messaging activés)
- Clés API Google Maps (Android/iOS)

## Installation
1. Installer les dépendances:
```bash
flutter pub get
```

2. Configurer Firebase (toutes les plateformes nécessaires):
```bash
flutterfire configure
```
Cela génère/écrase `lib/firebase_options.dart`.

3. Activer les providers Firebase:
- Authentication: Email/Password + Google
- Firestore: Mode production, index si nécessaire
- Storage: Règles sécurisées
- Cloud Messaging: activer et télécharger `google-services.json`/`GoogleService-Info.plist`

4. Clés Google Maps:
- Android: `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_ANDROID_MAPS_API_KEY"/>
```
- iOS: `ios/Runner/AppDelegate.swift` ou `AppDelegate.m` / `Info.plist` selon config
```xml
<key>GMSApiKey</key>
<string>YOUR_IOS_MAPS_API_KEY</string>
```

5. Lancer l'app:
```bash
flutter run
```

## Structure
- `lib/screens/` pages (login, map, chats, chat, profile)
- `lib/models/` modèles (UserModel, MessageModel, LocationModel)
- `lib/services/` services Firebase (auth, user, chat, location)
- `lib/widgets/` composants UI (ChatBubble, MessageInput, UserCard)

## À faire (prochaines étapes)
- Lier `ProfileScreen` à Firestore (`UserService`)
- Afficher les utilisateurs visibles sur la carte (requête Firestore) et ouvrir `ChatScreen`
- Intégrer `ChatService` dans `ChatScreen` (flux de messages + envoi)
- FCM: récupérer token, enregistrer dans profil, notifications sur nouveau message
- Mode privé: masquer l'utilisateur et arrêter la mise à jour de position

## Sécurité
- Mettre en place des règles Firestore/Storage adaptées (lecture/écriture limitées à l'utilisateur et aux chats concernés)
