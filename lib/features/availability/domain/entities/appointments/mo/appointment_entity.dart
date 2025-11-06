import 'package:equatable/equatable.dart';

class AppointmentEntity extends Equatable {
  final bool success;
  final Map errors;
  final Data data;
  final String message;
  final int statusCode;

  AppointmentEntity({
    required this.success,
    required this.errors,
    required this.data,
    required this.message,
    required this.statusCode,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [
        success,
        errors,
        data,
        message,
        statusCode,
      ];
}

class Data extends Equatable {
  final int pageSize;
  final List<MoAppointments> result;
  final int pageNumber;
  final int totalRecords;
  final int totalPages;
  final int firstRecord;
  final int lastRecord;
  final bool hasPreviousPage;
  final bool hasNextPage;

  Data({
    required this.pageSize,
    required this.result,
    required this.pageNumber,
    required this.totalRecords,
    required this.totalPages,
    required this.firstRecord,
    required this.lastRecord,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [pageSize, result];
}

class MoAppointments {
  final String clinicPhone;
  final String clinicLocation;
  final String clinicLogo;
  final String clinicCode;
  final String clinicId;
  final String clinicName;
  final String id;
  final String date;
  final String time;
  final String doctorUserId;
  final int statues;
  final String clientId;
  final String petId;
  final int source;
  final Client? client;
  final Pet pet;
  final String? doctorUser;

  MoAppointments({
    required this.clinicPhone,
    required this.clinicLocation,
    required this.clinicLogo,
    required this.clinicCode,
    required this.clinicId,
    required this.clinicName,
    required this.id,
    required this.date,
    required this.time,
    required this.doctorUserId,
    required this.statues,
    required this.clientId,
    required this.petId,
    required this.source,
    required this.client,
    required this.pet,
    required this.doctorUser,
  });
}

class Client {
  final String name;
  final String phone;
  final int gender;

  Client({
    required this.name,
    required this.phone,
    required this.gender,
  });
}

class Pet {
  final String petName;
  final int gender;

  Pet({
    required this.petName,
    required this.gender,
  });
}
