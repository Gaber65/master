import 'package:squeak/features/layout/data/data_source/FCM_send_token/send_FCM_toke_base_data_source.dart';
import 'package:squeak/features/layout/domain/base_repository/FCM_send_token/send_FCM_toke_base_repository.dart';
import 'package:squeak/features/layout/domain/entites/FCM_token/FCM_token_entity.dart';

class SendTokenRepository implements SendTokenBaseRepository {
  SendTokenBaseDataSource sendTokenBaseDataSource;

  SendTokenRepository(this.sendTokenBaseDataSource);

  @override
  Future<FcmTokenEntity> sendToken(String fcbToken) {
    return sendTokenBaseDataSource.sendToken(fcbToken);
  }
}
