import 'package:squeak/features/layout/domain/base_repository/FCM_send_token/send_FCM_toke_base_repository.dart';
import 'package:squeak/features/layout/domain/entites/FCM_token/FCM_token_entity.dart';

class SendTokenUseCase {
  SendTokenBaseRepository sendTokenBaseRepository;

  SendTokenUseCase(this.sendTokenBaseRepository);

  Future<FcmTokenEntity> sendToken(String fcbToken) {
    return sendTokenBaseRepository.sendToken(fcbToken);
  }
}
