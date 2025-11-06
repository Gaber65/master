import 'package:squeak/features/availability/domain/entities/appointments/mo/mo_delete_appointment_entity.dart';

class MoDeleteAppointmentsModel extends MoDeleteAppointmentsEntity {
  MoDeleteAppointmentsModel({
    required super.success,
    required super.errors,
    required super.data,
    required super.message,
    required super.statusCode,
  });

  factory MoDeleteAppointmentsModel.fromJson(Map<String, dynamic> json) {
    return MoDeleteAppointmentsModel(
        success: json["success"],
        errors: json["errors"],
        data: json["data"],
        message: json["message"],
        statusCode: json["statusCode"]
    );
  }
}