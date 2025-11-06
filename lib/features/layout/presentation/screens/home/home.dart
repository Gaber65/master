import 'dart:convert';

import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:iconly/iconly.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/themes/colors.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/components/hub_connection.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/core/widgets/toast_state.dart';
import 'package:squeak/features/layout/domain/entites/clinic/all_clinics_entities.dart';
import 'package:squeak/features/layout/domain/entites/clinic/speciality_entities.dart';
import 'package:squeak/features/layout/layout.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_state.dart';
import 'package:squeak/features/layout/presentation/components/search.dart';
import 'package:squeak/features/layout/presentation/controller/post_cubit/post_cubit.dart';
import 'package:squeak/features/layout/presentation/screens/home/reaction_Screen.dart';
import 'package:squeak/features/social_media/presentation/controller/phone_cubit/phone_cubit.dart';
import 'package:squeak/features/social_media/presentation/screens/phone_verify/phone_number.dart';
import 'package:squeak/main.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:widget_circular_animator/widget_circular_animator.dart';
import '../../../../../core/main_basic/main_basic.dart';
import '../../../../../core/network/end-points.dart';
import '../../../../../core/resources/color_manager.dart';
import '../../../../../core/resources/strings_manager.dart';
import '../../../../../core/service/service_locator.dart';
import '../../../../../core/widgets/video_detail.dart';
import '../../../../../generated/l10n.dart';
import '../../../../setting/profile/presentation/pages/profile.dart';
import '../../../../setting/update_profile/domain/entities/find_pet_by_owner_id_data.dart';
import '../../../data/models/get_doctor_post_model.dart';
import '../../../domain/entites/post/create_post_entites.dart';
import '../../../../comment/presentation/pages/comment.dart';
import '../../../domain/entites/post/get_doctor_post_entitites.dart';
import '../../components/image_post_detail.dart';
import '../../components/notificationPage.dart';
import '../../controller/notification_cubit/notification_cubit.dart';
import '../clinic/clinic_cubit/clinic_cubit.dart';
import 'edit_post.dart';

// enhance behavior one time appear
bool _flag = true;

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController searchController = TextEditingController();
  FocusNode searchFocusNode = FocusNode();
  var token;
  @override
  void initState() {
    Firebase.initializeApp().whenComplete(() async {
      token = await FirebaseMessaging.instance.getToken();
      print('=====================');
      print('FCM token =\n$token');
    });
    super.initState();
    ClinicCubit.get(context).geMyFollowerClinic();

    //update
    if (_flag) {
      _flag = false;
      if (CacheHelper.getData('version') != null) {
        if (int.parse(CacheHelper.getData('version')) >
            double.parse(squeakAppVersion)) {
          Future.delayed(Duration.zero, () {
            showDialog(
              barrierDismissible: false,
              context: context,
              builder: (BuildContext context) {
                return WillPopScope(
                  onWillPop: () async => false,
                  child: AlertDialog(
                    backgroundColor: CacheHelper.getData('isDark') == true
                        ? ColorManager.followersBaseBlackColor
                        : null,
                    title: Text(
                      S.of(context).updateVersionModuleTitle,
                      style: TextStyle(
                        color: CacheHelper.getData('isDark') == true
                            ? ColorManager.sWhite
                            : ColorManager.sBlack,
                        fontSize: 24,
                        fontFamily: 'bold',
                      ),
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(S.of(context).updateVersionModuleContent,
                              style: const TextStyle(
                                fontFamily: 'semi-bold',
                                fontSize: 16,
                              )),
                        ),
                      ],
                    ),
                    actions: <Widget>[
                      if ((CacheHelper.getData('forceToUpdate')) as bool)
                        //ignore button
                        SizedBox(
                          width: 150,
                          child: ElevatedButton(
                            onPressed: () async {
                              Navigator.of(context).pop(false);
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.blueAccent,
                              backgroundColor: Colors.transparent,
                              elevation: 0,
                              shape: (RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              )),
                            ),
                            child: Text(
                              S.of(context).updateVersionModuleButtonIgnore,
                            ),
                          ),
                        ),
                      if ((CacheHelper.getData('forceToUpdate')) as bool)
                        //later button
                        SizedBox(
                          width: 150,
                          child: ElevatedButton(
                            onPressed: () async {
                              Navigator.of(context).pop(false);
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.blueAccent,
                              backgroundColor: Colors.transparent,
                              elevation: 0,
                              shape: (RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              )),
                            ),
                            child: Text(
                              S.of(context).updateVersionModuleButtonLater,
                            ),
                          ),
                        ),
                      //update now button
                      SizedBox(
                        width: 150,
                        child: ElevatedButton(
                          onPressed: () {
                            launchUrl(
                                Uri.parse('https://veticareapp.com/share'));
                          },
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.blueAccent,
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            shape: (RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            )),
                          ),
                          child: Text(
                            S.of(context).updateVersionModuleButtonUpdateNow,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          });
        }
      }
    }
    if (mounted) {
      PostCubit.get(context).userPostsModel.clear();
      PostCubit.get(context).allPostUserPageNumber = 1;
      PostCubit.get(context).getAllUserPost().then((value) {
        if (mounted) {
          // Check mounted before accessing context
          if (PostCubit.get(context).userPostsModel.isEmpty) {
            PostCubit.get(context).userPosts.clear();
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<NotificationCubit>()..getNotification(),
      child: BlocConsumer<PostCubit, PostState>(
        listener: (context, state) {},
        builder: (context, state) {
          return Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: CacheHelper.getData('isDark') == true
                ? ColorManager.homeBaseBlackColor
                : null,
            appBar: AppBar(
              backgroundColor: CacheHelper.getData('isDark') == true
                  ? ColorManager.homeBaseBlackColor
                  : null,
              automaticallyImplyLeading: false,
              centerTitle: false,
              actions: [
                //search button
                IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SearchScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      IconlyLight.search,
                    )),
                //notification button
                BlocConsumer<NotificationCubit, NotificationState>(
                  listener: (context, state) {
                    // TODO: implement listener
                  },
                  builder: (context, state) {
                    var notificationCubit = NotificationCubit.get(context);
                    return ValueListenableBuilder(
                      valueListenable: notificationCounter,
                      builder: (context, value, child) => IconButton(
                        iconSize: 32,
                        onPressed: () {
                          CacheHelper.remove('oneCountNotificationDisplay');
                          print(CacheHelper.getData(
                              'oneCountNotificationDisplay'));
                          notificationCounter.value = false;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationScreen(),
                            ),
                          );
                        },
                        icon: Stack(
                          children: [
                            const Icon(IconlyLight.notification),
                            if (CacheHelper.getData(
                                        'oneCountNotificationDisplay') ==
                                    true ||
                                value == true)
                              Positioned(
                                right: 0,
                                top: 0,

                                child: CircleAvatar(
                                    backgroundColor: Colors.red,
                                    radius: 10,
                                    child: state is GetNotificationSuccess
                                        ? Text(
                                            // '0',
                                            '${notificationCubit.notificationModel!.data!.count}',
                                            style: const TextStyle(
                                                fontSize: 10,
                                                fontFamily: 'bold'),
                                            textAlign: TextAlign.center,
                                          )
                                        : SizedBox.shrink()),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              ],
              title: BlocConsumer<SqueakCubit, SqueakState>(
                listener: (context, state) {
                  // TODO: implement listener
                },
                builder: (context, state) {
                  var cubit = SqueakCubit.get(context);
                  return (state is SqueakUpdateProfilelaodingUpdated)
                      ? Container(
                          decoration: const BoxDecoration(boxShadow: [
                            BoxShadow(
                              color: ColorManager.myPetsShadowLightColor,
                              blurRadius: 15,
                              offset: Offset(-4, -4),
                              spreadRadius: 1,
                            ),
                            BoxShadow(
                              color: ColorManager.myPetsShadowDarkColor,
                              blurRadius: 15,
                              offset: Offset(4, 4),
                              spreadRadius: 1,
                            ),
                          ], shape: BoxShape.circle),
                          child: Row(
                            children: [
                              WidgetCircularAnimator(
                                size: 50,
                                innerIconsSize: 3,
                                outerIconsSize: 3,
                                innerAnimation: Curves.easeInOutBack,
                                outerAnimation: Curves.easeInOutBack,
                                innerColor: Colors.deepPurple,
                                outerColor: Colors.orangeAccent,
                                innerAnimationSeconds: 10,
                                outerAnimationSeconds: 10,
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey[200],
                                  ),
                                  child: Icon(
                                    Icons.person_outline,
                                    color: Colors.deepOrange[200],
                                    size: 30,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : (CacheHelper.getData('ImageActive') == true)
                          ? InkWell(
                              onTap: () {
                                cubit.addUserToProfile();
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  // Allow the sheet to expand to full height
                                  builder: (BuildContext context) {
                                    if (cubit
                                        .ownerPetsEntities!.data!.isNotEmpty) {
                                      return SingleChildScrollView(
                                        // Wrap the content in a SingleChildScrollView for scrolling
                                        child: Container(
                                          padding: EdgeInsets.only(
                                            bottom: MediaQuery.of(context)
                                                .viewInsets
                                                .bottom,
                                          ),
                                          child: SizedBox(
                                            // Use SizedBox to limit the height
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .height *
                                                0.4,
                                            // Adjust the fraction to control the height
                                            child: ListView.builder(
                                              itemBuilder: (context, index) {
                                                return buildDropDownSpeciesTest(
                                                  cubit.ownerPetsEntities!
                                                      .data![index],
                                                  context,
                                                  cubit,
                                                );
                                              },
                                              itemCount: cubit
                                                  .ownerPetsEntities!
                                                  .data!
                                                  .length,
                                            ),
                                          ),
                                        ),
                                      );
                                    } else {
                                      return Container(
                                        padding: EdgeInsets.only(
                                          bottom: MediaQuery.of(context)
                                              .viewInsets
                                              .bottom,
                                        ),
                                        child: SizedBox(
                                            // Use SizedBox to limit the height
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .height *
                                                0.5,
                                            // Adjust the fraction to control the height
                                            child: Center(
                                              child: Image.network(
                                                  'https://img.freepik.com/free-vector/no-data-concept-illustration_114360-536.jpg?w=740&t=st=1711500004~exp=1711500604~hmac=a8caa2ffe35a9993e4130c9c1d9786c949807796be4d6794519bcbe59997601f'),
                                            )),
                                      );
                                    }
                                  },
                                );
                              },
                              child: CircleAvatar(
                                radius: 22,
                                backgroundColor:
                                    Theme.of(context).scaffoldBackgroundColor,
                                backgroundImage: CachedNetworkImageProvider(
                                    '$imageUrl${CacheHelper.getData('ImageActive')}'),
                              ),
                            )
                          : Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: InkWell(
                                onTap: () {
                                  cubit.addUserToProfile();
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    // Allow the sheet to expand to full height
                                    builder: (BuildContext context) {
                                      if (cubit.ownerPetsEntities!.data!
                                          .isNotEmpty) {
                                        return SingleChildScrollView(
                                          // Wrap the content in a SingleChildScrollView for scrolling
                                          child: Container(
                                            padding: EdgeInsets.only(
                                              bottom: MediaQuery.of(context)
                                                  .viewInsets
                                                  .bottom,
                                            ),
                                            child: SizedBox(
                                              // Use SizedBox to limit the height
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.4,
                                              // Adjust the fraction to control the height
                                              child: ListView.builder(
                                                itemBuilder: (context, index) {
                                                  return buildDropDownSpeciesTest(
                                                    cubit.ownerPetsEntities!
                                                        .data![index],
                                                    context,
                                                    cubit,
                                                  );
                                                },
                                                itemCount: cubit
                                                    .ownerPetsEntities!
                                                    .data!
                                                    .length,
                                              ),
                                            ),
                                          ),
                                        );
                                      } else {
                                        return Container(
                                          padding: EdgeInsets.only(
                                            bottom: MediaQuery.of(context)
                                                .viewInsets
                                                .bottom,
                                          ),
                                          child: SizedBox(
                                              // Use SizedBox to limit the height
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.5,
                                              // Adjust the fraction to control the height
                                              child: Center(
                                                child: Image.network(
                                                    'https://img.freepik.com/free-vector/no-data-concept-illustration_114360-536.jpg?w=740&t=st=1711500004~exp=1711500604~hmac=a8caa2ffe35a9993e4130c9c1d9786c949807796be4d6794519bcbe59997601f'),
                                              )),
                                        );
                                      }
                                    },
                                  );
                                },
                                child: CircleAvatar(
                                  radius: 22,
                                  backgroundColor:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  backgroundImage: (cubit.profile != null)
                                      ? CachedNetworkImageProvider(
                                          '$imageUrl${cubit.profile!.data!.imageName}')
                                      : const CachedNetworkImageProvider(
                                          "$imageUrl"
                                          "420231014064959544.png"),
                                ),
                              ),
                            );
                },
              ),
            ),
            body: BlocConsumer<PostCubit, PostState>(
              listener: (context, state) {},
              builder: (context, state) {
                var cubit = PostCubit.get(context);
                if (cubit.condationPost == null) {
                  //shimmer
                  if (CacheHelper.getData('postsResult') == null) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        await cubit.handleRefresh();
                      },
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Column(
                            children: [
                              if (cubit.handleRefreshBool == true)
                                const RefreshProgressIndicator(),
                              FadeIn(
                                duration: const Duration(milliseconds: 400),
                                child: Shimmer.fromColors(
                                  baseColor: Colors.grey.shade700,
                                  highlightColor: Colors.grey.shade600,
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, index) {
                                      return const Padding(
                                        padding: EdgeInsets.all(12.0),
                                        child: Card(
                                          clipBehavior:
                                              Clip.antiAliasWithSaveLayer,
                                          elevation: 5.0,
                                          margin: EdgeInsets.symmetric(
                                            horizontal: 8.0,
                                          ),
                                          child: SizedBox(
                                            width: double.infinity,
                                            height: 140,
                                          ),
                                        ),
                                      );
                                    },
                                    itemCount: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  //data from cache
                  else {
                    String jasonToString = CacheHelper.getData('postsResult');
                    PostDoctorModel postDoctorDataModel =
                        PostDoctorModel.fromJson(json.decode(jasonToString));

                    return NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.pixels ==
                                notification.metrics.maxScrollExtent &&
                            notification is ScrollUpdateNotification) {
                          PostCubit.get(context)
                              .getAllUserPost(pagination: true);
                        }

                        return true;
                      },
                      child: RefreshIndicator(
                        onRefresh: () async {
                          await cubit.handleRefresh();
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (cubit.handleRefreshBool == true)
                              const RefreshProgressIndicator(),
                            if (postDoctorDataModel.data!.getPost.isNotEmpty)
                              Expanded(
                                child: ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 15),
                                  physics: const BouncingScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return BuildPostItem(
                                      postItem: postDoctorDataModel
                                          .data!.getPost[index],
                                      clinicPost: postDoctorDataModel
                                          .data!.getPost[index].clinicPost!,
                                    );
                                  },
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(
                                    height: 12,
                                  ),
                                  itemCount:
                                      postDoctorDataModel.data!.getPost.length,
                                  shrinkWrap: true,
                                ),
                              ),
                            //custom img
                            if (postDoctorDataModel.data!.getPost.isEmpty)
                              Expanded(
                                child: Container(
                                  width: MediaQuery.of(context).size.width,
                                  // height: MediaQuery.of(context).size.height,
                                  decoration: const BoxDecoration(

                                      // color: Colors.blueGrey
                                      ),

                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: SvgPicture.asset(
                                            'assets/images/beige simple vet clinic.svg'),
                                      ),
                                      BlocConsumer<ClinicCubit, ClinicState>(
                                        listener: (context, state) {
                                          if (state
                                              is SqueakFollowSuccessState) {
                                            if (state
                                                .allClinicEntities.success) {
                                              Navigator.pushAndRemoveUntil(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const LayoutScreen(),
                                                ),
                                                (route) => false,
                                              );
                                            } else {
                                              showTopSnackBar(
                                                Overlay.of(context),
                                                CustomSnackBar.info(
                                                  backgroundColor:
                                                      Colors.amber.shade300,
                                                  icon: const Icon(
                                                    Icons.info_outline,
                                                    color: Colors.white,
                                                    size: 90,
                                                  ),
                                                  message: state
                                                      .allClinicEntities
                                                      .message,
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        builder: (context, state) {
                                          var cubit = ClinicCubit.get(context);
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              //padding
                                              SizedBox(
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .height *
                                                    0.20,
                                              ),

                                              const SizedBox(
                                                height: 25,
                                              ),
                                              //search text FormField
                                              Center(
                                                child: Container(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.79,
                                                  child: TextFormField(
                                                    onFieldSubmitted: (value) {
                                                      print(value);
                                                      searchFocusNode.unfocus();
                                                      cubit.getAllClinics(
                                                          clinicName:
                                                              searchController
                                                                  .text);
                                                    },
                                                    controller:
                                                        searchController,
                                                    focusNode: searchFocusNode,
                                                    maxLines: 1,
                                                    cursorColor: (CacheHelper
                                                                .getData(
                                                                    'isDark')) ==
                                                            true
                                                        ? ColorManager
                                                            .editScreenBaseBlueColors
                                                        : ColorManager.sWhite,
                                                    style: TextStyle(
                                                        color: (CacheHelper.getData(
                                                                    'isDark')) ==
                                                                true
                                                            ? ColorManager
                                                                .sWhite
                                                            : ColorManager
                                                                .black_87),
                                                    decoration: InputDecoration(
                                                      hintStyle:
                                                          const TextStyle(
                                                              color:
                                                                  ColorManager
                                                                      .sBlack),
                                                      fillColor: Colors.white,
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          36)),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          36)),
                                                      labelText: S
                                                          .of(context)
                                                          .HomePageSearchText2,
                                                      filled: true,
                                                      suffixIcon: InkWell(
                                                        onTap: () {
                                                          searchFocusNode
                                                              .unfocus();
                                                          cubit.getAllClinics(
                                                              clinicName:
                                                                  searchController
                                                                      .text);
                                                        },
                                                        child: const Icon(
                                                          Icons.search,
                                                          color:
                                                              ColorManager.grey,
                                                          size: 34.0,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              //search button
                                              // Row(
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.end,
                                              //   children: [
                                              //     Padding(
                                              //       padding:
                                              //           const EdgeInsets.symmetric(
                                              //               horizontal: 44.0,
                                              //               vertical: 20),
                                              //       child: ElevatedButton(
                                              //           style: ElevatedButton.styleFrom(
                                              //               backgroundColor:
                                              //                   CacheHelper.getData(
                                              //                               'isDark') !=
                                              //                           true
                                              //                       ? ColorManager
                                              //                           .lightRed2
                                              //                       : const Color(
                                              //                           0xffffbc42)),
                                              //           onPressed: () {
                                              //             searchFocusNode.unfocus();
                                              //             cubit.getAllClinics(
                                              //                 clinicName:
                                              //                     searchController
                                              //                         .text);
                                              //           },
                                              //           child: Text(S
                                              //               .of(context)
                                              //               .HomePageSearchText)),
                                              //     )
                                              //   ],
                                              // ),
                                              if (state
                                                  is SqueakGetAllClinicLoadingState)
                                                const CupertinoActivityIndicator(
                                                  radius: 15,
                                                ),
                                              const SizedBox(
                                                height: 80,
                                              ),
                                              if (state
                                                      is SqueakGetAllClinicSuccessState &&
                                                  state.allClinicEntities.data!
                                                      .clinics.isEmpty)
                                                Center(
                                                  child: Material(
                                                    color: Colors.transparent,
                                                    elevation: 9,
                                                    shadowColor: Colors
                                                        .amberAccent.shade100,
                                                    shape: OutlineInputBorder(
                                                      borderSide:
                                                          BorderSide.none,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              120),
                                                      gapPadding: 0,
                                                    ),
                                                    child: const Icon(
                                                      Icons.info,
                                                      color: appColorBtn,
                                                      size: 130,
                                                    ),
                                                  ),
                                                ),
                                              if (state
                                                  is SqueakGetAllClinicSuccessState)
                                                Expanded(
                                                  child: ListView.separated(
                                                    physics:
                                                        const BouncingScrollPhysics(),
                                                    itemBuilder:
                                                        (context, index) {
                                                      return buildDetailsContent(
                                                        state
                                                            .allClinicEntities
                                                            .data!
                                                            .clinics[index],
                                                        cubit,
                                                        state
                                                            .allClinicEntities
                                                            .data!
                                                            .clinics[index]
                                                            .speciality
                                                            .first,
                                                        context,
                                                        index,
                                                      );
                                                    },
                                                    separatorBuilder:
                                                        (context, index) {
                                                      return const SizedBox(
                                                        height: 12,
                                                      );
                                                    },
                                                    itemCount: state
                                                        .allClinicEntities
                                                        .data!
                                                        .clinics
                                                        .length,
                                                  ),
                                                ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }
                }
                //data without cache and empty posts case
                else {
                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels ==
                              notification.metrics.maxScrollExtent &&
                          notification is ScrollUpdateNotification) {
                        PostCubit.get(context).getAllUserPost(pagination: true);
                      }

                      return true;
                    },
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await cubit.handleRefresh();
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Center(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) => Test3(token),
                                ));
                              },
                              child: Text('Get Token'),
                            ),
                          ),
                          if (cubit.handleRefreshBool == true)
                            const RefreshProgressIndicator(),
                          if (cubit.userPosts.isNotEmpty &&
                              cubit.condationPost != null)
                            //start point for change post style 1
                            Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 15),
                                physics: const BouncingScrollPhysics(),
                                itemBuilder: (context, index) {
                                  return BuildPostItem(
                                    postItem:
                                        PostCubit.get(context).userPosts[index],
                                    clinicPost: PostCubit.get(context)
                                        .userPosts[index]
                                        .clinicPost!,
                                  );
                                },
                                separatorBuilder: (context, index) =>
                                    const SizedBox(
                                  height: 12,
                                ),
                                itemCount:
                                    PostCubit.get(context).userPosts.length,
                                shrinkWrap: true,
                              ),
                            ),
                          // empty posts case && Search in Home Page
                          if (cubit.userPosts.isEmpty &&
                              cubit.condationPost != null)
                            Expanded(
                              child: Container(
                                width: MediaQuery.of(context).size.width,
                                // height: MediaQuery.of(context).size.height,
                                decoration: const BoxDecoration(

                                    // color: Colors.blueGrey
                                    ),

                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: SvgPicture.asset(
                                        'assets/images/beige simple vet clinic.svg',
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    BlocConsumer<ClinicCubit, ClinicState>(
                                      listener: (context, state) {
                                        if (state is SqueakFollowSuccessState) {
                                          if (state.allClinicEntities.success) {
                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const LayoutScreen(),
                                              ),
                                              (route) => false,
                                            );
                                          } else {
                                            showTopSnackBar(
                                              Overlay.of(context),
                                              CustomSnackBar.info(
                                                backgroundColor:
                                                    Colors.amber.shade300,
                                                icon: const Icon(
                                                  Icons.info_outline,
                                                  color: Colors.white,
                                                  size: 90,
                                                ),
                                                message: state
                                                    .allClinicEntities.message,
                                              ),
                                            );
                                          }
                                        }
                                        if (state
                                                is SqueakGetAllClinicSuccessState &&
                                            state.allClinicEntities.data!
                                                .clinics.isEmpty) {
                                          Fluttertoast.showToast(
                                              msg:
                                                  'Clinic Not Found: Please check the Code and try again.', // The text to be displayed
                                              toastLength: Toast
                                                  .LENGTH_SHORT, // Duration for which the toast should be displayed
                                              gravity: ToastGravity
                                                  .BOTTOM, // Position of the toast message on the screen
                                              timeInSecForIosWeb:
                                                  2, // Time duration in seconds for iOS/web
                                              backgroundColor: ColorManager
                                                  .gGrey, // Background color of the toast message
                                              textColor: Colors
                                                  .white, // Text color of the toast message
                                              fontSize: 18.0);
                                        }
                                      },
                                      builder: (context, state) {
                                        var cubit = ClinicCubit.get(context);
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            //padding
                                            SizedBox(
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.20,
                                            ),

                                            SizedBox(
                                              height: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.01,
                                            ),
                                            //search text FormField
                                            Center(
                                              child: Container(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.79,
                                                child: TextFormField(
                                                  onFieldSubmitted: (value) {
                                                    print(value);
                                                    searchFocusNode.unfocus();
                                                    cubit.getAllClinics(
                                                        clinicName:
                                                            searchController
                                                                .text);
                                                  },
                                                  controller: searchController,
                                                  focusNode: searchFocusNode,
                                                  maxLines: 1,
                                                  cursorColor: (CacheHelper
                                                              .getData(
                                                                  'isDark')) ==
                                                          true
                                                      ? ColorManager
                                                          .editScreenBaseBlueColors
                                                      : ColorManager.sBlack,
                                                  style: TextStyle(
                                                      color: (CacheHelper.getData(
                                                                  'isDark')) ==
                                                              true
                                                          ? ColorManager.sWhite
                                                          : ColorManager
                                                              .black_87),
                                                  decoration: InputDecoration(
                                                    labelStyle: const TextStyle(
                                                        color: ColorManager
                                                            .sBlack),
                                                    fillColor: Colors.white,
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              36),
                                                      borderSide: BorderSide(
                                                        color: state
                                                                    is SqueakGetAllClinicSuccessState &&
                                                                state
                                                                    .allClinicEntities
                                                                    .data!
                                                                    .clinics
                                                                    .isEmpty
                                                            ? ColorManager
                                                                .lightRed
                                                            : ColorManager
                                                                .sBlack,
                                                      ),
                                                    ),
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              36),
                                                      borderSide: BorderSide(
                                                        color: state
                                                                    is SqueakGetAllClinicSuccessState &&
                                                                state
                                                                    .allClinicEntities
                                                                    .data!
                                                                    .clinics
                                                                    .isEmpty
                                                            ? ColorManager
                                                                .lightRed
                                                            : ColorManager
                                                                .sBlack,
                                                      ),
                                                    ),
                                                    labelText: S
                                                        .of(context)
                                                        .HomePageSearchText2,
                                                    filled: true,
                                                    suffixIcon: InkWell(
                                                      onTap: () {
                                                        searchFocusNode
                                                            .unfocus();
                                                        cubit.getAllClinics(
                                                            clinicName:
                                                                searchController
                                                                    .text);
                                                      },
                                                      child: Icon(
                                                        Icons.search,
                                                        color: state
                                                                    is SqueakGetAllClinicSuccessState &&
                                                                state
                                                                    .allClinicEntities
                                                                    .data!
                                                                    .clinics
                                                                    .isEmpty
                                                            ? ColorManager
                                                                .lightRed
                                                            : ColorManager.grey,
                                                        size: 34.0,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            //search button
                                            // Row(
                                            //   mainAxisAlignment:
                                            //       MainAxisAlignment.end,
                                            //   children: [
                                            //     Padding(
                                            //       padding:
                                            //           const EdgeInsets.symmetric(
                                            //               horizontal: 44.0,
                                            //               vertical: 20),
                                            //       child: ElevatedButton(
                                            //           style: ElevatedButton.styleFrom(
                                            //               backgroundColor:
                                            //                   CacheHelper.getData(
                                            //                               'isDark') !=
                                            //                           true
                                            //                       ? ColorManager
                                            //                           .lightRed2
                                            //                       : const Color(
                                            //                           0xffffbc42)),
                                            //           onPressed: () {
                                            //             searchFocusNode.unfocus();
                                            //             cubit.getAllClinics(
                                            //                 clinicName:
                                            //                     searchController
                                            //                         .text);
                                            //           },
                                            //           child: Text(S
                                            //               .of(context)
                                            //               .HomePageSearchText)),
                                            //     )
                                            //   ],
                                            // ),
                                            if (state
                                                is SqueakGetAllClinicLoadingState)
                                              const CupertinoActivityIndicator(
                                                radius: 15,
                                              ),
                                            // const SizedBox(
                                            //   height: 80,
                                            // ),

                                            // if (state
                                            //         is SqueakGetAllClinicSuccessState &&
                                            //     state.allClinicEntities.data!
                                            //         .clinics.isEmpty)
                                            //   Fluttertoast.showToast(msg: msg)
                                            // const Text(
                                            //   textAlign: TextAlign.center,
                                            //   'Clinic Not Found: Please check the Code and try again.',
                                            //   style: TextStyle(
                                            //       fontSize: 16,
                                            //       color: ColorManager.lightRed,
                                            //       fontWeight: FontWeight.w700),
                                            // ),
                                            if (state
                                                is SqueakGetAllClinicSuccessState)
                                              Expanded(
                                                child: ListView.separated(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 20,
                                                      vertical: 20),
                                                  physics:
                                                      const BouncingScrollPhysics(),
                                                  itemBuilder:
                                                      (context, index) {
                                                    return buildDetailsContent(
                                                      state.allClinicEntities
                                                          .data!.clinics[index],
                                                      cubit,
                                                      state
                                                          .allClinicEntities
                                                          .data!
                                                          .clinics[index]
                                                          .speciality
                                                          .first,
                                                      context,
                                                      index,
                                                    );
                                                  },
                                                  separatorBuilder:
                                                      (context, index) {
                                                    return const SizedBox(
                                                      height: 12,
                                                    );
                                                  },
                                                  itemCount: state
                                                      .allClinicEntities
                                                      .data!
                                                      .clinics
                                                      .length,
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class BuildPostItem extends StatefulWidget {
  const BuildPostItem({
    super.key,
    required this.clinicPost,
    required this.postItem,
  });

  final ClinicPost clinicPost;
  final Posts postItem;

  @override
  State<BuildPostItem> createState() => _BuildPostItemState();
}

class _BuildPostItemState extends State<BuildPostItem> {
  final bool isRTL = false;

  @override
  Widget build(BuildContext context) {
    print('$imageUrl${widget.postItem.video}');
    // container which contains post parts
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      decoration: BoxDecoration(
        boxShadow: CacheHelper.getData('isDark') == true
            ? const [
                BoxShadow(
                  color: ColorManager.myPetsShadowLightColor,
                  blurRadius: 15,
                  offset: Offset(-4, -4),
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: ColorManager.myPetsShadowDarkColor,
                  blurRadius: 15,
                  offset: Offset(4, 4),
                  spreadRadius: 1,
                ),
              ]
            : const [
                BoxShadow(
                  color: borderShadowColor,
                  blurRadius: 20,
                )
              ],
        borderRadius: const BorderRadius.all(
          Radius.circular(12),
        ),
        color: CacheHelper.getData('isDark') == true
            ? ColorManager.homeBaseBlackColor
            : ColorManager.homeWhite,
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      margin: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 8.0,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // head of post (ing + name + time)
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: CacheHelper.getData('isDark') == true
                        ? const [
                            BoxShadow(
                              color: ColorManager.myPetsShadowLightColor,
                              blurRadius: 15,
                              offset: Offset(-4, -4),
                              spreadRadius: 1,
                            ),
                            BoxShadow(
                              color: ColorManager.myPetsShadowDarkColor,
                              blurRadius: 15,
                              offset: Offset(4, 4),
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: CircleAvatar(
                    radius: 30.0,
                    backgroundImage: CachedNetworkImageProvider(
                      '$imageUrl${widget.clinicPost.image}',
                    ),
                  ),
                ),
                const SizedBox(
                  width: 15.0,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.clinicPost.name,
                        style: CacheHelper.getData('isDark') == true
                            ? title1.copyWith(
                                fontSize: 19,
                                color: ColorManager.sWhite,
                              )
                            : title1.copyWith(
                                fontSize: 19,
                              ),
                      ),
                      const SizedBox(
                        width: 5.0,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              (widget.postItem.content),
                              overflow: TextOverflow.ellipsis,
                              style:
                                  Theme.of(context).textTheme.caption?.copyWith(
                                        fontFamily: 'semi-bold',
                                        fontSize: 16,
                                        color: ColorManager.sBlack,
                                        height: 1.4,
                                      ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 15.0,
                ),
              ],
            ),

            const SizedBox(
              height: 20,
            ),
            if (widget.postItem.title.length < 100)
              Text(
                widget.postItem.title,
                style: CacheHelper.getData('isDark') == true
                    ? title2.copyWith(fontSize: 14, color: ColorManager.sWhite)
                    : title2.copyWith(fontSize: 14, color: ColorManager.gGrey),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            const SizedBox(
              height: 12,
            ),
            if (widget.postItem.image != null && widget.postItem.image != '')
              InkWell(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (context) {
                      return ImagePostDetail(
                        image: "$imageUrl${widget.postItem.image}",
                        title: widget.postItem.content,
                      );
                    },
                  ));
                },
                child: Container(
                  height: 250.0,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        "$imageUrl${widget.postItem.image}",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

            if (widget.postItem.video != null && widget.postItem.video != '')
              VideoStringApp(
                video: "$imageUrl${widget.postItem.video}",
              ),
            if (widget.postItem.image != null &&
                widget.postItem.image !=
                    'http://squeak101-001-site1.itempurl.com/postImages')
              const SizedBox(
                height: 12,
              ),
            const SizedBox(
              width: 15.0,
            ),
            //Display reaction and comment count
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   crossAxisAlignment: CrossAxisAlignment.end,
            //   children: [
            //     // reaction count
            //     InkWell(
            //       onTap: () {
            //         Navigator.push(
            //           context,
            //           MaterialPageRoute(
            //               builder: (context) => const ReactionScreen()),
            //         );
            //       },
            //       child: Row(
            //         crossAxisAlignment: CrossAxisAlignment.end,
            //         children: [
            //           Container(
            //             width: MediaQuery.of(context).size.width * 0.08,
            //             child: const Stack(
            //               alignment: Alignment.topLeft,
            //               children: [
            //                 Text(
            //                   '😄',
            //                   style: TextStyle(fontSize: 20),
            //                 ),
            //                 Positioned(
            //                   left: 9,
            //                   child: Text(
            //                     '😔',
            //                     style: TextStyle(fontSize: 20),
            //                   ),
            //                 ),
            //               ],
            //             ),
            //           ),
            //           Text(
            //             '24',
            //             style: Theme.of(context).textTheme.bodyMedium,
            //           ),
            //         ],
            //       ),
            //     ),
            //     //comment count
            //     Row(
            //       children: [
            //         Text('${widget.postItem.numberOfComments} Comment'),
            //       ],
            //     )
            //   ],
            // ),
            const Divider(
              thickness: 1,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommentScreen(
                          postId: widget.postItem.postId,
                          clinicCode: widget.postItem.clinicPost!.code!,
                        ),
                      ),
                    );
                  },
                  // ignore: prefer_const_constructors
                  child: Icon(Icons.chat_bubble_outline),
                ),
                Text(
                  ' ${widget.postItem.numberOfComments}',
                  style: line4.copyWith(
                      color: (CacheHelper.getData('isDark')) == true
                          ? ColorManager.sWhite
                          : ColorManager.sBlack),
                ),
                // const SizedBox(
                //   width: 20,
                // ),
                // Row(
                //   children: [
                //     Stack(
                //       children: [
                //         InkWell(
                //           onTap: () {
                //             setState(() {
                //               _diplayReaction = true;
                //             });
                //           },
                //           child: const Text('😄 7'),
                //         ),
                //       ],
                //     ),
                //     const SizedBox(
                //       width: 10,
                //     ),
                //     const Text('😔 4'),
                //   ],
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildDetailsContent(Clinics entities, ClinicCubit cubit,
    SpecialitiesData specialitiesData, context, index) {
  return Container(
    // margin: const EdgeInsets.symmetric(vertical: 5),
    width: double.infinity,
    // padding: const EdgeInsets.all(10),
    decoration: ShapeDecoration(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      shadows: const [
        BoxShadow(
          color: Color(0x14000000),
          blurRadius: 10,
          offset: Offset(0, 0),
          spreadRadius: 0,
        )
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          child: IconButton(
            onPressed: () {
              cubit.closeButton();
            },
            icon: Image.asset(
              'assets/images/close.png',
              height: 24,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Text(
                    entities.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'bold', fontSize: 15),
                  ),
                  const Spacer(),
                  Text(
                    specialitiesData.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'bold', fontSize: 15),
                  ),
                  const Spacer(),
                  CircleAvatar(
                    backgroundImage: CachedNetworkImageProvider(
                        '$imageUrl${entities.image}'),
                    radius: 20,
                  ),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  const Icon(
                    Icons.location_city,
                    size: 14,
                  ),
                  const SizedBox(
                    width: 2,
                  ),
                  Text(
                    '${entities.location} , ${entities.city}  , ${entities.address} ',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontFamily: 'bold'),
                  ),
                  const Spacer(),
                  CircleAvatar(
                    backgroundColor: Colors.green,
                    radius: 15,
                    child: IconButton(
                      iconSize: 15,
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: Text(S.of(context).followConfirmation),
                              content: Container(
                                width: MediaQuery.of(context).size.width + 100,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          entities.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const Spacer(),
                                        const Spacer(),
                                        CircleAvatar(
                                          backgroundImage:
                                              CachedNetworkImageProvider(
                                                  '$imageUrl${entities.image}'),
                                          radius: 20,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      entities.speciality.first.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontFamily: 'bold', fontSize: 15),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          IconlyLight.location,
                                          size: 14,
                                        ),
                                        const SizedBox(
                                          width: 2,
                                        ),
                                        SizedBox(
                                          width:
                                              MediaQuery.sizeOf(context).width /
                                                  2,
                                          child: Text(
                                            '${entities.location} , ${entities.address} , ${entities.city} ',
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontFamily: 'bold'),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Row(
                                      children: [
                                        const Icon(
                                          IconlyLight.call,
                                          size: 14,
                                        ),
                                        const SizedBox(
                                          width: 2,
                                        ),
                                        const SizedBox(
                                          width: 3,
                                        ),
                                        Text(
                                          entities.phone,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              actions: <Widget>[
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: TextButton(
                                    child: Text(
                                      S.of(context).followConfirmation,
                                      style:
                                          const TextStyle(color: Colors.green),
                                    ),
                                    onPressed: () {
                                      cubit.postFollowClinics(
                                          clinicId: entities.clinicId);
                                      // Subscribe the user to the topic "news".
                                    },
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: Text(
                                    S.of(context).cancelFollow,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      icon: const Icon(Icons.person_add),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class Test3 extends StatelessWidget {
  var token;

  Test3(this.token);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SelectableText(token),
      ),
    );
  }
}
