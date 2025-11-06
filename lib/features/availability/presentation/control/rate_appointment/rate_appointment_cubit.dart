import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:squeak/features/availability/data/data_source/rate_appointment/rate_appointment_base_remote_data_source.dart';
import 'package:squeak/features/availability/data/repository/rate_appointment/rate_appointment_repository.dart';
import 'package:squeak/features/availability/domain/repository/rate_appointment/rate_appointment_base_repository.dart';

import '../../../domain/use_case/rate_appointment/rate_appointment_use_case.dart';

part 'rate_appointment_state.dart';

class RateAppointmentCubit extends Cubit<RateAppointmentState> {
  RateAppointmentCubit() : super(RateAppointmentInitial());

  void createReview(String reservationId, int cleanlinessRate,
      int doctorServiceRate, String feedbackComment) {
    RateAppointmentBaseRemoteDataSource rateAppointmentBaseRemoteDataSource =
        RateAppointmentRemoteDataSource();
    RateAppointmentBaseRepository rateAppointmentBaseRepository =
        RateAppointmentRepository(rateAppointmentBaseRemoteDataSource);
    var res = RateAppointmentUseCase(rateAppointmentBaseRepository).sendRate(
        reservationId, cleanlinessRate, doctorServiceRate, feedbackComment);
  }
}
