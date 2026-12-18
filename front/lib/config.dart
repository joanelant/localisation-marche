import 'package:flutter/foundation.dart';

/// Adresse de l'API par défaut.
///
/// - `--dart-define=API_URL=http://192.168.1.20:3000` pour un téléphone réel ;
/// - sinon 10.0.2.2 sur l'émulateur Android (= « localhost » du PC), localhost ailleurs.
/// Elle se change aussi dans l'écran Paramètres de l'application.
String defaultApiUrl() {
  const fromEnv = String.fromEnvironment('API_URL');
  if (fromEnv.isNotEmpty) return fromEnv;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}

/// Désactivé dans les tests pour ne pas télécharger de tuiles de carte.
bool mapTilesEnabled = true;
