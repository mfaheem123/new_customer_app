import 'package:customer/abstract/base_config_abstract_class.dart';
import 'package:customer/config_classes/dev_config.dart';
import 'package:customer/config_classes/prod_config.dart';
import 'package:customer/config_classes/stag_config.dart';

/// Select with: flutter run --dart-define=ENVIRONMENT=DEV|STAGING|PROD
class Environment {
  static const String dev = 'DEV';
  static const String staging = 'STAGING';
  static const String prod = 'PROD';

  static final Environment _instance = Environment._();
  factory Environment() => _instance;
  Environment._();

  late BaseConfig config;

  void initConfig(String environment) {
    switch (environment) {
      case prod:
        config = ProdConfig();
        break;
      case staging:
        config = StagingConfig();
        break;
      default:
        config = DevConfig();
    }
  }

  String get baseUrl =>
      '${config.useHttps ? 'https' : 'http'}://${config.apiHost}';
}
