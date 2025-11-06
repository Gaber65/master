import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/main_basic/main_basic.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/usecase/base_usecase.dart';
import 'package:squeak/features/availability/data/data_source/appointment/base_delete_appointment_remote_data_source.dart';
import 'package:squeak/features/availability/data/repository/appointment/mo/delete_appoinment_repository.dart';
import 'package:squeak/features/availability/domain/entities/Appointments/update_appointments_entities.dart';
import 'package:squeak/features/availability/domain/repository/appointment/mo/base_delete_appointment.dart';
import 'package:squeak/features/availability/domain/use_case/appointments/get_doctor_appointment_use_case.dart';
import 'package:squeak/features/availability/data/data_source/appointment/base_appointment_remote_data_source.dart';
import 'package:squeak/features/availability/data/repository/appointment/mo/appointment_repository.dart';
import 'package:squeak/features/availability/domain/repository/appointment/mo/base_get_appointment_repository.dart';
import 'package:squeak/features/availability/domain/use_case/appointments/mo/appointment.dart';
import 'package:squeak/features/availability/domain/use_case/appointments/mo/delete_appointment_use_case.dart';

import '../../../../../core/service/service_locator.dart';
import '../../../../../core/widgets/toast_state.dart';
import '../../../data/model/availabilities/client_vet_model.dart';
import '../../../domain/entities/Appointments/get_Appointments_entities.dart';
import '../../../domain/entities/appointments/mo/appointment_entity.dart';
import '../../../domain/repository/base_availabilities_repository.dart';
import '../../../domain/use_case/Appointments/create_Appointments_use_case.dart';
import '../../../domain/use_case/Appointments/delete_Appointments_use_case.dart';
import '../../../domain/use_case/Appointments/get_Appointments_use_case.dart';
import '../../../domain/use_case/Appointments/update_Appointments_use_case.dart';
import 'appointments_state.dart';

class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit(
    this.updateAppointmentsUseCase,
    this.createAppointmentsUseCase,
    this.deleteAppointmentsPostUseCase,
    this.getAppointmentsPostUseCase,
    this.doctorAppointmentsUseCase,
  ) : super(AppointmentsInitial()) {
    //trigger getting appointments
    getAppointments();
  }

  static AppointmentsCubit get(context) => BlocProvider.of(context);

  CreateAppointmentsUseCase createAppointmentsUseCase;
  AppointmentEntity? appointments;

  void getAppointments() async {
    emit(GetAppointmentsLoading());
    BaseAppointmentRemoteDataSource baseAppointmentRemoteDataSource =
        AppointmentDataSource();
    BaseAppointmentRepository baseAppointmentRepository =
        AppointmentRopository(baseAppointmentRemoteDataSource);
    appointments = await AppointmentUseCase(baseAppointmentRepository)
        .useCaseGetAppointments();

    if (appointments!.statusCode == 200) {
      emit(GetAppointmentsSuccess());
    }
    if (appointments!.statusCode == 400) {
      emit(GetAppointmentsSuccessAndEmpty());
    }
  }

  Future<void> createAppointments({
    required String petId,
    required String doctorId,
    required String availabilityId,
    required String visitComment,
    required String appointmentTime,
    required String appointmentDate,
  }) async {
    emit(CreateAppointmentsLoading());
    final result = await createAppointmentsUseCase(
      CreateAppointmentsParameters(
        petId: petId,
        doctorId: doctorId,
        availabilityId: availabilityId,
        visitComment: visitComment,
        appointmentDate: appointmentDate,
        appointmentTime: appointmentTime,
        status: 0,
      ),
    );
    result.fold(
      (l) => emit(CreateAppointmentsError(null)),
      (r) => emit(CreateAppointmentsSuccess(r)),
    );
  }

  UpdateAppointmentsUseCase updateAppointmentsUseCase;

  Future<void> updateAppointments({
    required String petId,
    required String doctorId,
    required String availabilityId,
    required String visitComment,
    required String appointmentTime,
    required String appointmentDate,
    required String appointmentsId,
  }) async {
    emit(UpdateAppointmentsLoading());
    final result = await updateAppointmentsUseCase(
      CreateAppointmentsParameters(
        petId: petId,
        doctorId: doctorId,
        availabilityId: availabilityId,
        visitComment: visitComment,
        appointmentDate: appointmentDate,
        appointmentTime: appointmentTime,
        status: 0,
        appointmentsId: appointmentsId,
      ),
    );
    result.fold(
      (l) => emit(UpdateAppointmentsError()),
      (r) => emit(UpdateAppointmentsSuccess()),
    );
  }

  DeleteAppointmentsUseCase deleteAppointmentsPostUseCase;

  Future<void> deleteAppointments({
    required String appointmentsId,
  }) async {
    try {
      emit(DeleteAppointmentsLoading());
      BaseDeleteAppointmentRemoteDataSource
          baseDeleteAppointmentRemoteDataSource =
          DeleteAppointmentRemoteDataSource();
      BaseDeleteAppointmentRepository baseDeleteAppointmentRepository =
          DeleteAppointmentRepository(baseDeleteAppointmentRemoteDataSource);
      var del = await DeleteAppointmentUseCase(baseDeleteAppointmentRepository)
          .deleteApointment(appointmentsId);
      emit(DeleteAppointmentsSuccess());
      print(del.data);
    } catch (e) {
      rethrow;
    }
  }

  GetAppointmentsUseCase getAppointmentsPostUseCase;
  GetAppointmentsEntities? appointmentsEntities;

  // Future<void> getAppointments() async {
  //   emit(GetAppointmentsLoading());
  //   final result = await getAppointmentsPostUseCase(const NoParameters());
  //   result.fold((l) => emit(GetAppointmentsError()), (r) {
  //     appointmentsEntities = r;
  //     print("Apointment$r");
  //     emit(GetAppointmentsSuccess(r));
  //   });
  // }

  GetDoctorAppointmentsUseCase doctorAppointmentsUseCase;

  GetAppointmentsEntities? appointmentsDoctorEntities;

  Future<void> getDoctorAppointments() async {
    emit(GetAppointmentsLoading());
    final result = await doctorAppointmentsUseCase(const NoParameters());
    result.fold((l) => emit(GetAppointmentsError()), (r) {
      appointmentsDoctorEntities = r;
      print(appointmentsDoctorEntities);
      print("Apointment$r");
      emit(GetAppointmentsSuccess());
    });
  }

  Future<DataClient> getClientToClinic({required clinicCode}) async {
    emit(GetClientTOClinicLoading());
    try {
      final response = await Dio(
        BaseOptions(
          headers: {
            "Accept-Language": isArabic() ? 'ar' : 'en',
            'Authorization': 'Bearer ${CacheHelper.getData('refreshToken')}',
          },
        ),
      ).get(
          '$baseApiUrlSqueak$version/vetcare/pet/$clinicCode/${CacheHelper.getData('phone')}');
      print(response.data);
      emit(GetClientTOClinicSuccess(DataClient.fromJson(response.data)));
      return DataClient.fromJson(response.data);
    } on DioException catch (e) {
      print(e.response!.data!);
      emit(GetClientTOClinicError(DataClient.fromJson(e.response!.data!)));
      return DataClient.fromJson(e.response!.data!);
    }
  }

  Future<void> createAppointmentsToVetICare({
    required String petId,
    String? doctorId,
    required String clinicCode,
    required String appointmentTime,
    required String appointmentDate,
    required int petGender,
    required String petName,
    required String clientId,
    required bool isExisted,
    required bool notExistedOrPet,
    required bool isExistedNoPet,
  }) async {
    print("petId: $petId");
    print("doctorId: $doctorId");
    print("clinicCode: $clinicCode");
    print("appointmentTime: $appointmentTime");
    print("appointmentDate: $appointmentDate");
    print("petGender: $petGender");
    print("petName: $petName");
    print("clientId: $clientId");
    print("isExisted: $isExisted");
    print("notExistedOrPet: $notExistedOrPet");
    print("isExistedNoPet: $isExistedNoPet");

    emit(CreateAppointmentsLoading());
    var header = {
      "Accept-Language": isArabic() ? 'ar' : 'en',
      'Authorization': 'Bearer ${CacheHelper.getData('refreshToken')}',
      'Cookie':
          '.AspNetCore.Identity.Application=CfDJ8NldnRtlwshNgUlgpQYWpZbEzvA0qYCL5ZDTQe3BIigqH9DKeCOiJTCtqhxHsN7hwECElyaVKF62nyS6FA65t35_9HEYRg3d4bY8AKDVdKAePC5G9GCPRmY6w3PYS8w_ZQvb1PudjLsRFsg3ea6WHoKynxCoWHpgvyU-iR7XK310X9YuR1ehGCCdL7eP6eY_mOb4n-dTWsm8RQbWzz4F5iwReC3dzgpjacXGfR8rK2fpvtJ6SKjTczBmLd4VprKynp3vIYmKwoF7ffIPHwhLPrrBvwAE4b0Nmrs9SQRqJHs-aHHRXtZlCsFDeDvFZTLZACemiZtFhzanbYWQ564tnUb2ArxYU1-PfrMf_9mmnkqg3sJ9fQGVV0mvv9bmp3V9YO3rD6H0mMV6AKujZEVvZUrM3CMv3HCGQCbfoy_PZLeVXG4q-JgFMGV6nCPVN7Z1NKa-sCH2gyRVoGDN5cwAPEujoTp4vjdLxvSWQHUVP72EArcsWFnyM3bTLiI09OeddXQt7G8JVpXC2LXXWkbIxZ0NeUwC8m6kwp1P_W2vOj0E0W6SpVLSadwd-pRKOjMJNCk91NSxZA5RVySswvNPuersiXu-CdXRrbxXpa1Z01M7343diE4rBeUyUpvriq5P7_ZHxs6lDnIE27lPPYxtmluJ4uPSIJrZhDRgnwlRZf9RWFdH7t4sTh7vIwfyKxNNyeCSzAOHZCTHjT47ktR6YmzX08ghepJJImdUzVzB9lVkeKGNRiWsx7qDJRrvjtAT2A'
    };

    try {
      if (isExisted) {
        await _createExistedClientAppointment(
          header,
          petId,
          clinicCode,
          appointmentDate,
          appointmentTime,
          clientId,
          doctorId,
        );
      } else if (isExistedNoPet) {
        await _createNewPetAppointment(
          header,
          clinicCode,
          appointmentDate,
          appointmentTime,
          clientId,
          petName,
          petGender,
          doctorId,
        );
      } else if (notExistedOrPet) {
        await _createNewPetAndClientAppointment(
          header,
          clinicCode,
          appointmentDate,
          appointmentTime,
          petName,
          petGender,
          doctorId,
        );
      }
    } on DioException catch (e) {
      print(e);
      emit(CreateAppointmentsError(DataClient.fromJson(e.response!.data)));
    }
  }

  Future<void> _createExistedClientAppointment(
    Map<String, String> header,
    String petId,
    String clinicCode,
    String appointmentDate,
    String appointmentTime,
    String clientId,
    String? doctorId,
  ) async {
    final response = await Dio(
      BaseOptions(
        headers: header,
      ),
    ).post('$baseApiUrlSqueak$version/vetcare/reservation/existedClient',
        data: {
          "date": appointmentDate,
          "time": appointmentTime,
          "petId": petId,
          "clinicCode": clinicCode,
          'doctorUserId': doctorId,
          "clientId": clientId,
        });
    print(response.data);
    emit(CreateExistedClientAppointment());
  }

  Future<void> _createNewPetAppointment(
    Map<String, String> header,
    String clinicCode,
    String appointmentDate,
    String appointmentTime,
    String clientId,
    String petName,
    int petGender,
    String? doctorId,
  ) async {
    final response = await Dio(
      BaseOptions(
        headers: header,
      ),
    ).post('$baseApiUrlSqueak$version/vetcare/reservation/newPet', data: {
      "date": appointmentDate,
      "time": appointmentTime,
      "clinicCode": clinicCode,
      "clientId": clientId,
      "doctorUserId": doctorId,
      "pet": {"petName": petName, "petGender": petGender},
    });
    print(response.data);
    emit(CreateNewPetAppointment());
  }

  Future<void> _createNewPetAndClientAppointment(
    Map<String, String> header,
    String clinicCode,
    String appointmentDate,
    String appointmentTime,
    String petName,
    int petGender,
    String? doctorId,
  ) async {
    final response = await Dio(
      BaseOptions(
        headers: header,
      ),
    ).post(
      '$baseApiUrlSqueak$version/vetcare/reservation/newPet/newClient',
      data: {
        "date": appointmentDate,
        "time": appointmentTime,
        "clinicCode": clinicCode,
        "doctorUserId": doctorId,
        "pet": {
          "petName": petName,
          "petGender": petGender,
        },
        "client": {
          "name": CacheHelper.getData('clientName'),
          "phone": CacheHelper.getData('phone'),
          "gender": 1
        },
      },
    );
    print(response.data);
    emit(CreateNewPetAndClientAppointment());
  }

  void navigateToReviewScreen() {
    if (CacheHelper.getData('done reservations') != null) {
      emit(NavigateToRateScreen());
    }
  }
}
