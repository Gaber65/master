import 'package:squeak/features/layout/domain/base_repository/version/base_version_repository.dart';
import 'package:squeak/features/layout/domain/entites/version/version_entity.dart';

class VersionUseCase {
  final BaseVersionRepository baseVersionRepository;

  VersionUseCase(this.baseVersionRepository);

  Future<VersionEntity> excuteVersion(int platform) async{
    return await baseVersionRepository.getVersion(platform);
  }
}
