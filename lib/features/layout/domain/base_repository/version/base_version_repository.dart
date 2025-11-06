import 'package:squeak/features/layout/domain/entites/version/version_entity.dart';

abstract class BaseVersionRepository{

  Future<VersionEntity> getVersion(int platform);
}