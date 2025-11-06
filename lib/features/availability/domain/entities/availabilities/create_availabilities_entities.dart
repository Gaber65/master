import 'package:equatable/equatable.dart';

class CreateAvailabilitiesEntities extends Equatable {
  final Availabilities? availabilitiesDate;
  final Map<String, List<dynamic>>  errors;
  final bool success;

  const CreateAvailabilitiesEntities({
    required this.availabilitiesDate,
    required this.errors,
    required this.success,
  });

  @override
  List<Object?> get props => [
        availabilitiesDate,
      ];
}

class Availabilities extends Equatable {
  const Availabilities({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.note,
    required this.isActive,
    required this.endTime,
    required this.clinicId,
  });

  final String id;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String? clinicId;
  final String note;
  final bool isActive;

  @override
  List<Object?> get props => [
        id,
        dayOfWeek,
        startTime,
        note,
        endTime,
        isActive,
        clinicId,
      ];
}
