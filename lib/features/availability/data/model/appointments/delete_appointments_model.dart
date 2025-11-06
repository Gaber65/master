import '../../../domain/entities/Appointments/delete_Appointments_entities.dart';

class DeleteAppointmentsModel extends DeleteAppointmentsEntities {
 const DeleteAppointmentsModel({
    required super.success,
    required super.errors,
    required super.data,
    required super.message,
    required super.statusCode,
  });

  factory DeleteAppointmentsModel.fromJson(Map<String, dynamic> json) {
    return DeleteAppointmentsModel(
        success: json["success"],
        errors: json["errors"],
        data: json["data"],
        message: json["message"],
        statusCode:json['statusCode'],

        // statusCode: json["statusCode"]
    );
  }
}
