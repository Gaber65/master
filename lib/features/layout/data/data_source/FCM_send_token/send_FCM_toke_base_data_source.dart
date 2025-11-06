import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/features/layout/data/models/FCM_token/FCM_token_model.dart';
import 'package:squeak/features/layout/domain/entites/FCM_token/FCM_token_entity.dart';

abstract class SendTokenBaseDataSource {
  Future<FcmTokenModel> sendToken(String fcbToken);
}

class SendTokenDataSource implements SendTokenBaseDataSource {
  @override
  Future<FcmTokenModel> sendToken(String fcbToken) async{
    var result = await DioFinalHelper.postData(
        method: '$version$sendtoken', data: {"fbToken": fcbToken});

    return  FcmTokenModel.fromJson(result.data);
  }
}
