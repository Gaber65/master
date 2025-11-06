import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';

import '../../../../core/error/exception.dart';
import '../../../../core/main_basic/main_basic.dart';
import '../../../../core/network/dio.dart';
import '../../../../core/network/end-points.dart';
import '../../../../core/service/service_locator.dart';
import '../../../../core/error/error_message_model.dart';
import '../../domain/repository/base_availabilities_repository.dart';
import '../model/appointments/create_Appointments_model.dart';
import '../model/appointments/delete_appointments_model.dart';
import '../model/appointments/get_appointments_model.dart';
import '../model/appointments/updata_model.dart';
import '../model/availabilities/create_availabilities_model.dart';
import '../model/availabilities/delete_availabilities_model.dart';
import '../model/availabilities/get_availabilities_model.dart';
import '../model/availabilities/updata_model.dart';

abstract class BaseAvailabilitiesRemoteDataSource {
  ///todo availabilities
  Future<CreateAvailabilitiesModel> createAvailabilitiesDataSource(
      CreateAvailabilitiesParameters parameters);

  Future<UpdateModel> updateAvailabilitiesDataSource(
      CreateAvailabilitiesParameters parameters);

  Future<GetAvailabilitiesDateModel> getAvailabilitiesDataSource(
      GetAvailabilitiesParameters parameters);

  Future<DeleteAvailabilitiesModel> deleteAvailabilitiesDataSource(
      GetAvailabilitiesParameters parameters);

  ///todo appointments
  Future<CreateAppointmentsModel> createAppointmentsDataSource(
      CreateAppointmentsParameters parameters);

  Future<UpdateModelAppointments> updateAppointmentsDataSource(
      CreateAppointmentsParameters parameters);

  Future<GetAppointmentsModel> getAppointmentsDataSource();

  Future<GetAppointmentsModel> getAppointmentsDoctorDataSource();

  Future<DeleteAppointmentsModel> deleteAppointmentsDataSource(
      DeleteAppointmentsParameters parameters);
}

class AvailabilitiesRemoteDataSource
    extends BaseAvailabilitiesRemoteDataSource {
  @override
  Future<CreateAvailabilitiesModel> createAvailabilitiesDataSource(
      CreateAvailabilitiesParameters parameters) async {
    try {
      final response = await Dio(
        BaseOptions(
          headers: {
            "Accept-Language": isArabic() ? 'ar' : 'en',
            'Authorization': 'Bearer $refreshToken',
            'Cookie':
                '.AspNetCore.Identity.Application=CfDJ8NldnRtlwshNgUlgpQYWpZbEzvA0qYCL5ZDTQe3BIigqH9DKeCOiJTCtqhxHsN7hwECElyaVKF62nyS6FA65t35_9HEYRg3d4bY8AKDVdKAePC5G9GCPRmY6w3PYS8w_ZQvb1PudjLsRFsg3ea6WHoKynxCoWHpgvyU-iR7XK310X9YuR1ehGCCdL7eP6eY_mOb4n-dTWsm8RQbWzz4F5iwReC3dzgpjacXGfR8rK2fpvtJ6SKjTczBmLd4VprKynp3vIYmKwoF7ffIPHwhLPrrBvwAE4b0Nmrs9SQRqJHs-aHHRXtZlCsFDeDvFZTLZACemiZtFhzanbYWQ564tnUb2ArxYU1-PfrMf_9mmnkqg3sJ9fQGVV0mvv9bmp3V9YO3rD6H0mMV6AKujZEVvZUrM3CMv3HCGQCbfoy_PZLeVXG4q-JgFMGV6nCPVN7Z1NKa-sCH2gyRVoGDN5cwAPEujoTp4vjdLxvSWQHUVP72EArcsWFnyM3bTLiI09OeddXQt7G8JVpXC2LXXWkbIxZ0NeUwC8m6kwp1P_W2vOj0E0W6SpVLSadwd-pRKOjMJNCk91NSxZA5RVySswvNPuersiXu-CdXRrbxXpa1Z01M7343diE4rBeUyUpvriq5P7_ZHxs6lDnIE27lPPYxtmluJ4uPSIJrZhDRgnwlRZf9RWFdH7t4sTh7vIwfyKxNNyeCSzAOHZCTHjT47ktR6YmzX08ghepJJImdUzVzB9lVkeKGNRiWsx7qDJRrvjtAT2A'
          },
        ),
      ).post(
        "$baseApiUrlVetCare$version/vetcare/avalibilities",
        data: {
          "dayOfWeek": parameters.dayOfWeek,
          "startTime": parameters.startTime,
          "endTime": parameters.endTime,
          "isActive": true,
          "note": parameters.note,
          "clinicCode": parameters.clinicCode,
        },
      );
      print(response.data!);
      return CreateAvailabilitiesModel.fromJson(response.data!);
    } on DioException catch (e) {
      print(e.response!.data!);
      return CreateAvailabilitiesModel.fromJson(e.response!.data!);
    }
  }

  @override
  Future<DeleteAvailabilitiesModel> deleteAvailabilitiesDataSource(
      GetAvailabilitiesParameters parameters) async {
    final response = await DioFinalHelper.deleteData(
      method: '$version${deleteAvailabilitiesEndPoint(parameters.clinicCode)}',
      token: CacheHelper.getData('refreshToken'),
    );
    return DeleteAvailabilitiesModel.fromJson(response.data!);
  }
  @override
  Future<GetAvailabilitiesDateModel> getAvailabilitiesDataSource(
      GetAvailabilitiesParameters parameters) async {
    print(
        '======================================== getAvailabilitiesDataSource ==============================');
    print(
        "$baseApiUrlSqueak$version/vetcare/avalibilities?clinicCode=${parameters.clinicCode}");
    print(
        '======================================================================');

    try {
      final response = await Dio(
        BaseOptions(
          headers: {
            "Accept-Language": isArabic() ? 'ar' : 'en',
            'Authorization': 'Bearer ${CacheHelper.getData('refreshToken')}',
            'Cookie':
                '.AspNetCore.Identity.Application=CfDJ8NldnRtlwshNgUlgpQYWpZbEzvA0qYCL5ZDTQe3BIigqH9DKeCOiJTCtqhxHsN7hwECElyaVKF62nyS6FA65t35_9HEYRg3d4bY8AKDVdKAePC5G9GCPRmY6w3PYS8w_ZQvb1PudjLsRFsg3ea6WHoKynxCoWHpgvyU-iR7XK310X9YuR1ehGCCdL7eP6eY_mOb4n-dTWsm8RQbWzz4F5iwReC3dzgpjacXGfR8rK2fpvtJ6SKjTczBmLd4VprKynp3vIYmKwoF7ffIPHwhLPrrBvwAE4b0Nmrs9SQRqJHs-aHHRXtZlCsFDeDvFZTLZACemiZtFhzanbYWQ564tnUb2ArxYU1-PfrMf_9mmnkqg3sJ9fQGVV0mvv9bmp3V9YO3rD6H0mMV6AKujZEVvZUrM3CMv3HCGQCbfoy_PZLeVXG4q-JgFMGV6nCPVN7Z1NKa-sCH2gyRVoGDN5cwAPEujoTp4vjdLxvSWQHUVP72EArcsWFnyM3bTLiI09OeddXQt7G8JVpXC2LXXWkbIxZ0NeUwC8m6kwp1P_W2vOj0E0W6SpVLSadwd-pRKOjMJNCk91NSxZA5RVySswvNPuersiXu-CdXRrbxXpa1Z01M7343diE4rBeUyUpvriq5P7_ZHxs6lDnIE27lPPYxtmluJ4uPSIJrZhDRgnwlRZf9RWFdH7t4sTh7vIwfyKxNNyeCSzAOHZCTHjT47ktR6YmzX08ghepJJImdUzVzB9lVkeKGNRiWsx7qDJRrvjtAT2A'
          },
        ),
      ).get(
        "$baseApiUrlSqueak$version/vetcare/avalibilities?clinicCode=${parameters.clinicCode}",
      );
      print(response.data!);

      ///TODO caching booking time
      // will cache booking times here
      if (response.data != null) {
        CacheHelper.saveData(
            key: '${parameters.clinicCode} avalibilities',
            value: json.encode(response.data));
      }
      print('==============================${parameters.clinicCode} avalibilities ==============================');
      print(CacheHelper.getData('${parameters.clinicCode} avalibilities'));
      print('====================================================================================================');
      return GetAvailabilitiesDateModel.fromJson(response.data!);
    } on DioException catch (e) {


      return GetAvailabilitiesDateModel.fromJson(json.decode(CacheHelper.getData('${parameters.clinicCode} avalibilities')));
    }
  }

  @override
  Future<UpdateModel> updateAvailabilitiesDataSource(
      CreateAvailabilitiesParameters parameters) async {
    final response = await DioFinalHelper.patchData(
        method:
            '$version${updateAvailabilitiesEndPoint(parameters.availabilitiesId!)}',
        token: CacheHelper.getData('refreshToken'),
        data: {
          "dayOfWeek": parameters.dayOfWeek,
          "startTime": parameters.startTime,
          "endTime": parameters.endTime,
          "clinicId": parameters.clinicId,
        });
    return UpdateModel.fromJson(response.data!);
  }

  @override
  Future<CreateAppointmentsModel> createAppointmentsDataSource(
      CreateAppointmentsParameters parameters) async {
    try {
      final response = await DioFinalHelper.postData(
        method: '$version$createAndGetAppointmentsEndPoint',
        token: CacheHelper.getData('refreshToken'),
        data: {
          "petId": parameters.petId,
          "doctorId": parameters.doctorId,
          "availabilityId": parameters.availabilityId,
          "visitComment": parameters.visitComment,
          "appointmentDate": parameters.appointmentDate,
          "AppointmentTime": parameters.appointmentTime,
          "status": parameters.status,
        },
      );
      return CreateAppointmentsModel.fromJson(response.data!);
    } on DioException catch (error) {
      return CreateAppointmentsModel.fromJson(error.response!.data);
    }
  }
  //
  // @override
  // Future<DeleteAppointmentsModel> deleteAppointmentsDataSource(
  //     DeleteAppointmentsParameters parameters) async {
  //   final response = await DioFinalHelper.deleteData(
  //     method:
  //         '$version${deleteAppointmentsEndPoint(parameters.appointmentsId)}',
  //     token: CacheHelper.getData('refreshToken'),
  //   );
  //   return DeleteAppointmentsModel.fromJson(response.data!);
  // }

  @override
  Future<GetAppointmentsModel> getAppointmentsDataSource() async {
    final response = await DioFinalHelper.getData(
      method: '$version$getAppointmentsEndPoint',
      token: CacheHelper.getData('refreshToken'),
    );
    return GetAppointmentsModel.fromJson(response.data!);
  }

  @override
  Future<UpdateModelAppointments> updateAppointmentsDataSource(
      CreateAppointmentsParameters parameters) async {
    final response = await DioFinalHelper.patchData(
      method:
          '$version${updateAppointmentsEndPoint(parameters.appointmentsId!)}',
      token: CacheHelper.getData('refreshToken'),
      data: {
        "petId": parameters.petId,
        "doctorId": parameters.doctorId,
        "availabilityId": parameters.availabilityId,
        "visitComment": parameters.visitComment,
        "appointmentDate": parameters.appointmentDate,
        "AppointmentTime": parameters.appointmentTime,
        "status": parameters.status,
      },
    );
    return UpdateModelAppointments.fromJson(response.data!);
  }

  @override
  Future<GetAppointmentsModel> getAppointmentsDoctorDataSource() async {
    final response = await DioFinalHelper.getData(
      method: '$version$getAppointmentsDoctorEndPoint',
      token: CacheHelper.getData('refreshToken'),
    );
    return GetAppointmentsModel.fromJson(response.data!);
  }

  @override
  Future<DeleteAppointmentsModel> deleteAppointmentsDataSource(
      DeleteAppointmentsParameters parameters) {
    // TODO: implement deleteAppointmentsDataSource
    throw UnimplementedError();
  }
}
