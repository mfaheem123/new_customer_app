import 'package:customer/abstract/base_config_abstract_class.dart';

class StagingConfig implements BaseConfig {
  @override
  String get apiHost => '158.220.92.206:5000/api/';
  @override
  String get appName => 'Customer App (Staging)';
  @override
  bool get useHttps => false;
}
