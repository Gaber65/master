import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/features/availability/data/model/appointments/delete_appointments_model.dart';

import '../../model/appointments/mo_delete_appointment_model.dart';



abstract class BaseDeleteAppointmentRemoteDataSource {
  Future<MoDeleteAppointmentsModel> deleteAppointment(String appointmentId);
}

class DeleteAppointmentRemoteDataSource
    implements BaseDeleteAppointmentRemoteDataSource {
  @override
  Future<MoDeleteAppointmentsModel> deleteAppointment(
      String appointmentId) async {
    try {
      final respons = await DioFinalHelper.postData(
        method: '$version$deleteAppointmentsEndPoint',
        data: {"reservationId": appointmentId},
      );
      return MoDeleteAppointmentsModel.fromJson(respons.data);
    } catch (e) {
      throw e;
    }
  }
}
