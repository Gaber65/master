import 'package:squeak/features/layout/domain/entites/FCM_token/FCM_token_entity.dart';

abstract class SendTokenBaseRepository {
  Future<FcmTokenEntity> sendToken(String fcbToken);
}
