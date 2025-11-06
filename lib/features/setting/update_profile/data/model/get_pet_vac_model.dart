import '../../domain/entities/vac_pet_entities.dart';

class PetVacModel extends PetVacEntities {
  const PetVacModel({
    required super.success,
    required super.errors,
    required super.data,
    required super.message,
    required super.statusCode,
  });

  factory PetVacModel.fromJson(Map<String, dynamic> json) {
    return PetVacModel(
      success: json['success'],
      errors: Map<String, List<dynamic>>.from(json['errors']),
      data: List<PetVacDataModel>.from(
        json['data'].map(
          (x) {
            return PetVacDataModel.fromJson(x);
          },
        ),
      ),
      message: json['message'],
      statusCode: json['statusCode'],
    );
  }
}

class PetVacDataModel extends PetVacEntitiesData {
  const PetVacDataModel({
    required super.vaccinationId,
    required super.status,
    required super.comment,
    required super.vacDate,
    required super.petId,
    required super.vaccination,
  });

  factory PetVacDataModel.fromJson(Map<String, dynamic> json) {
    return PetVacDataModel(
      vaccinationId: json['id'],
      status: json['status'],
      comment: json['comment'],
      vacDate: json['vacDate'],
      petId: json['petId'],
      vaccination: VaccinationModel.fromJson(json['vaccination']),
    );
  }
}

class VaccinationModel extends Vaccination {
  const VaccinationModel({
    required super.vaccinationName,
    required super.id,
  });

  factory VaccinationModel.fromJson(Map<String, dynamic> json) {
    return VaccinationModel(
      vaccinationName: json['vaccinationName'],
      id: json['id'],
    );
  }
}
