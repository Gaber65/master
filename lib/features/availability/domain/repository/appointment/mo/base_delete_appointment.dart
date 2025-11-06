import 'package:squeak/features/availability/domain/entities/appointments/mo/mo_delete_appointment_entity.dart';




abstract class BaseDeleteAppointmentRepository {
  Future<MoDeleteAppointmentsEntity> deleteAvailabilities(String id);
}