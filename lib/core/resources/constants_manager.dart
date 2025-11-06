
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/service/service_locator.dart';
import 'package:squeak/features/availability/presentation/control/appointments/appointments_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/notification_cubit/notification_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/post_cubit/post_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/clinic/clinic_cubit/clinic_cubit.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/add_edit_beets_cubit.dart';
import 'package:squeak/features/social_media/presentation/controller/phone_cubit/phone_cubit.dart';

import '../../features/authentication/login/presentation/pages/login.dart';
import '../../features/setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';

class Constants {
  void signOut(context) async {
    CacheHelper.remove('token');
    CacheHelper.remove('clintId');
    CacheHelper.remove('uId');
    CacheHelper.remove('isDark');
    CacheHelper.remove('language');
    CacheHelper.remove('refreshToken');
    // CacheHelper.clearData();
    print('Navigator.pushReplacement');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(),
      ),
    );
    print('Navigator.pushReplacement');

    BreedsTypeCubit.get(context).changeAppMode(fromShared: false);
    BreedsTypeCubit.get(context).isDark = false;
    // SqueakCubit.get(context).profile = null;

  }

}
