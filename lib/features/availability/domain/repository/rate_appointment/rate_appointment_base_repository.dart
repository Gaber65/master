import 'package:squeak/features/availability/domain/entities/rate_appointment/rate_appointment_entity.dart';

abstract class RateAppointmentBaseRepository{

  Future<RateEntity> sendRate(String reservationId, int cleanlinessRate,
      int doctorServiceRate, String feedbackComment);
}