import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/features/availability/data/model/rate_appointment/rate_appointment_model.dart';
import 'package:squeak/features/availability/domain/entities/rate_appointment/rate_appointment_entity.dart';
import 'package:squeak/features/availability/domain/repository/rate_appointment/rate_appointment_base_repository.dart';

abstract class RateAppointmentBaseRemoteDataSource {
  @override
  Future<RateModel> sendRate(String reservationId, int cleanlinessRate,
      int doctorServiceRate, String feedbackComment);
}

class RateAppointmentRemoteDataSource
    implements RateAppointmentBaseRemoteDataSource {
  @override
  Future<RateModel> sendRate(String reservationId, int cleanlinessRate,
      int doctorServiceRate, String feedbackComment)async {
    var result =
        await DioFinalHelper.postData(method: '$version$rateAppointment', data: {
      "reservationId": reservationId,
      "cleanlinessRate": cleanlinessRate,
      "doctorServiceRate": doctorServiceRate,
      "feedbackComment": feedbackComment
    });
    print(result.data);

    return  RateModel.fromJson(result.data);
  }
}
