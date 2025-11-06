import 'package:squeak/features/layout/domain/entites/FCM_token/FCM_token_entity.dart';

class FcmTokenModel extends FcmTokenEntity {
  FcmTokenModel(
      {required super.success,
      required super.errors,
      required super.data,
      required super.message,
      required super.statusCode});

  factory FcmTokenModel.fromJson(Map<String, dynamic> json) => FcmTokenModel(
        success: json["success"],
        errors: ErrorsModel.fromJson(json["errors"]),
        data: json["data"],
        message: json["message"],
        statusCode: json["statusCode"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "errors": ErrorsModel().toJson(),
        "data": data,
        "message": message,
        "statusCode": statusCode,
      };
}

class ErrorsModel extends ErrorsEntity {
  ErrorsModel();

  factory ErrorsModel.fromJson(Map<String, dynamic> json) => ErrorsModel();

  Map<String, dynamic> toJson() => {};
}
