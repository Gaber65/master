import 'package:squeak/features/availability/data/data_source/rate_appointment/rate_appointment_base_remote_data_source.dart';
import 'package:squeak/features/availability/domain/entities/rate_appointment/rate_appointment_entity.dart';
import 'package:squeak/features/availability/domain/repository/rate_appointment/rate_appointment_base_repository.dart';

class RateAppointmentRepository implements RateAppointmentBaseRepository {
  RateAppointmentBaseRemoteDataSource rateAppointmentBaseRemoteDataSource;

  RateAppointmentRepository(this.rateAppointmentBaseRemoteDataSource);

  @override
  Future<RateEntity> sendRate(String reservationId, int cleanlinessRate,
      int doctorServiceRate, String feedbackComment) {
    return rateAppointmentBaseRemoteDataSource.sendRate(reservationId, cleanlinessRate, doctorServiceRate, feedbackComment);
  }
}
