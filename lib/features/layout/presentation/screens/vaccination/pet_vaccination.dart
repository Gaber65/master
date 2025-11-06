import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconly/iconly.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/main_basic/main_basic.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/toast_state.dart';
import 'package:squeak/features/layout/presentation/screens/vaccination/compomnents/record_components.dart';
import 'package:squeak/features/setting/update_profile/domain/entities/find_pet_by_owner_id_data.dart';
import '../../../../../core/service/service_locator.dart';
import '../../../../../core/widgets/components/styles.dart';
import '../../../../../core/widgets/elevated_button.dart';
import '../../../../../generated/l10n.dart';

import '../../../../setting/update_profile/domain/entities/vaccination_entities.dart';
import 'vac_cubit/vaccination_cubit.dart';

class PetVaccination extends StatelessWidget {
  PetVaccination({
    Key? key,
    required this.petModel,
  }) : super(key: key);

  final PetsData petModel;

  final formKey = GlobalKey<FormState>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<VaccinationCubit>()
        ..getVaccinationName()
        ..getVacPet(petId: petModel.petId),
      child: BlocConsumer<VaccinationCubit, VaccinationState>(
        listener: (context, state) {},
        builder: (context, state) {
          var cubit = VaccinationCubit.get(context);
          return Scaffold(
            key: scaffoldKey,
            appBar: AppBar(
              title: Text(
                S.of(context).addRecord,
                style: headLine.copyWith(
                  color: CacheHelper.getData('isDark') == true
                      ? ColorManager.sWhite
                      : ColorManager.sBlack,
                ),
              ),
            ),
            body: cubit.petVacEntities != null
                ? buildConditional(
                    model: cubit.petVacEntities!.data,
                    context: context,
                    contextBloc: context,
                    petModel: petModel,
                    cubit: cubit,
                  )
                //shimmer
                : ListView.separated(
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: VacShimmer(),
                        ),
                      );
                    },
                    itemCount: 4,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 10);
                    },
                  ),
            floatingActionButton: FloatingActionButton(
              backgroundColor: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.myPetsBaseBlackColor
                  : null,
              onPressed: () {
                cubit.changeBottomSheetShow(isShow: cubit.isButtonSheetShown);
              },
              child: cubit.isButtonSheetShown
                  ? Icon(Icons.close,
                      color: (CacheHelper.getData('isDark')) == true
                          ? ColorManager.sWhite
                          : ColorManager.sBlack)
                  : Container(
                      padding: (CacheHelper.getData('isDark')) == true
                          ? const EdgeInsets.all(5)
                          : null,
                      decoration: (CacheHelper.getData('isDark')) == true
                          ? BoxDecoration(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.myPetsBaseBlackColor
                                  : null,
                              shape: BoxShape.circle,
                            )
                          : null,
                      child: Shimmer.fromColors(
                        loop: (CacheHelper.getData('isDark')) == true ? 0 : 1,
                        period: const Duration(seconds: 3),
                        direction: isArabic()
                            ? ShimmerDirection.rtl
                            : ShimmerDirection.ltr,
                        baseColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileBaseBlueColors
                            : ColorManager.myPetsWhite,
                        highlightColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.profileScreenShin
                            : ColorManager.myPetsWhite,
                        child: const Icon(Icons.edit),
                      ),
                    ),
            ),
            bottomSheet: cubit.isButtonSheetShown
                ? Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildDropDownBreed(
                            cubit.vacEntities!.data!,
                            context,
                          ),
                          const SizedBox(height: 5),
                          if (cubit.isSelectedVac)
                            const Text(
                              'Please select vaccination type',
                              style: TextStyle(
                                color: Colors.red,
                              ),
                            ),
                          buildSelectDateVac(context, cubit),
                          const SizedBox(height: 5),
                          textField(
                            S.of(context).addComment,
                            IconlyLight.message,
                            commentController,
                            'Please add Comment',
                            maxLines: 3,
                          ),
                          const SizedBox(height: 30),
                          // CircularProgressIndicator for handle multi press
                          state is AddVaccinationLoadingState
                              ? const Center(child: CircularProgressIndicator())
                              : Container(
                                  width: MediaQuery.of(context).size.width,
                                  decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(10)),
                                      gradient:
                                          (CacheHelper.getData('isDark')) ==
                                                  true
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
                                      color: (CacheHelper.getData('isDark')) ==
                                              true
                                          ? null
                                          : ColorManager.editScreenRed),
                                  child: ElevatedButton(
                                    onPressed: () {
                                      cubit.changeSelectedTime();
                                      if (formKey.currentState!.validate() &&
                                          cubit.valueIdItem.isNotEmpty) {
                                        DateTime tomorrowDateItem = cubit
                                            .currentDateItem
                                            .add(const Duration(days: 1));
                                        VaccinationCubit.get(context)
                                            .createVac(
                                          comments: commentController.text,
                                          pitName: petModel.petName,
                                          gender: petModel.gender,
                                          data: (cubit.currentDateItem
                                                      .toString()
                                                      .substring(0, 10) ==
                                                  DateTime.now()
                                                      .toString()
                                                      .substring(0, 10))
                                              ? tomorrowDateItem
                                                  .toString()
                                                  .substring(0, 10)
                                              : cubit.currentDateItem
                                                  .toString()
                                                  .substring(0, 10),
                                          petId: petModel.petId,
                                          typeId: cubit.valueIdItem,
                                          statues: false,
                                        )
                                            .then((value) {
                                          commentController.clear();
                                          cubit.valueIdItem = '';
                                          cubit.valueVacItem = 'Select Service';
                                          VaccinationCubit.get(context)
                                              .changeBottomSheetShow(
                                                  isShow: true);
                                        });
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                    ),
                                    child: Text(
                                      S.of(context).addRecord,
                                      style: const TextStyle(
                                        color: ColorManager.sWhite,
                                      ),
                                    ),
                                  ),
                                )
                          // MyElevatedButton(
                          //   onPressed: () {
                          //     cubit.changeSelectedTime();
                          //     if (formKey.currentState!.validate() &&
                          //         cubit.valueIdItem.isNotEmpty) {
                          //       DateTime tomorrowDateItem = cubit
                          //           .currentDateItem
                          //           .add(Duration(days: 1));
                          //       VaccinationCubit.get(context)
                          //           .createVac(
                          //         comments: commentController.text,
                          //         pitName: petModel.petName,
                          //         gender: petModel.gender,
                          //         data: (cubit.currentDateItem
                          //                     .toString()
                          //                     .substring(0, 10) ==
                          //                 DateTime.now()
                          //                     .toString()
                          //                     .substring(0, 10))
                          //             ? tomorrowDateItem
                          //                 .toString()
                          //                 .substring(0, 10)
                          //             : cubit.currentDateItem
                          //                 .toString()
                          //                 .substring(0, 10),
                          //         petId: petModel.petId,
                          //         typeId: cubit.valueIdItem,
                          //         statues: false,
                          //       )
                          //           .then((value) {
                          //         commentController.clear();
                          //         cubit.valueIdItem = '';
                          //         cubit.valueVacItem = 'Select Service';
                          //         VaccinationCubit.get(context)
                          //             .changeBottomSheetShow(isShow: true);
                          //       });
                          //     }
                          //   },
                          //   colors: Colors.red,
                          //   text: S.of(context).addRecord,
                          // ),
                        ],
                      ),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }

  Widget buildDropDownBreed(List<VacEntitiesData> vacEntitiesData, context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.circular(8),
        color: Colors.grey.shade200,
      ),
      child: DropdownButton<VacEntitiesData>(
        underline: const SizedBox(),
        isExpanded: true,
        iconSize: 18,
        menuMaxHeight: 200,
        iconEnabledColor: Colors.black,
        hint: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(VaccinationCubit.get(context).valueVacItem),
        ),
        onChanged: (newValue) {
          VaccinationCubit.get(context).changeSelect(
            vacName: newValue!.vaccinationName,
            vacId: newValue.id,
          );
          print(VaccinationCubit.get(context).valueIdItem);
          print(VaccinationCubit.get(context).valueVacItem);
        },
        items: vacEntitiesData.map((VacEntitiesData value) {
          return DropdownMenuItem<VacEntitiesData>(
            value: value,
            child: Text(
              value.vaccinationName,
              style: TextStyle(
                  color: CacheHelper.getData('isDark') == true
                      ? ColorManager.sBlack
                      : null),
            ),
          );
        }).toList(),
      ),
    );
  }
}

Widget buildSelectDateVac(context, VaccinationCubit cubit) {
  DateTime tomorrowDateItem =
      cubit.currentDateItem.add(const Duration(days: 1));

  return GestureDetector(
    onTap: () {
      cubit.selectDate(
        context,
      );
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadiusDirectional.circular(8),
        color: Colors.grey.shade200,
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: 8,
          right: 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              cubit.timeDateItem == ''
                  ? tomorrowDateItem.toString().substring(0, 10)
                  : cubit.timeDateItem,
              style: TextStyle(
                  color: CacheHelper.getData('isDark') == true
                      ? ColorManager.sBlack
                      : null),
            ),
            Icon(IconlyBold.calendar,
                color: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.profileBaseBlueColors
                    : appColorBtn)
          ],
        ),
      ),
    ),
  );
}

class VacShimmer extends StatelessWidget {
  const VacShimmer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: const BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.all(Radius.circular(40))),
                  width: 40,
                  height: 14,
                ),
                Container(
                  decoration: const BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.all(Radius.circular(40))),
                  width: 120,
                  height: 14,
                ),
                Container(
                  decoration: const BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.all(Radius.circular(40))),
                  width: 40,
                  height: 14,
                ),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              children: [
                Container(
                  decoration: const BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.all(Radius.circular(40))),
                  width: 40,
                  height: 14,
                ),
                const Spacer(),
                CircleAvatar(
                  child: IconButton(
                    onPressed: () {
                      // showDialog(
                      //   context: context,
                      //   builder: (BuildContext context) {
                      //     return AlertDialog(
                      //       title: const Text(
                      //         "Edit Your Pet Service",
                      //       ),
                      //       content: Column(
                      //         mainAxisSize: MainAxisSize.min,
                      //         children: [
                      //           const SizedBox(
                      //             height: 18,
                      //           ),
                      //           // textField(
                      //           //   'Comment',
                      //           //   Icons.feedback,
                      //           //   commentController,
                      //           //   'Please add Comment',
                      //           //   maxLines: 1,
                      //           // ),
                      //           const SizedBox(
                      //             height: 12,
                      //           ),
                      //           Row(
                      //             children: [
                      //               const Text(
                      //                   'Service State'),
                      //               const Spacer(),
                      //               Switch(
                      //                 value: VaccinationCubit
                      //                         .get(
                      //                             contextBloc)
                      //                     .edit,
                      //                 onChanged: (value) {
                      //                   VaccinationCubit.get(
                      //                           contextBloc)
                      //                       .changeEdit(
                      //                     comments: model[
                      //                         'comments'],
                      //                     petId: petId,
                      //                     id: VaccinationCubit
                      //                             .get(
                      //                                 contextBloc)
                      //                         .ids[index],
                      //                     gender:
                      //                         '${model['gender']}',
                      //                     data: model['data'],
                      //                     pitName: model[
                      //                         'pitName'],
                      //                     typeId:
                      //                         model['typeId'],
                      //                     typeVaccination: model[
                      //                         'typeVaccination'],
                      //                   );
                      //                 },
                      //               ),
                      //             ],
                      //           ),
                      //           const SizedBox(
                      //             height: 12,
                      //           ),
                      //           MyElevatedButton(
                      //             onPressed: () {
                      //               VaccinationCubit.get(
                      //                       contextBloc)
                      //                   .updateDate(
                      //                 comments:
                      //                     commentController
                      //                         .text,
                      //                 petId: petId,
                      //                 id: VaccinationCubit
                      //                         .get(
                      //                             contextBloc)
                      //                     .ids[index],
                      //                 gender:
                      //                     '${model['gender']}',
                      //                 data: model['data'],
                      //                 pitName:
                      //                     model['pitName'],
                      //                 statues:
                      //                     model['statues'],
                      //                 typeId: model['typeId'],
                      //                 typeVaccination: model[
                      //                     'typeVaccination'],
                      //               )
                      //                   .then((value) {
                      //                 Navigator.pop(context);
                      //               });
                      //             },
                      //             colors: Colors.red,
                      //             text: 'Save',
                      //           ),
                      //         ],
                      //       ),
                      //     );
                      //   },
                      // );
                    },
                    icon: const Icon(
                      Icons.edit,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
