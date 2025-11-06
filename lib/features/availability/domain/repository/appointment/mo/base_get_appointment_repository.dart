import 'package:squeak/features/availability/domain/entities/appointments/mo/appointment_entity.dart';

abstract class BaseAppointmentRepository{

  Future<AppointmentEntity> BaseGetAppointments();
}