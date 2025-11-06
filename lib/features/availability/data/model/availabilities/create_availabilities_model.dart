import '../../../domain/entities/availabilities/create_availabilities_entities.dart';

class CreateAvailabilitiesModel extends CreateAvailabilitiesEntities {
  const CreateAvailabilitiesModel({
    required super.availabilitiesDate,
    required super.errors,
    required super.success
  });
  factory CreateAvailabilitiesModel.fromJson(Map<String, dynamic> json) {
    return CreateAvailabilitiesModel(
      availabilitiesDate: json['data'] == null ? null : AvailabilitiesModel.fromJson(json['data']),
      errors: Map<String, List<dynamic>>.from(json['errors']),
      success: json['success']
    );
  }
}

class AvailabilitiesModel extends Availabilities {
  const AvailabilitiesModel({
    required super.id,
    required super.dayOfWeek,
    required super.startTime,
    required super.isActive,
    required super.note,
    required super.endTime,
    required super.clinicId,
  });
  factory AvailabilitiesModel.fromJson(Map<String, dynamic> json) {
    return AvailabilitiesModel(
      id: json['id'],
      dayOfWeek: json['dayOfWeek'],
      startTime: json['startTime'],
      note: json['note'],
      isActive: json['isActive'],
      endTime: json['endTime'],
      clinicId: json['clinicId'],
    );
  }
}
