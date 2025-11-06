import 'package:squeak/features/layout/data/models/post_notification_model.dart';
import 'package:squeak/features/layout/domain/base_repository/base_clinic_repo.dart';
import 'package:squeak/features/layout/domain/entites/post/notification_post_entity.dart';

 class PostNotificationUseCase{

  BaseClinicRepo  baseClinicRepo;

  PostNotificationUseCase(this.baseClinicRepo);

  Future<List<NotificationPostEntity>> getPostNotificationUseCase()async{
   return   baseClinicRepo.getPostNotificationBaseRepository();
  }
}