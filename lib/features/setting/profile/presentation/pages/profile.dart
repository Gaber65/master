import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:iconly/iconly.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/main_basic/main_basic.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/resources/strings_manager.dart';
import 'package:squeak/core/resources/values_manager.dart';
import 'package:squeak/core/service/service_locator.dart';
import 'package:squeak/core/widgets/text_btn.dart';
import 'package:squeak/features/authentication/login/presentation/controller/cubit/login_cubit.dart';
import 'package:squeak/features/authentication/login/presentation/pages/login.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/setting/update_profile/data/model/find_pet_by_owner_id_model.dart';
import 'package:squeak/features/setting/update_profile/domain/entities/find_pet_by_owner_id_data.dart';
import 'package:squeak/main.dart';
import 'package:widget_circular_animator/widget_circular_animator.dart';

import '../../../../../core/network/end-points.dart';
import '../../../../../core/resources/constants_manager.dart';

import '../../../../../generated/l10n.dart';
import '../../../../availability/presentation/page/appointments/doctor_appointment.dart';
import '../../../../layout/presentation/controller/Home_cubit/squeak_state.dart';
import '../../../../layout/presentation/screens/clinic/add_clinic/add_clinic.dart';
import '../../../update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import '../../../update_profile/presentation/widgets/build_update_profile.dart';
import 'contact_us.dart';
import 'doctor_posts.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SqueakCubit, SqueakState>(
      listener: (context, state) {},
      builder: (context, state) {
        var cubit = SqueakCubit.get(context);
        return Scaffold(
          appBar: AppBar(
            centerTitle:
                (CacheHelper.getData('ios-platform')) == true ? false : true,
            // titleSpacing: 4,
            backgroundColor: (CacheHelper.getData('isDark')) == true
                ? ColorManager.editScreenTextFieldBaseColor
                : ColorManager.sWhite,
            automaticallyImplyLeading: false,
            title: Text(S.of(context).profile,
                style: (CacheHelper.getData('isDark')) == true
                    ? headLine.copyWith(color: ColorManager.sWhite)
                    : headLine),
            actions: [
              Shimmer.fromColors(
                loop: (CacheHelper.getData('isDark')) == true ? 0 : 1,
                period: const Duration(seconds: 3),
                direction:
                    isArabic() ? ShimmerDirection.rtl : ShimmerDirection.ltr,
                baseColor: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.profileBaseBlueColors
                    : ColorManager.profileScreenRed,
                highlightColor: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.profileScreenShin
                    : ColorManager.profileScreenRed,
                child: Row(
                  children: [
                    const Icon(
                      IconlyBold.edit,
                      color: appColorBtn,
                    ),
                    MyTextButton(
                      onPressed: () {
                        // print(cubit.profile!.data!.phone);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BuildUpdateProfile(
                              model: cubit.profile!,
                            ),
                          ),
                        );
                      },
                      text: S.of(context).edit,
                      colors: ColorManager.lightRed,
                    ),
                  ],
                ),
              )
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(
              AppPadding.p10,
            ),
            child: ListView(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              children: [
                Container(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.editScreenTextFieldBaseColor
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        (state is SqueakUpdateProfilelaodingUpdated)
                            ? Center(
                                child: WidgetCircularAnimator(
                                  size: 100,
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
                                      size: 40,
                                    ),
                                  ),
                                ),
                              )
                            : (CacheHelper.getData('ImageActive') == null)
                                ? CircleAvatar(
                                    radius: 52,
                                    backgroundColor:
                                        (CacheHelper.getData('isDark')) == true
                                            ? ColorManager.profileBaseBlueColors
                                            : ColorManager.sWhite,
                                    child: CircleAvatar(
                                      radius: 50,
                                      backgroundColor: Theme.of(context)
                                          .scaffoldBackgroundColor,
                                      backgroundImage: (cubit.profile != null)
                                          ? CachedNetworkImageProvider(
                                              '$imageUrl${cubit.profile!.data!.imageName}')
                                          : const CachedNetworkImageProvider(
                                              "$imageUrl"
                                              "420231014064959544.png"),
                                    ),
                                  )
                                : CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Theme.of(context)
                                        .scaffoldBackgroundColor,
                                    backgroundImage: CachedNetworkImageProvider(
                                        '$imageUrl${CacheHelper.getData('ImageActive')}')),
                        const SizedBox(
                          width: 12,
                        ),
                        //first row (img + name + change)
                        Expanded(
                          child: Text(
                            CacheHelper.getData('name') ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: line1.copyWith(
                                fontSize: 19,
                                fontFamily: 'bold',
                                color: (CacheHelper.getData('isDark')) == true
                                    ? ColorManager.sWhite
                                    : ColorManager.black_87),
                          ),
                        ),
                        // const Spacer(),
                        IconButton(
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.sWhite
                              : ColorManager.bBlack,
                          onPressed: () {
                            cubit.addUserToProfile();
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              // Allow the sheet to expand to full height
                              builder: (BuildContext context) {
                                if (cubit.ownerPetsEntities!.data!.isNotEmpty) {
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
                                        height:
                                            MediaQuery.of(context).size.height *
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
                                              .ownerPetsEntities!.data!.length,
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
                                        height:
                                            MediaQuery.of(context).size.height *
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
                          icon: Container(
                            decoration: const BoxDecoration(
                                color: ColorManager.sWhite,
                                shape: BoxShape.circle),
                            child: Icon(
                              Icons.change_circle_rounded,
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.profileBaseBlueColors
                                  : ColorManager.bBlack,
                              size: 25,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),
                // Activity  => for doctor
                if (CacheHelper.getData('role') == 2)
                  Card(
                    color: (CacheHelper.getData('isDark')) == true
                        ? ColorManager.profileBaseBlackColor
                        : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileBaseBlackColor
                            : backgroundColor,
                        child: Icon(Icons.post_add_outlined,
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.sWhite
                                : ColorManager.lightRed),
                      ),
                      title: Text(isArabic() ? 'الانشطه' : 'Activity ',
                          style: profileScreenTaps.copyWith(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.sWhite
                                  : ColorManager.black_87)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DoctorPost(),
                          ),
                        );
                      },
                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                    ),
                  ),
                if ((CacheHelper.getData('isDark')) == true &&
                    CacheHelper.getData('role') == 2)
                  const Divider(
                    endIndent: 20,
                    indent: 20,
                  ),

                //+service => for doctor
                if (CacheHelper.getData('role') == 2)
                  Card(
                    color: (CacheHelper.getData('isDark')) == true
                        ? ColorManager.profileBaseBlackColor
                        : null,
                    child: ListTile(
                      leading: CircleAvatar(
                          backgroundColor:
                              (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.profileBaseBlackColor
                                  : backgroundColor,
                          child: Icon(
                            IconlyLight.category,
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.sWhite
                                : ColorManager.lightRed,
                          )),
                      title: Text(S.of(context).addPetService,
                          style: profileScreenTaps.copyWith(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.sWhite
                                  : ColorManager.black_87)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AddClinic(),
                          ),
                        );
                      },
                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                    ),
                  ),
                if ((CacheHelper.getData('isDark')) == true &&
                    CacheHelper.getData('role') == 2)
                  const Divider(
                    endIndent: 20,
                    indent: 20,
                  ),

                //Invite Friend
                Card(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.profileBaseBlackColor
                      : null,
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileBaseBlackColor
                            : backgroundColor,
                        child: Icon(
                          Icons.share,
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.sWhite
                              : ColorManager.lightRed,
                        )),
                    title: Text(S.of(context).inviteFriends,
                        style: profileScreenTaps.copyWith(
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.sWhite
                                : ColorManager.black_87)),
                    onTap: () {
                      Share.share("http://veticareapp.com/share");
                    },
                    trailing: const Icon(
                      Icons.chevron_right,
                    ),
                  ),
                ),
                if ((CacheHelper.getData('isDark')) == true)
                  const Divider(
                    endIndent: 20,
                    indent: 20,
                  ),

                //Dark Mode
                Card(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.profileBaseBlackColor
                      : null,
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileBaseBlackColor
                            : backgroundColor,
                        child: Icon(
                          BreedsTypeCubit.get(context).isDark
                              ? Icons.dark_mode_outlined
                              : Icons.light_mode_outlined,
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.sWhite
                              : ColorManager.lightRed,
                        )),
                    title: Text(
                      S.of(context).darkMode,
                      style: profileScreenTaps.copyWith(
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.sWhite
                              : ColorManager.black_87),
                    ),
                    trailing: Switch(
                      activeTrackColor: ColorManager.profileBaseBlueColors,
                      activeColor: ColorManager.sWhite,
                      value: BreedsTypeCubit.get(context).isDark,
                      onChanged: (value) {
                        // context.read<BreedsTypeCubit>().changeAppMode();
                        BreedsTypeCubit.get(context).changeAppMode();
                      },
                    ),
                  ),
                ),
                if ((CacheHelper.getData('isDark')) == true)
                  const Divider(
                    endIndent: 20,
                    indent: 20,
                  ),

                //Language Mode
                Card(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.profileBaseBlackColor
                      : null,
                  child: PopupMenuButton<int>(
                    onCanceled: () {
                      Navigator.of(context);
                    },
                    itemBuilder: (context) {
                      return [
                        PopupMenuItem(
                          value: 1,
                          onTap: () {
                            BreedsTypeCubit.get(context)
                                .changeAppLang(langMode: 'ar');
                            print(BreedsTypeCubit.get(context).language);
                          },
                          child: const Text(
                            'اللغة العربية',
                          ),
                        ),
                        PopupMenuItem(
                          value: 2,
                          onTap: () {
                            BreedsTypeCubit.get(context)
                                .changeAppLang(langMode: 'en');
                            print(BreedsTypeCubit.get(context).language);
                          },
                          child: const Text(
                            'English language',
                          ),
                        ),
                      ];
                    },
                    child: ListTile(
                        leading: CircleAvatar(
                            backgroundColor:
                                (CacheHelper.getData('isDark')) == true
                                    ? ColorManager.profileBaseBlackColor
                                    : backgroundColor,
                            child: Icon(
                              Icons.language,
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.sWhite
                                  : ColorManager.lightRed,
                            )),
                        title: Text(S.of(context).langMode,
                            style: profileScreenTaps.copyWith(
                                color: (CacheHelper.getData('isDark')) == true
                                    ? ColorManager.sWhite
                                    : ColorManager.black_87)),
                        trailing: PopupMenuButton<int>(
                          onCanceled: () {
                            Navigator.of(context);
                          },
                          itemBuilder: (context) {
                            return [
                              PopupMenuItem(
                                value: 1,
                                onTap: () {
                                  BreedsTypeCubit.get(context)
                                      .changeAppLang(langMode: 'ar');
                                  print(BreedsTypeCubit.get(context).language);
                                },
                                child: const Text(
                                  'اللغة العربية',
                                ),
                              ),
                              PopupMenuItem(
                                value: 2,
                                onTap: () {
                                  BreedsTypeCubit.get(context)
                                      .changeAppLang(langMode: 'en');
                                  print(BreedsTypeCubit.get(context).language);
                                },
                                child: const Text(
                                  'English language',
                                ),
                              ),
                            ];
                          },
                          icon: const Icon(
                            Icons.chevron_right,
                          ),
                          offset: const Offset(0, 20),
                        )),
                  ),
                ),
                if ((CacheHelper.getData('isDark')) == true &&
                    CacheHelper.getData('role') == 2)
                  const Divider(
                    endIndent: 20,
                    indent: 20,
                  ),

                //Your Appointment => for doctor
                if (CacheHelper.getData('role') == 2)
                  Card(
                    color: (CacheHelper.getData('isDark')) == true
                        ? ColorManager.profileBaseBlackColor
                        : null,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileBaseBlackColor
                            : backgroundColor,
                        child: Icon(
                          Icons.av_timer,
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.sWhite
                              : ColorManager.lightRed,
                        ),
                      ),
                      title: Text(
                        S.of(context).yourAppointments,
                        style: profileScreenTaps.copyWith(
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.sWhite
                                : ColorManager.black_87),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            // cat 1
                            builder: (context) => const DoctorAppointment(),
                          ),
                        );
                      },
                      trailing: const Icon(
                        Icons.chevron_right,
                      ),
                    ),
                  ),
                if ((CacheHelper.getData('isDark')) == true)
                  const Divider(
                    endIndent: 20,
                    indent: 20,
                  ),

                // Support
                Card(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.profileBaseBlackColor
                      : null,
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileBaseBlackColor
                            : backgroundColor,
                        child: Icon(
                          Icons.help_outline,
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.sWhite
                              : ColorManager.lightRed,
                        )),
                    title: Text(
                      S.of(context).help,
                      style: profileScreenTaps.copyWith(
                          color: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.sWhite
                              : ColorManager.black_87),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          // cat 1
                          builder: (context) => ContactUsScreen(),
                        ),
                      );
                    },
                    trailing: const Icon(
                      Icons.chevron_right,
                    ),
                  ),
                ),
                // Card(
                // color:  (CacheHelper.getData('isDark')) == true
                //     ? ColorManager.gGrey
                //     :null,
                //   child: ListTile(
                //     leading: const CircleAvatar(
                //         backgroundColor: backgroundColor,
                //         child: Icon(
                //           Icons.settings_outlined,
                //           color: ColorManager.lightRed,
                //         )),
                //     title: const Text(
                //       AppStrings.settings,
                //     ),
                //     onTap: () {},
                //     trailing: const Icon(
                //       Icons.chevron_right,
                //     ),
                //   ),
                // ),
                if ((CacheHelper.getData('isDark')) == true)
                  const Divider(
                    endIndent: 20,
                    indent: 20,
                  ),

                // Sign Out
                Card(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.editScreenTextFieldBaseColor
                      : null,
                  child: ListTile(
                    leading: CircleAvatar(
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileBaseBlackColor
                            : backgroundColor,
                        child: Icon(
                          IconlyLight.logout,
                          color: ColorManager.lightRed2,
                        )),
                    title: Text(S.of(context).signOut,
                        style: profileScreenTaps.copyWith(
                            fontFamily: 'regular',
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.lightRed2
                                : ColorManager.lightRed2)),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return AlertDialog(
                            backgroundColor:
                                (CacheHelper.getData('isDark')) == true
                                    ? ColorManager.myPetsBaseBlackColor
                                    : ColorManager.sWhite,
                            title: Text(S.of(context).signOut),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(S.of(context).signOutConfirmation),
                              ],
                            ),
                            actions: <Widget>[
                              SizedBox(
                                width: 150,
                                child: ElevatedButton(
                                  onPressed: () async {

                                    Constants().signOut(context);

                                    Navigator.of(context).pop(false);
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => LoginScreen(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    backgroundColor:
                                        Colors.red.shade100.withOpacity(.4),
                                    elevation: 0,
                                    shape: (RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    )),
                                  ),
                                  child: Text(
                                    S.of(context).signOutConfirm,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 150,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(false);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.green,
                                    backgroundColor:
                                        Colors.green.shade100.withOpacity(.4),
                                    elevation: 0,
                                    shape: (RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    )),
                                  ),
                                  child: Text(
                                    S.of(context).signOutStayLoggedIn,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                      // Fluttertoast.showToast(msg: S.of(context).signOutSuccessfully,backgroundColor: ColorManager.gGrey,);
                    },
                    // trailing: (CacheHelper.getData('isDark')) == true
                    //     ? null
                    //     : const Icon(
                    //         Icons.chevron_right,
                    //       ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.20,
                ),
                Center(
                    child: Text(
                  '${S.of(context).versionNumber} ${squeakAppVersion.toString()}',
                ))
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget buildDropDownSpeciesTest(PetsData pets, context, SqueakCubit cubit) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Container(
      width: MediaQuery.of(context).size.width / 3,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.circular(8),
        color: !BreedsTypeCubit.get(context).isDark
            ? Colors.black12
            : Colors.white10,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          cubit.breakLoadingAfterUpdated(context, pets);
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage('$imageUrl${pets.imageName}'),
              ),
              const SizedBox(
                width: 10,
              ),
              Text(
                pets.petName,
                style: FontStyle().textStyle(context: context),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
