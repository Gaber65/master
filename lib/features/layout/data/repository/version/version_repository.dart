import 'package:squeak/features/layout/data/data_source/version/base_version_remote_data_source.dart';
import 'package:squeak/features/layout/domain/base_repository/version/base_version_repository.dart';
import 'package:squeak/features/layout/domain/entites/version/version_entity.dart';

class VersionRepository implements BaseVersionRepository {
  final BaseVersionRemoteDataSource baseVersionRemoteDataSource;

  VersionRepository(this.baseVersionRemoteDataSource);

  @override
  Future<VersionEntity> getVersion(int platform) async {
    return await baseVersionRemoteDataSource.getVersion(platform);
  }
}
