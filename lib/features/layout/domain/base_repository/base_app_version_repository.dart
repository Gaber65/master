import 'package:squeak/features/layout/domain/entites/app_version/app_version.dart';

abstract class BaseAppVersionRepository{
  Future<AppVersion> BaseGetAppVersion();
}