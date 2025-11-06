import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/main_basic/main_basic.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/features/availability/presentation/control/availabilities/availabilities_state.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import 'package:squeak/features/setting/update_profile/presentation/controlls/cubit/beets_type_find_states.dart';

import '../../../../core/service/service_locator.dart';
import '../../../../generated/l10n.dart';
import '../../../availability/domain/entities/availabilities/create_availabilities_entities.dart';
import '../../../availability/domain/entities/availabilities/get_availabilities_entities.dart';
import '../../../availability/presentation/control/availabilities/availabilities_cubit.dart';
import '../../../availability/presentation/page/appointments/add_appointments.dart';
import '../../domain/entites/clinic/all_clinics_entities.dart';

class GetVUser extends StatelessWidget {
  GetVUser({Key? key, required this.clinics}) : super(key: key);
  Clinics clinics;
  final weekdayForNumOfDaysEn = [
    'Monday',
    'Thursday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  final weekdayForNumOfDaysAr = [
    'الإثنين',
    'الثلاثاء',
    'الاربعاء',
    'الخميس',
    'الجمعه',
    'السبت',
    'الأحد',
  ];
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
            create: (context) => sl<AvailabilitiesCubit>()
              ..getAvailabilities(clinicCode: clinics.code)),
        BlocProvider(
          create: (context) => sl<BreedsTypeCubit>()..getOwnerPits(),
        )
      ],
      child: BlocConsumer<AvailabilitiesCubit, AvailabilitiesState>(
        listener: (context, state) {
          // TODO: implement listener
        },
        builder: (context, state) {
          var cubit = AvailabilitiesCubit.get(context);
          return (cubit.availabilitiesEntities != null)
              ? ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) => buildPadding(
                      AvailabilitiesCubit.get(context)
                          .availabilitiesEntities!
                          .availabilities[index],
                      context),
                  itemCount: AvailabilitiesCubit.get(context)
                      .availabilitiesEntities!
                      .availabilities
                      .length,
                )
              : const LinearProgressIndicator();
        },
      ),
    );
  }

  Padding buildPadding(Availabilities availabilities, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: ShapeDecoration(
          color: CacheHelper.getData('isDark') == true
              ? ColorManager.editScreenTextFieldBaseColor
              : ColorManager.sWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          shadows: const [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 10,
              offset: Offset(0, 0),
              spreadRadius: 1,
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              // showing user if doctor is available
              Row(
                children: [
                  availabilities.isActive
                      ? const CircleAvatar(
                          radius: 9,
                          backgroundColor: Colors.green,
                        )
                      : const SizedBox.shrink(),
                ],
              ),
              Center(
                child: Text(
                  isArabic()
                      ? weekdayForNumOfDaysAr[availabilities.dayOfWeek]
                      : weekdayForNumOfDaysEn[availabilities.dayOfWeek],
                  style: TextStyle(
                      fontSize: 20,
                      color: availabilities.isActive == true
                          ? ColorManager.green
                          : ColorManager.sBlack,
                      fontWeight: FontWeight.w600,
                      fontStyle: availabilities.isActive == true
                          ? null
                          : FontStyle.italic),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Row(
                    children: [
                      Text(
                        '${S.of(context).openAt}:',
                        style: isArabic()
                            ? TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                fontStyle: availabilities.isActive == true
                                    ? null
                                    : FontStyle.italic)
                            : title1.copyWith(
                                color: CacheHelper.getData('isDark') == true
                                    ? ColorManager.sWhite
                                    : ColorManager.sBlack,
                                fontStyle: availabilities.isActive == true
                                    ? null
                                    : FontStyle.italic),
                      ),
                      const SizedBox(
                        width: 4,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Text(
                          availabilities.startTime.toString(),
                          overflow: TextOverflow.ellipsis,
                          style: title2.copyWith(
                              color: CacheHelper.getData('isDark') == true
                                  ? ColorManager.sWhite
                                  : ColorManager.sBlack,
                              fontStyle: availabilities.isActive == true
                                  ? null
                                  : FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        '${S.of(context).closeIn}:',
                        style: isArabic()
                            ? TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                fontStyle: availabilities.isActive == true
                                    ? null
                                    : FontStyle.italic)
                            : title1.copyWith(
                                color: CacheHelper.getData('isDark') == true
                                    ? ColorManager.sWhite
                                    : ColorManager.sBlack,
                                fontStyle: availabilities.isActive == true
                                    ? null
                                    : FontStyle.italic),
                      ),
                      const SizedBox(
                        width: 4,
                      ),
                      Text(
                        availabilities.endTime.toString(),
                        overflow: TextOverflow.ellipsis,
                        style: title2.copyWith(
                          color: CacheHelper.getData('isDark') == true
                              ? ColorManager.sWhite
                              : ColorManager.sBlack,
                          fontStyle: availabilities.isActive == true
                              ? null
                              : FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  //doctor name
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 2,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(isArabic() ? "د/" : "Dr.",
                            style: isArabic()
                                ?  TextStyle(
                                color: CacheHelper.getData('isDark') == true
                                    ? ColorManager.sWhite
                                    : ColorManager.sBlack,
                                    fontWeight: FontWeight.w600, fontSize: 18)
                                : title1.copyWith(color: CacheHelper.getData('isDark') == true
                                ? ColorManager.sWhite
                                : ColorManager.sBlack)),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic() ? 'المكان:' : 'Place',
                    style: isArabic()
                        ?  TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16,color: CacheHelper.getData('isDark') == true
                        ? ColorManager.sWhite
                        : ColorManager.sBlack,)
                        : title1.copyWith(color: CacheHelper.getData('isDark') == true
                        ? ColorManager.sWhite
                        : ColorManager.sBlack),
                  ),
                  const SizedBox(
                    width: 4,
                  ),
                  Text(
                    clinics.location,
                    overflow: TextOverflow.ellipsis,
                    style: line2.copyWith(color: CacheHelper.getData('isDark') == true
                        ? ColorManager.sWhite
                        : ColorManager.sBlack),
                  ),
                ],
              ),
              //booking  button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xff3da5d9)),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return buildAlertDialog(context, availabilities);
                    },
                  );
                },
                child: Text(S.of(context).booking,style:title2.copyWith(color: ColorManager.sWhite
                   ) ,),
              ),
            ],
          ),
        ),
      ),
    );
  }

  AlertDialog buildAlertDialog(
    BuildContext context,
    Availabilities availabilities,
  ) {
    return AlertDialog(
        backgroundColor:
            !BreedsTypeCubit.get(context).isDark ? Colors.white : Colors.black,
        title: Row(
          children: [
            Text(S.of(context).addAppointment),
            const Spacer(),
            IconButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              icon: const Icon(
                Icons.close,
              ),
            )
          ],
        ),
        // if doctor available for reservation
        content: availabilities.isActive
            ? AddAppointments(
                doctorId: 'clinics!.admin!.id',
                clinicCode: clinics.code,
                startTime: availabilities.startTime,
                availabilityId: availabilities.id,
                numOfDays: availabilities.dayOfWeek,
              )
            : const Text('Doctor Not Available'));
  }
}
