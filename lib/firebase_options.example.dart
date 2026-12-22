// PLANTILLA. El archivo real `lib/firebase_options.dart` se genera con:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// `firebase_options.dart` y `android/app/google-services.json` están en
// .gitignore para no publicar la configuración del proyecto en el repositorio.
// Si quieres escribirlo a mano, copia este archivo como firebase_options.dart
// y rellena los valores de la consola de Firebase (Configuración del proyecto).

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Plataforma no configurada.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'TU_API_KEY',
    appId: 'TU_APP_ID',
    messagingSenderId: 'TU_SENDER_ID',
    projectId: 'TU_PROJECT_ID',
    storageBucket: 'TU_PROJECT_ID.appspot.com',
  );
}
