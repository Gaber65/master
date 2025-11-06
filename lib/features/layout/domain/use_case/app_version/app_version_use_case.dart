import 'package:equatable/equatable.dart';
import 'package:squeak/features/layout/domain/base_repository/base_app_version_repository.dart';
import 'package:squeak/features/layout/domain/entites/app_version/app_version.dart';

class AppVersionUseCase  {
  final BaseAppVersionRepository baseAppVersionRepository;

  AppVersionUseCase(this.baseAppVersionRepository);
  Future<AppVersion> getAppVersionUseCase(){
    return baseAppVersionRepository.BaseGetAppVersion();

  }
}


