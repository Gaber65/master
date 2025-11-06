import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/core/resources/values_manager.dart';
import 'package:squeak/core/widgets/national_phone.dart';
import 'package:squeak/features/setting/profile/domain/entities/profile.dart';
import '../../../../../core/network/helper/helper_cubit.dart';
import '../../../../../core/service/service_locator.dart';
import '../../../../../core/widgets/elevated_button.dart';
import '../../../../layout/layout.dart';
import '../../../../layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import '../../../../layout/presentation/controller/Home_cubit/squeak_state.dart';

class BuildUpdateProfile extends StatefulWidget {
  final Profile model;

  const BuildUpdateProfile({
    Key? key,
    required this.model,
  }) : super(key: key);

  @override
  State<BuildUpdateProfile> createState() => _BuildUpdateProfileState();
}

class _BuildUpdateProfileState extends State<BuildUpdateProfile> {
  var formKey = GlobalKey<FormState>();

  var fullName = TextEditingController();
  var phone = TextEditingController();
  var address = TextEditingController();

  String? timeDate;
  int selectID = 1;

  @override
  void initState() {
    fullName.text = widget.model.data!.fullName;
    phone.text = widget.model.data!.phone;
    timeDate = widget.model.data!.birthdate.replaceAll(' 00:00:00', '');
    print(timeDate);
    address.text = widget.model.data!.address;
    selectID = widget.model.data!.gender;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => sl<SqueakCubit>(),
        ),
        BlocProvider(
          create: (context) => sl<HelperCubit>(),
        )
      ],
      child: BlocConsumer<SqueakCubit, SqueakState>(
        listener: (context, state) {
          if (state is SqueakUpdateProfileSuccessState) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const LayoutScreen();
                },
              ),
              (route) => false,
            );
          }

          if (state is SqueakProfileImagePickedSuccessState) {
            HelperCubit.get(context).getGlobalImage(
              file: state.file,
              uploadPlace: UploadPlace().usersImages,
            );
          }
        },
        builder: (context, state) {
          var cubit = SqueakCubit.get(context);

          return Scaffold(
            appBar: AppBar(
              backgroundColor: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenTextFieldBaseColor
                  : ColorManager.sWhite,
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(
                  AppPadding.p20,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlocConsumer<HelperCubit, HelperState>(
                        builder: (context, state) {
                          if (state is ImageHelperLoading) {
                            return const LinearProgressIndicator();
                          } else {
                            return const SizedBox();
                          }
                        },
                        listener: (context, state) {},
                      ),
                      const SizedBox(
                        height: AppSize.s10,
                      ),

                      //image
                      Center(
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 52,
                              backgroundColor:
                                  (CacheHelper.getData('isDark')) == true
                                      ? ColorManager.editScreenBaseBlueColors
                                      : ColorManager.sWhite,
                              child: CircleAvatar(
                                radius: 50,
                                backgroundImage: cubit.profileImage == null
                                    ? CachedNetworkImageProvider(
                                        '$imageUrl${widget.model.data!.imageName}',
                                      ) as ImageProvider
                                    : FileImage(cubit.profileImage!),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: 15,
                              ),
                              child: CircleAvatar(
                                radius: 15,
                                child: IconButton(
                                  icon: const Icon(Icons.camera_alt_outlined),
                                  iconSize: 15,
                                  onPressed: () {
                                    cubit.getProfileImage().then((value) {
                                      print(
                                          '=============================== response ============================');
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: AppSize.s20,
                      ),
                      //name TextFormField
                      TextFormField(
                        style: TextStyle(
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.sWhite
                                : ColorManager.black_87),
                        controller: fullName,
                        focusNode: FocusNode(),
                        maxLines: 1,
                        cursorColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.editScreenBaseBlueColors
                            : ColorManager.sWhite,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 15, horizontal: 30.0),
                          fillColor: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.editScreenTextFieldBaseColor
                              : ColorManager.sWhite,
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenBaseBlueColors
                                  : ColorManager.editScreenRed,
                            ),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenBaseBlueColors
                                  : ColorManager.editScreenRed,
                            ),
                          ),
                          filled: true,
                          suffixIcon: Icon(
                            Icons.person,
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.editScreenBaseBlueColors
                                : ColorManager.editScreenRed,
                            size: 22.0,
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: AppSize.s20,
                      ),
                      const SizedBox(
                        height: AppSize.s20,
                      ),
                      // phone number field
                      IntlPhoneNumber(
                        controller: phone,
                      ),
                      const SizedBox(
                        height: AppSize.s20,
                      ),
                      //location TextField
                      TextFormField(
                        controller: address,
                        focusNode: FocusNode(),
                        maxLines: 1,
                        cursorColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.editScreenBaseBlueColors
                            : ColorManager.sWhite,
                        style: TextStyle(
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.sWhite
                                : ColorManager.black_87),
                        decoration: InputDecoration(
                          fillColor: (CacheHelper.getData('isDark')) == true
                              ? ColorManager.editScreenTextFieldBaseColor
                              : ColorManager.sWhite,
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenBaseBlueColors
                                  : ColorManager.editScreenRed,
                            ),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenBaseBlueColors
                                  : ColorManager.editScreenRed,
                            ),
                          ),
                          hintText: 'Address',
                          filled: true,
                          suffixIcon: Icon(
                            Icons.location_on_sharp,
                            color: (CacheHelper.getData('isDark')) == true
                                ? ColorManager.editScreenBaseBlueColors
                                : ColorManager.editScreenRed,
                            size: 22.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const SizedBox(
                        height: AppSize.s20,
                      ),
                      //male & female
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          const Text('Gender'),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(child: buildSelect('Male', 1)),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(child: buildSelect('Female', 2)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: AppSize.s20,
                      ),
                      const Text(
                        'Date of birth',
                        textAlign: TextAlign.left,
                      ),
                      _buildSelectDate(),
                      const SizedBox(
                        height: AppSize.s50,
                      ),
                      BlocConsumer<SqueakCubit, SqueakState>(
                        listener: (context, state) {},
                        builder: (context, state) {
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(10)),
                                gradient:
                                    (CacheHelper.getData('isDark')) == true
                                        ? const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xff4895ef),
                                              Color(0xff3f37c9),
                                              Color(0xff4361ee)
                                            ],
                                          )
                                        : null,
                                color: (CacheHelper.getData('isDark')) == true
                                    ? null
                                    : ColorManager.editScreenRed),
                            child: ElevatedButton(
                              onPressed: () {
                                if (state is! SqueakUpdateProfileLoadingState) {
                                  print(address.text);
                                  print(fullName.text);
                                  print(timeDate);
                                  print(selectID);
                                  cubit.getUpdateProfile(
                                    email: widget.model.data!.email,
                                    fullName: fullName.text,
                                    phone: phone.text!.length == 10
                                        ? phone.text
                                        : phone.text,
                                    imageName:
                                        HelperCubit.get(context).modelImage ==
                                                null
                                            ? widget.model.data!.imageName
                                            : HelperCubit.get(context)
                                                .modelImage!
                                                .data!,
                                    address: address.text,
                                    gender: selectID,
                                    birthdate: ('${timeDate!} 00:00:00'),
                                    userType: widget.model.data!.role,
                                    userName: widget.model.data!.userName,
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: const Text(
                                'Save',
                                style: TextStyle(
                                  color: ColorManager.sWhite,
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        timeDate = "${pickedDate.year}-0${pickedDate.month}-${pickedDate.day}";
      });
    }
  }

  Widget _buildSelectDate() {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: (CacheHelper.getData('isDark')) == true
                      ? ColorManager.editScreenBaseBlueColors
                      : ColorManager.editScreenRed)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(timeDate!),
            Icon(Icons.calendar_month,
                color: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.editScreenBaseBlueColors
                    : ColorManager.editScreenRed)
          ],
        ),
      ),
    );
  }

  Widget buildSelect(title, id) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectID = id;
        });
      },
      child: Container(
        height: 50,
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.editScreenRed),
          color: selectID == id
              ? (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.editScreenRed
              : Colors.transparent,
          borderRadius: const BorderRadius.all(Radius.circular(12.0)),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'medium',
            fontSize: 14,
            color: selectID == id
                ? Colors.white
                : (CacheHelper.getData('isDark')) == true
                    ? ColorManager.editScreenBaseBlueColors
                    : ColorManager.sBlack,
          ),
        ),
      ),
    );
  }
}
