import 'package:squeak/features/availability/domain/entities/rate_appointment/rate_appointment_entity.dart';
import 'package:squeak/features/availability/domain/repository/rate_appointment/rate_appointment_base_repository.dart';

class RateAppointmentUseCase {
  RateAppointmentBaseRepository rateAppointmentBaseRepository;

  RateAppointmentUseCase(this.rateAppointmentBaseRepository);

  Future<RateEntity> sendRate(String reservationId, int cleanlinessRate,
      int doctorServiceRate, String feedbackComment) {
    return rateAppointmentBaseRepository.sendRate(
        reservationId, cleanlinessRate, doctorServiceRate, feedbackComment);
  }
}
