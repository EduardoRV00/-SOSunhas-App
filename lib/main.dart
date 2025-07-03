import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

import 'core/di/injection.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await setupRemoteConfig();
  configureDependencies();
  runApp(const MyApp());
}

Future<void> setupRemoteConfig() async {
  final remoteConfig = FirebaseRemoteConfig.instance;
  await remoteConfig.fetchAndActivate();

  // Checagem de parâmetros
  final params = {
    'n8nUrlInfo': remoteConfig.getString('n8nUrlInfo'),
    'n8nUrlCampusia': remoteConfig.getString('n8nUrlCampusia'),
    'emergencyTriggerUrl': remoteConfig.getString('emergencyTriggerUrl'),
  };
  params.forEach((key, value) {
    if (value.isEmpty) {
      debugPrint('⚠️ Parâmetro $key NÃO definido no Remote Config!');
    } else {
      debugPrint('✅ $key carregado: $value');
    }
  });
}

