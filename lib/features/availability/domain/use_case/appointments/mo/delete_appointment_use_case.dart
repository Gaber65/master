import 'package:squeak/features/availability/domain/entities/appointments/mo/mo_delete_appointment_entity.dart';
import 'package:squeak/features/availability/domain/repository/appointment/mo/base_delete_appointment.dart';

class DeleteAppointmentUseCase{
  final BaseDeleteAppointmentRepository baseDeleteAppointmentRepository;
  DeleteAppointmentUseCase(this.baseDeleteAppointmentRepository);

  Future<MoDeleteAppointmentsEntity> deleteApointment(String id)async{
    return await baseDeleteAppointmentRepository.deleteAvailabilities(id);
  }

}