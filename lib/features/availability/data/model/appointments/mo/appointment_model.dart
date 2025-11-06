import 'package:squeak/features/availability/domain/entities/appointments/mo/appointment_entity.dart';

class AppointmentModel extends AppointmentEntity {
  AppointmentModel({
    required super.success,
    required super.errors,
    required super.data,
    required super.message,
    required super.statusCode,
  });

  factory AppointmentModel.fromjason(Map<String, dynamic> jason) =>
      AppointmentModel(
        success: jason['success'],
        errors: jason['errors'],
        data: jason['data'] != null
            ? DataMoedl.fromjason(jason['data'])
            : Data(
                pageSize: 0,
                result: [],
                pageNumber: 0,
                totalRecords: 0,
                totalPages: 0,
                firstRecord: 0,
                lastRecord: 0,
                hasPreviousPage: false,
                hasNextPage: false,
              ),
        message: jason['message'],
        statusCode: jason['statusCode'],
      );
}

class DataMoedl extends Data {
  DataMoedl({
    required super.pageSize,
    required super.result,
    required super.pageNumber,
    required super.totalRecords,
    required super.totalPages,
    required super.firstRecord,
    required super.lastRecord,
    required super.hasPreviousPage,
    required super.hasNextPage,
  });

  factory DataMoedl.fromjason(Map<String, dynamic> json) {
    return DataMoedl(
      pageSize: json['totalRecords'],
      result: List<MoAppointments>.from(
          json['result'].map((x) => AppointmentsModel.fromjason(x))),
      pageNumber: json["pageNumber"],
      totalRecords: json["totalRecords"],
      totalPages: json["totalPages"],
      firstRecord: json["firstRecord"],
      lastRecord: json["lastRecord"],
      hasPreviousPage: json["hasPreviousPage"],
      hasNextPage: json["hasNextPage"],
    );
  }
}

class AppointmentsModel extends MoAppointments {
  AppointmentsModel({
    required super.clinicPhone,
    required super.clinicLocation,
    required super.clinicLogo,
    required super.clinicCode,
    required super.clinicId,
    required super.clinicName,
    required super.id,
    required super.date,
    required super.time,
    required super.doctorUserId,
    required super.statues,
    required super.clientId,
    required super.petId,
    required super.source,
    required super.client,
    required super.pet,
    required super.doctorUser,
  });

  factory AppointmentsModel.fromjason(Map<String, dynamic> jason) =>
      AppointmentsModel(
        clinicPhone: jason["clinicPhone"],
        clinicLocation: jason["clinicLocation"],
        clinicLogo: jason["clinicLogo"] ?? 'logo',
        clinicCode: jason["clinicCode"],
        clinicId: jason["clinicId"],
        clinicName: jason["clinicName"],
        id: jason['id' ?? 'none'],
        date: jason['date'].toString().substring(0, 10) ?? 'Date',
        time: jason['time'] ?? 'Time',
        doctorUserId: jason['doctorUserId'] ?? 'doctorUserId',
        statues: jason['statues'],
        clientId: jason['clientId'] ?? 'clientId',
        petId: jason['petId'] ?? 'petId',
        source: jason['source'] ?? 0,
        client: ClientModel.fromjason(jason['client']),
        pet: PetModel.fromjason(jason['pet']),
        doctorUser: 'Doctor Name',
      );
}

class ClientModel extends Client {
  ClientModel({
    required super.name,
    required super.phone,
    required super.gender,
  });

  factory ClientModel.fromjason(Map<String, dynamic> jason) => ClientModel(
        name: jason['name'] ?? ' Client Name',
        phone: jason['phone'] ?? 'none',
        gender: jason['gender'] ?? 'none',
      );
}

class PetModel extends Pet {
  PetModel({
    required super.petName,
    required super.gender,
  });
  factory PetModel.fromjason(Map<String, dynamic> jason) => PetModel(
        petName: jason['name'] ?? 'Pet Name',
        gender: jason['gender'] ?? 'gender',
      );
}
