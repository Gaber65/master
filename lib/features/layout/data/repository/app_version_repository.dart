import 'package:squeak/features/layout/data/data_source/base_app_version_remote_data_source.dart';
import 'package:squeak/features/layout/domain/base_repository/base_app_version_repository.dart';
import 'package:squeak/features/layout/domain/entites/app_version/app_version.dart';

class AppVersionRepository implements BaseAppVersionRepository{
  final BaseAppVersionRemoteDataSource baseAppVersionRemoteDataSource;

  AppVersionRepository(this.baseAppVersionRemoteDataSource);

  @override
  Future<AppVersion> BaseGetAppVersion() {

    return baseAppVersionRemoteDataSource.BasgetVersionRemoteDataSource();
  }

}