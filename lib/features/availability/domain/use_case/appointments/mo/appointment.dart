import 'package:squeak/features/availability/domain/repository/appointment/mo/base_get_appointment_repository.dart';
import 'package:squeak/features/availability/domain/entities/appointments/mo/appointment_entity.dart';

class AppointmentUseCase {
  final BaseAppointmentRepository baseAppointmentRepository;

  AppointmentUseCase(this.baseAppointmentRepository);


  Future<AppointmentEntity> useCaseGetAppointments(){
    return baseAppointmentRepository.BaseGetAppointments();
  }
}
