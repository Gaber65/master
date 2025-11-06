import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/widgets/components/hub_connection.dart';

import '../service/service_locator.dart';
import 'helper/helper_model/refresh_model.dart';

class Api {
  Dio api = Dio();

  Api() {
    api.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {

          if (!options.path.contains('http')) {
            options.path = baseApiUrlSqueak + options.path;
          }
          options.headers['Authorization'] = 'Bearer ${CacheHelper.getData('token')}';
          return handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response!.statusCode == 401) {
            if (CacheHelper.containsKey('refreshToken')) {
              await refreshToken();
              return handler.resolve(await _retry(e.requestOptions));
            }
          }

          return handler.next(e);
        },
      ),
    );
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return api.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }

  Future<void>  refreshToken() async {
    await CacheHelper.init();

    final response = await api.post(
      'v1/api/refresh',
      data: {
        "token": "${CacheHelper.getData('refreshToken')}",
      },
    );
    if (response.statusCode == 200) {
      RefreshToken model = RefreshToken.fromJson(response.data);
      CacheHelper.remove('token');
      CacheHelper.remove('refreshToken');
      CacheHelper.saveData(key: 'token',value:  model.data.token);
      CacheHelper.saveData(key: 'refreshToken',value:  model.data.refreshToken);
      await MyAppNotifications().initPlatformDartServer();
    }
  }
}
