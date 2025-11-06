// //import 'package:cloud_firestore/cloud_firestore.dart';
//
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:squeak/core/network/helper/helper_cubit.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/colors.dart';
import 'package:squeak/core/widgets/components/hub_connection.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/features/availability/presentation/control/appointments/appointments_cubit.dart';
import 'package:squeak/features/layout/data/models/version/version_model.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_state.dart';
import 'package:squeak/features/layout/presentation/controller/notification_cubit/notification_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/post_cubit/post_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/clinic/clinic_cubit/clinic_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/home/create_post.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/beets_type_find_states.dart';
import 'package:squeak/main.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/main_basic/cache_helper.dart';
import '../../core/service/service_locator.dart';
import '../social_media/presentation/controller/phone_cubit/phone_cubit.dart';

int _testPlatform() {
  String platform = Platform.operatingSystem;

  if (platform == 'ios') {
    CacheHelper.saveData(key: 'ios-platform', value: true);
    return 2;
  }
  print('iam android');
  return 1;
}

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // Workmanager().registerOneOffTask('taskOne', 'postN',
    //     initialDelay: Duration(seconds: 1));
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // App is in the foreground
      onResume();
    }
  }

  void onResume() {
    // Code to execute when the app goes to the foreground
    print("App is in the foreground");
    print(CacheHelper.getData('oneCountNotificationDisplay1'));
    if( CacheHelper.getData('oneCountNotificationDisplay1')!=null){
      notificationCounter.value = true;

    }

  }


  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            return sl<PostCubit>()..getAllUserPost();
          },
        ),
        BlocProvider(
          create: (context) {
            return sl<SqueakCubit>()
              ..getOwnerPits()
              ..getProfile()
              ..getVersion(_testPlatform());
          },
        ),
        BlocProvider(
          create: (context) {
            return sl<AppointmentsCubit>()..getAppointments();
          },
        ),
        BlocProvider(
          create: (context) {
            return sl<ClinicCubit>()..geMyFollowerClinic();
          },
        ),
      ],
      child: BlocConsumer<HelperCubit, HelperState>(
        listener: (context, state) {},
        builder: (context, state) {
          return BlocConsumer<SqueakCubit, SqueakState>(
            listener: (context, state) {},
            builder: (context, state) {
              var cubit = SqueakCubit.get(context);
              print('==================&&&7777777&&&==================');
              cubit.sendFcmTokenToApi(
                  'em1EpDVWQPKz-Xp0FAyPcA:APA91bFLYfzkI95gVhz1K9exDpQPvszlN_4_uD5vogmrAoe2hr9K3gC2ozYlGll8dOS3AHQfjhnl2StClS2BZI22BOhhb5qcEjbxaA4ezbBPyMTxnRSNkxlHNel6Y_GGGhCSt2czP4vs');
              print('==================&&&7777777&&&==================');

              return DefaultTabController(
                length: 5,
                animationDuration: const Duration(milliseconds: 400),
                child: Scaffold(
                  extendBody:
                      CacheHelper.getData('isDark') == true ? true : false,
                  resizeToAvoidBottomInset: false,
                  bottomNavigationBar:
                      BlocConsumer<BreedsTypeCubit, BreedTypeStates>(
                    listener: (context, state) {},
                    builder: (context, state) {
                      return Container(
                        decoration: BoxDecoration(
                          // this shape of check to ensure app stable if (CacheHelper.getData('isDark')) = null when the case of first sign in
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.black_87_o
                              : tabBatColor,
                          borderRadius:
                              const BorderRadius.all(Radius.circular(12)),
                          boxShadow: (CacheHelper.getData('isDark')) == true
                              ? null
                              : [
                                  const BoxShadow(
                                    color: borderShadowColor,
                                    blurRadius: 20,
                                  ),
                                ],
                        ),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 13),
                        padding: const EdgeInsets.symmetric(
                            vertical: 3, horizontal: 15),
                        child: TabBar(
                          indicatorSize: TabBarIndicatorSize.tab,
                          // ignore: prefer_const_constructors
                          indicatorPadding: EdgeInsets.symmetric(horizontal: 5),
                          dividerColor: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.black_87
                              : tabBatColor,
                          indicator: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: (CacheHelper.getData('isDark')) == true
                                    ? ColorManager.faceBookIndicator
                                    : appColorBtn,
                                width: 2,
                              ),
                            ),
                          ),
                          // padding: EdgeInsets.only(bottom: 5),
                          unselectedLabelColor:
                              (CacheHelper.getData('isDark')) == true
                                  ? Colors.white
                                  : Colors.grey,
                          labelColor: (CacheHelper.getData('isDark')) == true
                              ? Colors.white
                              : appColorBtn,
                          tabs: cubit.items,
                          onTap: (index) {
                            cubit.changeBottomNav(index);
                          },
                        ),
                      );
                    },
                  ),
                  body: cubit.screens[cubit.currentIndex],
                  appBar: null,
                  floatingActionButtonLocation:
                      FloatingActionButtonLocation.centerDocked,
                  floatingActionButton: CacheHelper.getData('role') == 2
                      ? FloatingActionButton(
                          elevation: 7,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CreatePost(
                                    // userImage: cubit.profile!.data!.imageName!,
                                    // username: cubit.profile!.data!.fullName!,
                                    ),
                              ),
                            );
                          },
                          child: const Icon(
                            Icons.hive,
                          ),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
