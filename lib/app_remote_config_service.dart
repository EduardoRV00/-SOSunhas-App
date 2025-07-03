import 'package:firebase_remote_config/firebase_remote_config.dart';

class AppRemoteConfigService {
  static final _instance = FirebaseRemoteConfig.instance;

  static String get n8nUrlInfo => _instance.getString('n8nUrlInfo');
  static String get n8nUrlCampusia => _instance.getString('n8nUrlCampusia');
  static String get emergencyTriggerUrl => _instance.getString('emergencyTriggerUrl');
  static String get n8nLimpaUrl => _instance.getString('n8nLimpaUrl');
}
