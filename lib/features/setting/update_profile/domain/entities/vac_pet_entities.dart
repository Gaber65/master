import 'package:equatable/equatable.dart';

class PetVacEntities extends Equatable {
  final bool success;
  final Map<String, List<dynamic>> errors;
  final List<PetVacEntitiesData> data;
  final String message;
  final int statusCode;

  const PetVacEntities({
    required this.success,
    required this.errors,
    required this.data,
    required this.message,
    required this.statusCode,
  });

  @override
  List<Object?> get props => [
        success,
        errors,
        data,
        message,
        statusCode,
      ];
}

class PetVacEntitiesData extends Equatable {
  final String vaccinationId;
  final bool status;
  final String comment;
  final String vacDate;
  final String petId;
  final Vaccination vaccination;

  const PetVacEntitiesData({
    required this.vaccinationId,
    required this.status,
    required this.comment,
    required this.vacDate,
    required this.petId,
    required this.vaccination,
  });

  @override
  List<Object?> get props => [
        vaccinationId,
        status,
        comment,
        vacDate,
        petId,
        vaccination,
      ];
}

class Vaccination extends Equatable {
  final String vaccinationName;
  final String id;

  const Vaccination({
    required this.vaccinationName,
    required this.id,
  });

  @override
  List<Object?> get props => [
        vaccinationName,
        id,
      ];
}
