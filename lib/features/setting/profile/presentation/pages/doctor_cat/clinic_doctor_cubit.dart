import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/dio.dart';

import '../../../../../../core/main_basic/main_basic.dart';
import '../../../../../../core/network/end-points.dart';
import 'clinic_doctor_model.dart';

part 'clinic_doctor_state.dart';

class ClinicDoctorCubit extends Cubit<ClinicDoctorState> {
  ClinicDoctorCubit() : super(ClinicDoctorInitial());

  static ClinicDoctorCubit get(context) {
    return BlocProvider.of(context);
  }

  ClinicDoctorModel? clinicDoctorModel;

  Future<ClinicDoctorModel> getClinicDoctors(clinicCode) async {
    emit(ClinicDoctorLoading());
    print('$baseApiUrlSqueak$version$version/doctor/$clinicCode');
    try {
      Response response = await DioFinalHelper.getData(
        method: '$version/vetcare/doctor/$clinicCode',
      );
      clinicDoctorModel = ClinicDoctorModel.fromJson(response.data);
      emit(ClinicDoctorSuccess(ClinicDoctorModel.fromJson(response.data)));
      return clinicDoctorModel!;
    } on DioException catch (e) {
      print(e.error);
      emit(ClinicDoctorError());
      return ClinicDoctorModel.fromJson(e.response!.data);
    }
  }
}
