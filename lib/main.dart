import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') {
      rethrow;
    }
  }

  // Activation de App Check — important de le faire avant d'utiliser Auth / Firestore
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug, // en mode développement
    appleProvider: AppleProvider.debug, // pour iOS / macOS en mode dev
    // si tu fais du web : webRecaptchaSiteKey: 'TA_CLE_RECAPTCHA_V3'
  );

  await NotificationService().initialize();

  runApp(const NearUApp());
}
