import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/features/layout/data/models/app_version_model.dart';

abstract class BaseAppVersionRemoteDataSource {
  Future<AppVersionModel> BasgetVersionRemoteDataSource();
}

class AppVersionRemoteDataSource implements BaseAppVersionRemoteDataSource{
  @override
  Future<AppVersionModel> BasgetVersionRemoteDataSource() async{
    final response = await DioFinalHelper.getData(method: '${version}/ApplicationVersion/1');
    print(response);
    return AppVersionModel.fromJson(response.data);
  }
}