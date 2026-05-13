import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static String get nodeMcuIp => dotenv.env['NODEMCU_IP'] ?? '';
  static String get nodeMcuDataUrl => 'http://$nodeMcuIp/data';

  static String get hfReconstructEndpoint =>
      dotenv.env['HF_RECONSTRUCT_ENDPOINT'] ?? '';

  static String get tursoUrl => dotenv.env['TURSO_DATABASE_URL'] ?? '';
  static String get tursoToken => dotenv.env['TURSO_AUTH_TOKEN'] ?? '';
  static String get defaultDeviceId =>
      dotenv.env['DEFAULT_DEVICE_ID'] ?? 'home-01';

  static String get demoWsUrl =>
      dotenv.env['DEMO_WS_URL'] ?? 'ws://localhost:8765';

  static bool get isNodeMcuConfigured => nodeMcuIp.isNotEmpty;
  static bool get isHfConfigured => hfReconstructEndpoint.isNotEmpty;
  static bool get isTursoConfigured =>
      tursoUrl.isNotEmpty && tursoToken.isNotEmpty;
  static bool get isDemoWsConfigured => demoWsUrl.isNotEmpty;
}
