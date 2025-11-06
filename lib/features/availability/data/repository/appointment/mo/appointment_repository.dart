import 'package:squeak/features/availability/data/data_source/appointment/base_appointment_remote_data_source.dart';
import 'package:squeak/features/availability/domain/repository/appointment/mo/base_get_appointment_repository.dart';
import 'package:squeak/features/availability/domain/entities/appointments/mo/appointment_entity.dart';

class AppointmentRopository implements BaseAppointmentRepository {
  final BaseAppointmentRemoteDataSource baseAppointmentRemoteDataSource;
  AppointmentRopository(this.baseAppointmentRemoteDataSource);

  @override
  Future<AppointmentEntity> BaseGetAppointments() {
    return baseAppointmentRemoteDataSource.baseRemoteGetAppointments();
  }

}
