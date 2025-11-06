import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/dio.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/features/layout/data/models/version/version_model.dart';

abstract class BaseVersionRemoteDataSource{

  Future<VersionModel> getVersion(int platform) ;
}

class VersionRemoteDataSource implements BaseVersionRemoteDataSource{
  @override
  Future<VersionModel> getVersion(int platform) async{
    final response =await DioFinalHelper.getData(method: '$version$appVersion$platform');
    print(response.data);
    // ensure chache data not changed only if data is correct
   if(response.data is Map<String,dynamic>){

     if(platform == 2){
       CacheHelper.saveData(key: 'link-ios',value:(response.data['data']['link'])??'https://www.google.com/?hl=ar');
     }
     CacheHelper.saveData(key: 'version',value:response.data['data']['version']);
     CacheHelper.saveData(key: 'link-android',value:response.data['data']['link']);
     CacheHelper.saveData(key: 'forceToUpdate',value:(response.data['data']['forceToUpdate']));

   }
    print('123');
     return VersionModel.fromJson(response.data);

  }


}