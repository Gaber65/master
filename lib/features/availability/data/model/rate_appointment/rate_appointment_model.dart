import 'package:squeak/features/availability/domain/entities/rate_appointment/rate_appointment_entity.dart';

class RateModel extends RateEntity {
  RateModel(
      {required super.success,
      required super.errors,
      required super.data,
      required super.message,
      required super.statusCode});

  factory RateModel.fromJson(Map<String, dynamic> json) => RateModel(
        success: json["success"],
        errors: json["errors"],
        data: json["data"],
        message: json["message"],
        statusCode: json["statusCode"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "errors": errors,
        "data": data,
        "message": message,
        "statusCode": statusCode,
      };
}
