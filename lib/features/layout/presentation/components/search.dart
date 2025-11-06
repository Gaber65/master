import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:iconly/iconly.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/resources/color_manager.dart';

import 'package:squeak/features/layout/presentation/screens/clinic/clinic_cubit/clinic_cubit.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

import '../../../../core/service/service_locator.dart';
import '../../../../core/widgets/components/styles.dart';
import '../../../../generated/l10n.dart';
import '../../domain/entites/clinic/all_clinics_entities.dart';

import 'package:cached_network_image/cached_network_image.dart';

import '../../domain/entites/clinic/speciality_entities.dart';
import '../../layout.dart';

class SearchScreen extends StatelessWidget {
  SearchScreen({Key? key}) : super(key: key);

  final formKey = GlobalKey<FormState>();

  final searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ClinicCubit>(),
      child: BlocConsumer<ClinicCubit, ClinicState>(
        listener: (context, state) {
          if (state is SqueakFollowSuccessState) {
            if (state.allClinicEntities.success) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LayoutScreen(),
                ),
                (route) => false,
              );
            } else {
              showTopSnackBar(
                Overlay.of(context),
                CustomSnackBar.info(
                  backgroundColor: Colors.amber.shade300,
                  icon: const Icon(
                    Icons.info_outline,
                    color: Colors.white,
                    size: 90,
                  ),
                  message: state.allClinicEntities.message,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          var cubit = ClinicCubit.get(context);
          return Scaffold(
            appBar: AppBar(
              title: Text(
                S.of(context).search,
                style: FontStyle().textStyle(
                  context: context,
                  fontSize: 18,
                ),
              ),
              centerTitle: true,
            ),
            body: Form(
              key: formKey,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildTextFormField(cubit, context),
                    if (state is SqueakGetAllClinicLoadingState)
                      const LinearProgressIndicator(),
                    const SizedBox(
                      height: 80,
                    ),
                    if (state is SqueakGetAllClinicSuccessState &&
                        state.allClinicEntities.data!.clinics.isEmpty)
                      Center(
                        child: Material(
                          color: Colors.transparent,
                          elevation: 9,
                          shadowColor: Colors.amberAccent.shade100,
                          shape: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(120),
                            gapPadding: 0,
                          ),
                          child: const Icon(
                            Icons.info,
                            color: appColorBtn,
                            size: 130,
                          ),
                        ),
                      ),
                    if (state is SqueakGetAllClinicSuccessState)
                      Expanded(
                        child: ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return buildDetailsContent(
                              state.allClinicEntities.data!.clinics[index],
                              cubit,
                              state.allClinicEntities.data!.clinics[index]
                                  .speciality.first,
                              context,
                              index,
                            );
                          },
                          separatorBuilder: (context, index) {
                            return const SizedBox(
                              height: 12,
                            );
                          },
                          itemCount:
                              state.allClinicEntities.data!.clinics.length,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  TextFormField buildTextFormField(ClinicCubit cubit, BuildContext context) {
    return TextFormField(
      style: TextStyle(
          color: (CacheHelper.getData('isDark')) == true
              ? ColorManager.sWhite
              : ColorManager.black_87),
      cursorColor: (CacheHelper.getData('isDark')) == true
          ? ColorManager.editScreenBaseBlueColors
          : ColorManager.sWhite,
      controller: searchController,
      keyboardType: TextInputType.text,
      onFieldSubmitted: (value) {
        cubit.getAllClinics(clinicName: value);
      },
      maxLines: 1,
      decoration: InputDecoration(
        hintStyle: TextStyle(
            color: (CacheHelper.getData('isDark')) == true
                ? ColorManager.sWhite
                : ColorManager.black_87),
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
        hintText: S.of(context).searchFor,
        filled: true,
        suffixIcon: Padding(
          padding: const EdgeInsets.only(
            right: 5.0,
          ),
          child: IconButton(
            padding: const EdgeInsets.all(0.0),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                cubit.getAllClinics(clinicName: searchController.text);
              }
            },
            icon: Icon(
              IconlyLight.search,
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.editScreenRed,
              size: 22.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDetailsContent(Clinics entities, ClinicCubit cubit,
      SpecialitiesData specialitiesData, context, index) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      width: double.infinity,
      padding: const EdgeInsets.all(10),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                backgroundImage:
                    CachedNetworkImageProvider('$imageUrl${entities.image}'),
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
                    // solve user can follow clinic twice and freezing app
                    List clinicsUserFollow =
                        json.decode(CacheHelper.getData('clinicsCodes ${CacheHelper.getData('clintId')}'));
                    if (clinicsUserFollow.contains(entities.code)) {
                      // showDialog(
                      //   context: context,
                      //   builder: (BuildContext context) {
                      //     return AlertDialog(
                      //       title: Text(S.of(context).followConfirmation),
                      //       content: Text(S.of(context).clinicFollowedBefore),
                      //     );
                      //   },
                      // );
                      Fluttertoast.showToast(
                          msg:
                          S.of(context).clinicFollowedBefore, // The text to be displayed
                          toastLength: Toast
                              .LENGTH_SHORT, // Duration for which the toast should be displayed
                          gravity: ToastGravity
                              .CENTER, // Position of the toast message on the screen
                          timeInSecForIosWeb:
                          2, // Time duration in seconds for iOS/web
                          backgroundColor: ColorManager
                              .gGrey, // Background color of the toast message
                          textColor: Colors
                              .white, // Text color of the toast message
                          fontSize: 18.0);
                    }

                    else {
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
                                              fontSize: 12, fontFamily: 'bold'),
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
                                    style: TextStyle(color: Colors.green),
                                  ),
                                  onPressed: () {
                                    cubit.postFollowClinics(
                                        clinicId: entities.clinicId);
                                    //update clinicsUerFollow
                                    List  data  = json.decode(CacheHelper.getData('clinicsCodes ${CacheHelper.getData('clintId')}'));
                                    data.add(entities.code);
                                    CacheHelper.saveData(key: 'clinicsCodes ${CacheHelper.getData('clintId')}', value: json.encode(data));

                                    // Subscribe the user to the topic "news".
                                  },
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: Text(
                                  S.of(context).cancelFollow,
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    }
                  },
                  icon: const Icon(Icons.person_add),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
