
import 'package:squeak/features/availability/data/data_source/appointment/base_delete_appointment_remote_data_source.dart';
import 'package:squeak/features/availability/domain/entities/appointments/delete_appointments_entities.dart';
import 'package:squeak/features/availability/domain/entities/appointments/mo/mo_delete_appointment_entity.dart';
import 'package:squeak/features/availability/domain/repository/appointment/mo/base_delete_appointment.dart';

class DeleteAppointmentRepository implements BaseDeleteAppointmentRepository{
  final BaseDeleteAppointmentRemoteDataSource baseDeleteAppointmentRemoteDataSource;

  DeleteAppointmentRepository(this.baseDeleteAppointmentRemoteDataSource);

  @override
  Future<MoDeleteAppointmentsEntity> deleteAvailabilities(String id) async{
       return await baseDeleteAppointmentRemoteDataSource.deleteAppointment(id);

  }

}



