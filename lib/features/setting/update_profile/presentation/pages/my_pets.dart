import 'dart:convert';

import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/core/resources/values_manager.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_cubit.dart';
import 'package:squeak/features/layout/presentation/controller/Home_cubit/squeak_state.dart';
import 'package:squeak/features/setting/update_profile/presentation/pages/add_pet_detail.dart';
import 'package:squeak/features/setting/update_profile/presentation/pages/edit_pet_detail.dart';
import 'package:squeak/generated/l10n.dart';

import '../../../../../core/main_basic/main_basic.dart';
import '../../../../../core/network/end-points.dart';
import '../../../../layout/presentation/screens/vaccination/pet_vaccination.dart';
import '../../data/model/find_pet_by_owner_id_model.dart';
import '../../domain/entities/find_pet_by_owner_id_data.dart';
import '../controlls/cubit/beets_type_find_cubit.dart';

class MyPets extends StatelessWidget {
  const MyPets({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SqueakCubit, SqueakState>(
      listener: (context, state) {},
      builder: (context, state) {
        List<PetsData> data = [];

        var cubit = SqueakCubit.get(context);

        if (cubit.ownerPetsEntities == null) {
          //shimmer
          if (CacheHelper.getData('usersFollowers') == null) {
            return Scaffold(
              appBar: AppBar(
                elevation: 0,
                centerTitle: false,
                automaticallyImplyLeading: false,
                title: Text(
                  S.of(context).myPets,
                ),
              ),
              body: ListView.builder(
                scrollDirection: Axis.vertical,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  return FadeIn(
                    duration: const Duration(milliseconds: 400),
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey.shade700,
                      highlightColor: Colors.grey.shade600,
                      child: Card(
                        elevation: 3,
                        shape: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            style: BorderStyle.none,
                          ),
                        ),
                        child: const SizedBox(
                          height: 150,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  );
                },
                itemCount: 10,
              ),
            );
          }
          // data
          else {
            List<PetsData> dataPet = [];
            String stringToJason = CacheHelper.getData('usersPets');
            FindPetByOwnerIdModel usersPets =
                FindPetByOwnerIdModel.fromJson(json.decode(stringToJason));
            dataPet.addAll(usersPets.data!.where((element) {
              return element.petId != CacheHelper.getData('clintId');
            }).toList());

            return Scaffold(
              appBar: AppBar(
                elevation: 0,
                centerTitle: false,
                automaticallyImplyLeading: false,
                title: Text(
                  S.of(context).myPets,
                  style: headLine.copyWith(
                      color: CacheHelper.getData('isDark') == true
                          ? ColorManager.sWhite
                          : ColorManager.sBlack),
                ),
              ),
              body: ListView.builder(
                scrollDirection: Axis.vertical,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  return buildDetailsContent(
                    dataPet[index],
                    context,
                    cubit,
                    state,
                  );
                },
                itemCount: dataPet.length,
              ),
            );
          }
        }

        //data without cache memory
        else {
          data.addAll(cubit.ownerPetsEntities!.data!.where((element) {
            return element.petId != CacheHelper.getData('clintId');
          }).toList());

          return Scaffold(
            backgroundColor: CacheHelper.getData('isDark') == true
                ? ColorManager.myPetsBaseBlackColor
                : null,
            appBar: AppBar(
              elevation: 0,
              backgroundColor: CacheHelper.getData('isDark') == true
                  ? ColorManager.myPetsBaseBlackColor
                  : ColorManager.sWhite,
              centerTitle: false,
              automaticallyImplyLeading: false,
              title: Text(
                S.of(context).myPets,
                style: headLine.copyWith(
                  color: CacheHelper.getData('isDark') == true
                      ? ColorManager.sWhite
                      : ColorManager.sBlack,
                ),
              ),
            ),
            floatingActionButton: (cubit.ownerPetsEntities != null)
                ? (cubit.ownerPetsEntities!.data!.isNotEmpty)
                    ? Container(
                        child: FloatingActionButton(
                          backgroundColor:
                              (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.myPetsBaseBlackColor
                                  : null,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              buildSnackBar(context),
                            );
                          },
                          child: Container(
                            padding: (CacheHelper.getData('isDark')) == true
                                ? const EdgeInsets.all(5)
                                : null,
                            decoration: (CacheHelper.getData('isDark')) == true
                                ? BoxDecoration(
                                    color:
                                        (CacheHelper.getData('isDark')) == true
                                            ? ColorManager.myPetsBaseBlackColor
                                            : null,
                                    // boxShadow:
                                    //     CacheHelper.getData('isDark') == true
                                    //         ? const [
                                    //             BoxShadow(
                                    //               color: ColorManager
                                    //                   .myPetsShadowLightColor,
                                    //               blurRadius: 15,
                                    //               offset: Offset(-4, -4),
                                    //               spreadRadius: 1,
                                    //             ),
                                    //             BoxShadow(
                                    //               color: ColorManager
                                    //                   .myPetsShadowDarkColor,
                                    //               blurRadius: 15,
                                    //               offset: Offset(4, 4),
                                    //               spreadRadius: 1,
                                    //             ),
                                    //           ]
                                    //         : null,
                                    shape: BoxShape.circle,
                                  )
                                : null,
                            child: Shimmer.fromColors(
                              loop: (CacheHelper.getData('isDark')) == true
                                  ? 0
                                  : 1,
                              period: const Duration(seconds: 3),
                              direction: isArabic()
                                  ? ShimmerDirection.rtl
                                  : ShimmerDirection.ltr,
                              baseColor: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.profileBaseBlueColors
                                  : ColorManager.myPetsWhite,
                              highlightColor:
                                  (CacheHelper.getData('isDark')) == true
                                      ? ColorManager.profileScreenShin
                                      : ColorManager.myPetsWhite,
                              child: Icon(
                                Icons.add,
                                size: (CacheHelper.getData('isDark')) == true
                                    ? 35
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      )
                    : null
                : null,
            body: Column(
              mainAxisAlignment: (cubit.ownerPetsEntities != null &&
                      cubit.ownerPetsEntities!.data!.isEmpty)
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (cubit.ownerPetsEntities != null)
                  if (cubit.ownerPetsEntities!.data!.isNotEmpty)
                    Expanded(
                      child: ListView.builder(
                        scrollDirection: Axis.vertical,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          return buildDetailsContent(
                            data[index],
                            context,
                            cubit,
                            state,
                          );
                        },
                        itemCount: data.length,
                      ),
                    ),
                if (cubit.ownerPetsEntities != null)
                  if (cubit.ownerPetsEntities!.data!.isEmpty)
                    Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            backgroundImage:
                                Image.asset("assets/images/selectimg.png")
                                    .image,
                            radius: 70,
                          ),
                          const SizedBox(
                            height: AppSize.s30,
                          ),
                          const SizedBox(
                            height: AppSize.s30,
                          ),
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                buildSnackBar(context),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.red,
                              backgroundColor:
                                  Colors.red.shade100.withOpacity(.4),
                              elevation: 0,
                              shape: (RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              )),
                            ),
                            child: Text(isArabic()
                                ? S.of(context).addPet
                                : 'Add New Pet'),
                          ),
                        ],
                      ),
                    ),
                if (cubit.ownerPetsEntities == null)
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.vertical,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        return FadeIn(
                          duration: const Duration(milliseconds: 400),
                          child: Shimmer.fromColors(
                            baseColor: Colors.grey.shade700,
                            highlightColor: Colors.grey.shade600,
                            child: Card(
                              elevation: 3,
                              shape: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  style: BorderStyle.none,
                                ),
                              ),
                              child: const SizedBox(
                                height: 150,
                                width: double.infinity,
                              ),
                            ),
                          ),
                        );
                      },
                      itemCount: 10,
                    ),
                  ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget buildDetailsContent(
    PetsData pet,
    context,
    SqueakCubit SubjectBloc,
    SqueakState SubjectState,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EditPetDetail(
                petsData: pet,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: (CacheHelper.getData('isDark')) == true
                ? ColorManager.myPetsBaseBlackColor
                : Colors.white,
            borderRadius: BorderRadius.circular(17),
            boxShadow: (CacheHelper.getData('isDark')) == true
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
                      color: ColorManager.grey,
                      blurRadius: 1,
                      offset: Offset(2, 1),
                      spreadRadius: 1,
                    )
                  ],
          ),
          child: Column(
            children: [
              //name + circle img
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${pet!.petName}',
                          style: FontStyle().textStyle(
                            fontSize: 21,
                            context: context,
                          ),
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        Text(
                          pet.birthdate.substring(0, 10),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      decoration: const BoxDecoration(
                        // boxShadow: CacheHelper.getData('isDark') == true
                        //     ? const [
                        //         BoxShadow(
                        //           color: ColorManager.myPetsShadowLightColor,
                        //           blurRadius: 15,
                        //           offset: Offset(-4, -3),
                        //           spreadRadius: 2,
                        //         ),
                        //         BoxShadow(
                        //           color: ColorManager.myPetsShadowDarkColor,
                        //           blurRadius: 15,
                        //           offset: Offset(4, 4),
                        //           spreadRadius: 1,
                        //         ),
                        //       ]
                        //     : null,
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundImage: CachedNetworkImageProvider(
                          '$imageUrl${pet.imageName}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              //buttons
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OfflineWidget(
                        offlineChild: CacheHelper.getData('isDark') == true
                            ? InkWell(
                                onTap: () {
                                  OfflineWidget.showOfflineWidget(context);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      color: ColorManager.myPetsBaseBlackColor,

                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        S.of(context).addPetService,
                                        overflow: TextOverflow.ellipsis,
                                        style: FontStyle().textStyle(
                                            fontWeight: FontWeight.w500,
                                            context: context, fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ))
                            : ElevatedButton(
                                onPressed: () {
                                  OfflineWidget.showOfflineWidget(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.green,
                                  backgroundColor:
                                      Colors.green.shade100.withOpacity(.4),
                                  elevation: 0,
                                  shape: (RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  )),
                                ),
                                child: Text(
                                  S.of(context).addPetService,
                                  overflow: TextOverflow.ellipsis,
                                  style: FontStyle().textStyle(
                                      fontWeight: FontWeight.w500,
                                      context: context, fontSize: 18),
                                ),
                              ),
                        onlineChild: CacheHelper.getData('isDark') == true
                            ? InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PetVaccination(
                                        petModel: pet,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      color: ColorManager.myPetsBaseBlackColor,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        S.of(context).addPetService,
                                        overflow: TextOverflow.ellipsis,
                                        style: FontStyle().textStyle(
                                            fontWeight: FontWeight.w500,
                                            context: context, fontSize: 18),
                                      ),
                                    ],
                                  ),
                                ))
                            : ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PetVaccination(
                                        petModel: pet,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor:
                                      CacheHelper.getData('isDark') == true
                                          ? ColorManager.myPetsBaseBlueColors
                                          : Colors.green,
                                  backgroundColor:
                                      CacheHelper.getData('isDark') == true
                                          ? ColorManager.myPetsBaseBlackColor
                                          : Colors.green.shade100
                                              .withOpacity(.4),
                                  elevation: 0,
                                  shape: (RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  )),
                                ),
                                child: Text(
                                  S.of(context).addPetService,
                                  overflow: TextOverflow.ellipsis,
                                  style: FontStyle().textStyle(
                                      fontWeight: FontWeight.w500,
                                      context: context, fontSize: 17),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: BlocConsumer<SqueakCubit, SqueakState>(
                        listener: (context, state) {
                          // TODO: implement listener
                        },
                        builder: (contextSub, state) {
                          return OfflineWidget(
                            onlineChild: CacheHelper.getData('isDark') == true
                                ? InkWell(
                                    onTap: () {
                                      showDialog(
                                        context: contextSub,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            backgroundColor: (CacheHelper.getData('isDark')) == true
                                                ? ColorManager.editScreenTextFieldBaseColor
                                                : ColorManager.sWhite,
                                            title: Text(
                                              isArabic()
                                                  ? 'تأكيد الحذف'
                                                  : "Delete Confirmation",
                                              style: FontStyle().textStyle(
                                                  context: context,
                                                  fontSize: 14),
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  "${isArabic() ? 'هل أنت متأكد أنك تريد حذف' : 'Are you sure you want to delete '} ${pet!.petName}",
                                                  style: FontStyle().textStyle(
                                                      context: context,
                                                      fontSize: 14),
                                                ),
                                                const CircleAvatar(
                                                  backgroundImage:
                                                      CachedNetworkImageProvider(
                                                          'https://img.freepik.com/premium-vector/sad-dog_161669-74.jpg?size=626&ext=jpg&uid=R78903714&ga=GA1.2.131510781.1692744483&semt=ais'),
                                                  radius: 60,
                                                ),
                                              ],
                                            ),
                                            actions: <Widget>[
                                              SizedBox(
                                                width: 150,
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.of(context)
                                                        .pop(false);
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    foregroundColor:
                                                        Colors.green,
                                                    backgroundColor: Colors
                                                        .green.shade100
                                                        .withOpacity(.4),
                                                    elevation: 0,
                                                    shape:
                                                        (RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              14),
                                                    )),
                                                  ),
                                                  child: Text(
                                                    isArabic() ? 'لا' : 'Back',
                                                    style: FontStyle()
                                                        .textStyle(
                                                            context: context,
                                                            fontSize: 14),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 150,
                                                child: ElevatedButton(
                                                  onPressed: () async {
                                                    await BreedsTypeCubit.get(
                                                            context)
                                                        .deletePet(
                                                            petId: pet.petId)
                                                        .then(
                                                      (value) {
                                                        BlocProvider.of<
                                                                    SqueakCubit>(
                                                                contextSub)
                                                            .ownerPetsEntities!
                                                            .data
                                                            ?.removeWhere(
                                                                (element) {
                                                          return element
                                                                  .petId ==
                                                              pet.petId;
                                                        });
                                                        BlocProvider.of<
                                                                    SqueakCubit>(
                                                                contextSub)
                                                            .changeBottomNav(3);
                                                        Navigator.pop(context);
                                                      },
                                                    );
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    foregroundColor: Colors.red,
                                                    backgroundColor: Colors
                                                        .red.shade100
                                                        .withOpacity(.4),
                                                    elevation: 0,
                                                    shape:
                                                        (RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              14),
                                                    )),
                                                  ),
                                                  child: Text(
                                                    isArabic()
                                                        ? 'نعم'
                                                        : 'Confirm',
                                                    style: FontStyle()
                                                        .textStyle(
                                                            context: context,
                                                            fontSize: 14),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                          // border: Border.all(
                                          //     color: ColorManager
                                          //         .myPetsShadowColor),
                                          color:
                                              ColorManager.myPetsBaseBlackColor,
                                          borderRadius:
                                              BorderRadius.circular(20)),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            isArabic() ? 'حذف' : 'Delete',
                                            style:  FontStyle().textStyle(
                                                fontWeight: FontWeight.w500,
                                                context: context,
                                                fontSize: 17,
                                                color: ColorManager
                                                    .lightRed2),
                                          ),
                                        ],
                                      ),
                                    ))
                                : ElevatedButton(
                                    onPressed: () {
                                      showDialog(
                                        context: contextSub,
                                        builder: (BuildContext context) {
                                          return AlertDialog(
                                            title: Text(
                                              isArabic()
                                                  ? 'تأكيد الحذف'
                                                  : "Delete Confirmation",
                                              style: FontStyle().textStyle(
                                                  context: context,
                                                  fontSize: 14),
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  "${isArabic() ? 'هل أنت متأكد أنك تريد حذف' : 'Are you sure you want to delete '} ${pet!.petName}",
                                                  style: FontStyle().textStyle(
                                                      context: context,
                                                      fontSize: 14),
                                                ),
                                                const CircleAvatar(
                                                  backgroundImage:
                                                      CachedNetworkImageProvider(
                                                          'https://img.freepik.com/premium-vector/sad-dog_161669-74.jpg?size=626&ext=jpg&uid=R78903714&ga=GA1.2.131510781.1692744483&semt=ais'),
                                                  radius: 60,
                                                ),
                                              ],
                                            ),
                                            actions: <Widget>[
                                              SizedBox(
                                                width: 150,
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.of(context)
                                                        .pop(false);
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    foregroundColor:
                                                        Colors.green,
                                                    backgroundColor: Colors
                                                        .green.shade100
                                                        .withOpacity(.4),
                                                    elevation: 0,
                                                    shape:
                                                        (RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              14),
                                                    )),
                                                  ),
                                                  child: Text(
                                                    isArabic() ? 'لا' : 'Back',
                                                    style: FontStyle()
                                                        .textStyle(
                                                            context: context,
                                                            fontSize: 14),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 150,
                                                child: ElevatedButton(
                                                  onPressed: () async {
                                                    await BreedsTypeCubit.get(
                                                            context)
                                                        .deletePet(
                                                            petId: pet.petId)
                                                        .then(
                                                      (value) {
                                                        BlocProvider.of<
                                                                    SqueakCubit>(
                                                                contextSub)
                                                            .ownerPetsEntities!
                                                            .data
                                                            ?.removeWhere(
                                                                (element) {
                                                          return element
                                                                  .petId ==
                                                              pet.petId;
                                                        });
                                                        BlocProvider.of<
                                                                    SqueakCubit>(
                                                                contextSub)
                                                            .changeBottomNav(3);
                                                        Navigator.pop(context);
                                                      },
                                                    );
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    foregroundColor: Colors.red,
                                                    backgroundColor: Colors
                                                        .red.shade100
                                                        .withOpacity(.4),
                                                    elevation: 0,
                                                    shape:
                                                        (RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              14),
                                                    )),
                                                  ),
                                                  child: Text(
                                                    isArabic()
                                                        ? 'نعم'
                                                        : 'Confirm',
                                                    style: FontStyle()
                                                        .textStyle(
                                                            context: context,
                                                            fontSize: 14),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      backgroundColor:
                                          Colors.red.shade100.withOpacity(.4),
                                      elevation: 0,
                                      shape: (RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      )),
                                    ),
                                    child: Text(
                                      isArabic() ? 'حذف' : 'Delete',
                                      style:  FontStyle().textStyle(
                                        fontWeight: FontWeight.w500,
                                          context: context,
                                          fontSize: 17,
                                          color: ColorManager
                                              .lightRed2),
                                    ),
                                  ),
                            offlineChild: CacheHelper.getData('isDark') == true
                                ? InkWell(
                                    onTap: () {
                                      OfflineWidget.showOfflineWidget(context);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(

                                          color:
                                              ColorManager.myPetsBaseBlackColor,

                                          borderRadius:
                                              BorderRadius.circular(20)),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            isArabic() ? 'حذف' : 'Delete',
                                            style:  FontStyle().textStyle(
                                                fontWeight: FontWeight.w500,
                                                context: context,
                                                fontSize: 17,
                                                color: ColorManager
                                                    .lightRed2),
                                          ),
                                        ],
                                      ),
                                    ))
                                : ElevatedButton(
                                    onPressed: () {
                                      OfflineWidget.showOfflineWidget(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      backgroundColor:
                                          Colors.red.shade100.withOpacity(.4),
                                      elevation: 0,
                                      shape: (RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      )),
                                    ),
                                    child: Text(
                                      isArabic() ? 'حذف' : 'Delete',
                                      style:  FontStyle().textStyle(
                                          fontWeight: FontWeight.w500,
                                          context: context,
                                          fontSize: 17,
                                          color: ColorManager
                                              .lightRed2),
                                    ),
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

SnackBar buildSnackBar(BuildContext context) {
  return SnackBar(
    backgroundColor: (CacheHelper.getData('isDark')) == true
        ? ColorManager.gGrey
        : Colors.white,
    duration: const Duration(seconds: 5),
    content: Row(
      children: [
        Expanded(
          child: Container(
            height: MediaQuery.of(context).size.height / 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: const DecorationImage(
                fit: BoxFit.cover,
                image: CachedNetworkImageProvider(
                    'https://img.freepik.com/premium-vector/animal-origami-vector_53876-16726.jpg?w=826'),
              ),
            ),
            child: MaterialButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    // cat 1
                    builder: (context) {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      return AddPetDetail(
                        // type: 2,
                        dropdownValueSpecies: 'Cat',
                        pathImage:
                            'https://img.freepik.com/premium-vector/animal-origami-vector_53876-16726.jpg?w=826',
                        species: '2b40cb3c-02d2-4a09-9958-0e60806471c5',
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(
          width: 20,
        ),
        Expanded(
          child: Container(
            height: MediaQuery.of(context).size.height / 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: const DecorationImage(
                fit: BoxFit.cover,
                image: CachedNetworkImageProvider(
                    'https://img.freepik.com/premium-vector/animal-origami-vector_53876-16732.jpg?w=826'),
              ),
            ),
            child: MaterialButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      //dog  1
                      builder: (context) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    return AddPetDetail(
                      dropdownValueSpecies: 'Dog',
                      // type: 1,
                      pathImage:
                          'https://img.freepik.com/premium-vector/animal-origami-vector_53876-16732.jpg?w=826',
                      species: '5fb7097c-335c-4d07-b4fd-000004e2d28c',
                    );
                  }),
                );
                print('dog');
              },
            ),
          ),
        ),
      ],
    ),
  );
}
