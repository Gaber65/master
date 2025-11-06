
import 'package:dio/dio.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/network/end-points.dart';
import '../../domain/repository/base_auth_repository.dart';
import '../model/forget_password_model.dart';
import '../model/login_model.dart';
import '../model/reset_password_model.dart';
import 'package:http/http.dart' as http;

abstract class BaseLoginRemoteDataSource {
  Future<LoginModel> getLoginUser(LoginParameters parameters);
  Future<ForgetPasswordModel> getForgetPassword(
      ForgetPasswordParameters parameters);
  Future<ResetPasswordModel> getResetPassword(
      ResetPasswordParameters parameters);
}

class LoginRemoteDataSource extends BaseLoginRemoteDataSource {
  @override
  Future<LoginModel> getLoginUser(LoginParameters parameters) async {
    try {
      final result = await DioFinalHelper.postData(
        method: '$version$loginEndPoint',
        data: {
          "emailOrUsername": parameters.email,
          "Password": parameters.password,
        },
      );
      final model = LoginModel.fromJson(result.data);
      if (model != null) {
        CacheHelper.saveData(key: 'phone', value: model.data!.phone);

        print('````````````````````````c``````````````````````````````````');
        print(CacheHelper.getData('phone'));
      }
      return model;
    } on DioException catch (error) {
      print('error.response!.data');
      print(error.response);
      return LoginModel.fromJson(error.response!.data);
    }
  }

  @override
  Future<ForgetPasswordModel> getForgetPassword(
      ForgetPasswordParameters parameters) async {
    try {
      final result = await DioFinalHelper.postData(
        method: '$version$forgetPasswordEndPoint',
        data: {
          "email": parameters.email,
        },
      );
      return ForgetPasswordModel.formJson(result.data);
    } on DioException catch (error) {
      return ForgetPasswordModel.formJson(error.response!.data);
    }
  }

  @override
  Future<ResetPasswordModel> getResetPassword(
      ResetPasswordParameters parameters) async {
    try {
      final response = await DioFinalHelper.postData(
        method: '$version$resetPasswordEndPoint',
        token: CacheHelper.getData('refreshToken'),
        data: {
          "email": parameters.email,
          "tokenCode": parameters.token,
          "newPassword": parameters.password,
          "confirmNewPassword": parameters.confirmNewPassword,
        },
      );
      return ResetPasswordModel.fromJson(response.data);
    } on DioException catch (error) {
      return ResetPasswordModel.fromJson(error.response!.data);
    }
  }
}
