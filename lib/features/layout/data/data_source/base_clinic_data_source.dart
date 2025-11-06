import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// //import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/features/layout/data/models/all_clinic_model.dart';
import 'package:squeak/features/layout/data/models/follow_model.dart';
import 'package:squeak/features/layout/data/models/post_notification_model.dart';
import 'package:squeak/features/layout/data/models/vaccination_model.dart';
import 'package:squeak/features/layout/domain/base_repository/base_clinic_repo.dart';
import 'package:http/http.dart' as http;
import '../../../../core/error/exception.dart';
import '../../../../core/main_basic/main_basic.dart';
import '../../../../core/network/dio.dart';
import '../../../../core/network/end-points.dart';
import '../../../../core/service/service_locator.dart';
import '../../../../core/error/error_message_model.dart';
import '../../../availability/data/model/availabilities/delete_availabilities_model.dart';
import '../../domain/use_case/post_use_case/get_doctor_posts_use_case.dart';
import '../models/add_clinic_model.dart';
import '../models/all_clinic_follow_model.dart';
import '../models/create_post_model.dart';
import '../models/get_doctor_post_model.dart';
import '../models/get_follower_clinic_model.dart';
import '../models/specialities_model.dart';

abstract class BaseClinicRemoteDataSource {
  ///Clinic
  Future<AddClinicEntitiesModel> addClinicDataSource(
      AddClinicParameters parameters);
  Future<AllClinicModel> BaseGetAllClinicsForAppointmentDataSource();

  //search
  Future<AllClinicModel> allClinicsDataSource(
      AllFollowClinicParameters parameters);

  Future<SpecialitiesModel> allSpecialitiesDataSource();

  Future<AllClinicFollowModel> allClinicsFollowDataSource(
      AllFollowClinicParameters parameters);

  Future<AllClinicModel> updateClinicDataSource(AddClinicParameters parameters);

  Future<DeleteAvailabilitiesModel> deleteClinicDataSource(
      FollowClinicParameters parameters);

  Future<ClinicFollowersModel> getFollowerClinicDataSource();

  Future<FollowModel> followClinicsDataSource(
      FollowClinicParameters parameters);

  Future<FollowModel> unfollowClinicsDataSource(
      FollowClinicParameters parameters);

  Future<FollowModel> blockUserFollowClinicsDataSource(
      BlockUserClinicParameters parameters);

  Future<AllClinicModel> allClinicsSupplierDataSource(
      AllFollowClinicParameters parameters);

  ///Vaccination
  Future addVaccination(VaccinationParameters parameters);

  Future getVaccination(VaccinationParameters parameters);

  Future<VaccinationModel> updateVaccination(VaccinationParameters parameters);

  Future<VaccinationNameModel> getVaccinationName(
      VaccinationNameParameters parameters);

  ///todo Posts
  Future<CreatePostModel> createClinicPostDataSource(
      AddPostParameters parameters);

  Future<CreatePostModel> deleteClinicPostDataSource(
      AddPostParameters parameters);

  Future<CreatePostModel> updateClinicPostDataSource(
      AddPostParameters parameters);

  Future<PostDoctorModel> getDoctorClinicPostDataSource(
      GetPostParameters parameters);

  Future<PostDoctorModel> getClinicPostDataSource(GetPostParameters parameters);

  Future<List<NotificationPostModel>> getPostNotificationBaseRemoteDataSource();
}

class ClinicRemoteDataSource extends BaseClinicRemoteDataSource {
  @override
  Future<AddClinicEntitiesModel> addClinicDataSource(
      AddClinicParameters parameters) async {
    try {
      final result = await DioFinalHelper.postData(
        method: '$version$addClinicEndPoint',
        data: {
          "name": parameters.name,
          "Location": parameters.location,
          "City": parameters.city,
          "address": parameters.address,
          "Image": parameters.image,
          "Code": parameters.code,
          "Specialities": [(parameters.speciality)],
          "phone": parameters.phone,
        },
        token: "${CacheHelper.getData('refreshToken')}",
      );

      return AddClinicEntitiesModel.fromJson(result!.data!);
    } on DioException catch (error) {
      return AddClinicEntitiesModel.fromJson(error.response!.data);
    }
  }

  @override
  Future<AllClinicModel> allClinicsDataSource(
      AllFollowClinicParameters parameters) async {
    try {
      var result = await DioFinalHelper.getData(
        method: '$version$allClinicEndPoint?Code=${parameters.adminId}',
        token: CacheHelper.getData('refreshToken'),
      );
      return AllClinicModel.fromJson(result.data!);
    } on DioException catch (error) {
      return AllClinicModel.fromJson(error.response!.data);
    }
  }

  @override
  Future<FollowModel> followClinicsDataSource(
      FollowClinicParameters parameters) async {
    var result = await DioFinalHelper.postData(
        method: '$version$followClinicEndPoint',
        token: CacheHelper.getData('refreshToken'),
        data: {
          "clinicId": parameters.clinicId,
          // "userId": "${CacheHelper.getData('clintId')}"
        });
    print(
        '$version$followClinicEndPoint===========00000000=======+++++++++========');
    return FollowModel.fromJson(result.data!);
  }

  @override
  Future<FollowModel> unfollowClinicsDataSource(
      FollowClinicParameters parameters) async {
    var result = await DioFinalHelper.postData(
        method: '$version$unfollowClinicEndPoint',
        token: CacheHelper.getData('refreshToken'),
        data: {
          "ClinicId": parameters.clinicId,
          // "userId": "${CacheHelper.getData('clintId')}"
        });
    print(result.data);
    return FollowModel.fromJson(result.data!);
  }

  @override
  Future<AllClinicFollowModel> allClinicsFollowDataSource(
      AllFollowClinicParameters parameters) async {
    var result = await DioFinalHelper.getData(
      method: '$version${allClinicFollowerEndPoint(parameters.adminId)}',
      token: CacheHelper.getData('refreshToken'),
    );
    print('$version${allClinicFollowerEndPoint(parameters.adminId)}');
    return AllClinicFollowModel.fromJson(result.data!);
  }

  @override
  Future addVaccination(VaccinationParameters parameters) async {
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': token,
    };
    var request = http.Request(
        'POST', Uri.parse('$baseApiUrlSqueak$version$petVacEndPoint'));
    request.body = json.encode({
      "petId": parameters.petId,
      "vacId": parameters.vacName,
      "date": parameters.vacDate,
      "comment": parameters.vacComment,
      "statues": parameters.vacState,
    });
    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      print(await response.stream.bytesToString());
    } else {
      print(response.reasonPhrase);
    }
    return VaccinationModel.fromJson(headers);
  }

  @override
  Future getVaccination(VaccinationParameters parameters) async {
    var headers = {'Authorization': token};
    var request = http.Request('GET',
        Uri.parse('$baseApiUrlSqueak$version/PetVac/Pet/${parameters.petId}'));
    request.headers.addAll(headers);
    http.StreamedResponse response = await request.send();
    if (response.statusCode == 200) {
      print(await response.stream.bytesToString());
    } else {
      print(response.reasonPhrase);
    }
    return VaccinationModel.fromJson(headers);
  }

  @override
  Future<VaccinationNameModel> getVaccinationName(
      VaccinationNameParameters parameters) async {
    Map<String, dynamic>? data;
    var r = await DioFinalHelper.getData(
      method: '$version$allVacEndPoint',
      token: CacheHelper.getData('refreshToken'),
    ).then((value) {
      data = value.data;
      print(value.data);
    });
    return VaccinationNameModel.fromJson(data!);
  }

  @override
  Future<VaccinationModel> updateVaccination(
      VaccinationParameters parameters) async {
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': token,
    };
    var request = http.Request('PUT',
        Uri.parse('$baseApiUrlSqueak$version/PetVac/${parameters.vacId}'));
    request.body = json.encode({
      "petId": "3FA85F64-5720-4362-B3FC-2C963F66AFA6",
      "vacId": "30FF2DF9-DAAC-43EF-B194-36F38EA2B2F9",
      "comment": "Update Comment",
      "statues": false
    });
    request.headers.addAll(headers);
    http.StreamedResponse response = await request.send();
    if (response.statusCode == 200) {
      print(await response.stream.bytesToString());
    } else {
      print(response.reasonPhrase);
    }
    return VaccinationModel.fromJson(headers);
  }

  @override
  Future<SpecialitiesModel> allSpecialitiesDataSource() async {
    Map<String, dynamic>? data;
    var r = await DioFinalHelper.getData(
      method: '$version$allSpecialityPetEndPoint',
      token: CacheHelper.getData('refreshToken'),
    ).then((value) {
      data = value.data;
      print(value.data);
    });
    return SpecialitiesModel.fromJson(data!);
  }

  @override
  Future<FollowModel> blockUserFollowClinicsDataSource(
      BlockUserClinicParameters parameters) async {
    print('===================> ${parameters.clinicId}');
    print('===================> ${parameters.userId}');
    try {
      var result = await DioFinalHelper.patchData(
        method: '$version$blockFollowerEndPoint',
        data: {
          "clinicId": parameters.clinicId,
          "userId": parameters.userId,
          "doctorId": parameters.doctorId
        },
      );
      return FollowModel.fromJson(result.data!);
    } on DioException catch (error) {
      print('===================> ${error.response!.data}');
      return FollowModel.fromJson(error.response!.data);
    }
  }

//here
  @override
  Future<CreatePostModel> createClinicPostDataSource(
      AddPostParameters parameters) async {
    try {
      var result = await DioFinalHelper.postData(
          method: '$version$createPostEndPoint',
          token: CacheHelper.getData('refreshToken'),
          data: {
            "title": parameters.title,
            "content": parameters.content,
            "image": parameters.image,
            "video": parameters.video,
            "clinicId": parameters.clinicId,
            "specieId": parameters.specieId,
          });
      return CreatePostModel.fromJson(result.data!);
    } on DioException catch (error) {
      return CreatePostModel.fromJson(error.response!.data);
    }
  }

  @override
  Future<CreatePostModel> deleteClinicPostDataSource(
      AddPostParameters parameters) async {
    // TODO: implement deleteClinicPostDataSource
    var result = await DioFinalHelper.deleteData(
      method: '$version$deletePostEndPoint/${parameters.postId}',
      token: CacheHelper.getData('refreshToken'),
    );
    return CreatePostModel.fromJson(result.data!);
  }

  @override
  Future<PostDoctorModel> getClinicPostDataSource(
      GetPostParameters parameters) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // TODO: implement deleteClinicPostDataSource
    print('=============>test  parameters.pageNumber ***************');
    print(getPostEndPoint(
      parameters.pageNumber,
    ));
    try {
      final result = await DioFinalHelper.getData(
        method: '$version${getPostEndPoint(
          parameters.pageNumber,
        )}',
        token: CacheHelper.getData('refreshToken'),
      );

      String jasonToString = json.encode(result.data['data']);
      String jsonResult = json.encode(result.data);
      prefs.setString('posts', jasonToString);
      prefs.setString('postsResult', jsonResult);
      print('=============>test for ***************');
      print(prefs.get('postsResult'));

      return PostDoctorModel.fromJson(result.data);
    } on DioException catch (e) {
      String stringToJason = prefs.getString('posts')!;
      dynamic postsJason = json.decode(stringToJason);

      Map<String, dynamic> toJson = {
        'success': false,
        'errors': {},
        'data': postsJason,
        'message': isArabic()
            ? "خطأ في الشبكة. الرجاء التحقق من اتصال الانترنت الخاص بك."
            : 'Network error. Please check your internet connection.',
        'statusCode': 000,
      };
      if (e.error.toString().contains('SocketException')) {
        return PostDoctorModel.fromJson(toJson);
      } else {
        print('============================>${e.response!.data}');
        return PostDoctorModel.fromJson(e.response!.data);
      }
    }
  }

  @override
  Future<CreatePostModel> updateClinicPostDataSource(
      AddPostParameters parameters) async {
    // TODO: implement updateClinicPostDataSource
    var result = await DioFinalHelper.patchData(
        method: '$version$updatePostEndPoint${parameters.postId}',
        token: CacheHelper.getData('refreshToken'),
        data: {
          "title": parameters.title,
          "content": parameters.content,
          "image": parameters.image,
          "video": parameters.video,
          "clinicId": parameters.clinicId,
          "specieId": parameters.specieId,
          "id": parameters.postId
        });
    return CreatePostModel.fromJson(result.data!);
  }

  @override
  Future<AllClinicModel> allClinicsSupplierDataSource(
      AllFollowClinicParameters parameters) async {
    var result = await DioFinalHelper.getData(
      method:
          '$version$allClinicEndPoint?Admin=${CacheHelper.getData('clintId')}',
      token: CacheHelper.getData('refreshToken'),
    );
    return AllClinicModel.fromJson(result.data!);
  }

  @override
  Future<AllClinicModel> updateClinicDataSource(
      AddClinicParameters parameters) async {
    try {
      var result = await DioFinalHelper.patchData(
        method: '$version$updateClinicEndPoint${parameters.clinicId}',
        token: CacheHelper.getData('refreshToken'),
        data: {
          "name": parameters.name,
          "Location": parameters.location,
          "City": parameters.city,
          "address": parameters.address,
          "Image": parameters.image,
          "Code": parameters.code,
          "Specialities": ['${parameters.speciality}'],
          "phone": parameters.phone,
        },
      );
      return AllClinicModel.fromJson(result.data!);
    } on DioException catch (error) {
      return AllClinicModel.fromJson(error.response!.data!);
    }
  }

  @override
  Future<DeleteAvailabilitiesModel> deleteClinicDataSource(
      FollowClinicParameters parameters) async {
    var result = await DioFinalHelper.deleteData(
      method: '$version$deleteClinicEndPoint${parameters.clinicId}',
      token: CacheHelper.getData('refreshToken'),
    );
    return DeleteAvailabilitiesModel.fromJson(result.data!);
  }

  @override
  Future<PostDoctorModel> getDoctorClinicPostDataSource(
      GetPostParameters parameters) async {
    var result = await DioFinalHelper.getData(
      method: '$version${getDoctorPostEndPoint(
        parameters.pageNumber,
      )}',
      token: CacheHelper.getData('refreshToken'),
    );
    print("000000000000000000000000asdfg${result.data}");
    return PostDoctorModel.fromJson(result.data!);
  }

  @override
  Future<ClinicFollowersModel> getFollowerClinicDataSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      var result = await DioFinalHelper.getData(
        method: '$version$getFollowerClinicEndPoint',
        token: CacheHelper.getData('refreshToken'),
      );
      String jasonToString = json.encode(result.data);
      prefs.setString('usersFollowers', jasonToString);
      print("cache followers :${prefs.getString('usersFollowers')}");
      var model = ClinicFollowersModel.fromJson(result.data!);
      // caching clinics by clinic code
      var data = model.data!.clinics;
      List<String> clinics = [];
      for (int i = 0; i < data.length; i++) {
        clinics.add(data[i].clinic.code);
      }
      print('`````clinics`````');
      print(clinics);
      CacheHelper.saveData(
          key: 'clinicsCodes ${CacheHelper.getData('clintId')}',
          value: json.encode(clinics));
      print(json.decode(CacheHelper.getData(
          'clinicsCodes ${CacheHelper.getData('clintId')}')));

      return model;
    } on DioException catch (e) {
      String stringToJason = prefs.getString('usersFollowers')!;
      dynamic postsJason = json.decode(stringToJason);
      //caching clinics by code

      if (e.error.toString().contains('SocketException')) {
        return ClinicFollowersModel.fromJson(postsJason);
      } else {
        return ClinicFollowersModel.fromJson(e.response!.data);
      }
    }
  }

  @override
  Future<AllClinicModel> BaseGetAllClinicsForAppointmentDataSource() async {
    final result =
        await DioFinalHelper.getData(method: '$version$allClinicEndPoint');
    print(
        '==================================== all clinics ====================================');
    print('=  ${result.data}  =');
    print(AllClinicModel.fromJson(result.data));
    print(
        '======================================================================================');

    return AllClinicModel.fromJson(result.data);
  }

  @override
  Future<List<NotificationPostModel>>
      getPostNotificationBaseRemoteDataSource() async {
    final result =
        await DioFinalHelper.getData(method: '$version$getUserPostsEndPoint');
    return List<NotificationPostModel>.from(result.data['data']['posts']
        .map((element) => NotificationPostModel.fromJson(element)));
  }
}

class Clinic {
  final String code;

  Clinic({
    required this.code,
  });

  factory Clinic.fromJson(Map<String, dynamic> json) {
    return Clinic(
      code: json['clinic']['code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
    };
  }
}
