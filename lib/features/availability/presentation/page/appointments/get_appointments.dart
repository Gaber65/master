import 'dart:convert';
import 'dart:ui';
import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:maps_launcher/maps_launcher.dart';
import 'package:shimmer/shimmer.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/features/availability/data/data_source/appointment/base_delete_appointment_remote_data_source.dart';
import 'package:squeak/features/availability/data/model/appointments/create_Appointments_model.dart';
import 'package:squeak/features/availability/data/repository/appointment/mo/delete_appoinment_repository.dart';
import 'package:squeak/features/availability/domain/entities/appointments/mo/appointment_entity.dart';
import 'package:squeak/features/availability/domain/repository/appointment/mo/base_delete_appointment.dart';
import 'package:squeak/features/availability/domain/use_case/appointments/mo/delete_appointment_use_case.dart';
import 'package:squeak/features/availability/presentation/page/rating/only_view_rating.dart';
import 'package:squeak/features/availability/presentation/page/rating/rate_appointment.dart';

import 'package:squeak/features/layout/domain/entites/clinic/all_clinics_entities.dart';
import 'package:squeak/features/layout/domain/entites/clinic/speciality_entities.dart';
import 'package:squeak/features/layout/presentation/screens/clinic/clinic_cubit/clinic_cubit.dart';
import 'package:squeak/main.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconly/iconly.dart';
import 'package:squeak/core/main_basic/main_basic.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/core/widgets/components/styles.dart';
import 'package:squeak/core/widgets/elevated_button.dart';
import 'package:squeak/core/widgets/text_btn.dart';
import 'package:squeak/features/availability/presentation/page/appointments/update_appointments.dart';
import 'package:squeak/features/layout/presentation/screens/nav/specialistInfoPage.dart';

import '../../../../../core/main_basic/cache_helper.dart';
import '../../../../../core/resources/strings_manager.dart';
import '../../../../../core/service/service_locator.dart';
import '../../../../../generated/l10n.dart';
import '../../../../layout/data/models/all_clinic_follow_model.dart';
import '../../../../setting/update_profile/presentation/controlls/cubit/beets_type_find_cubit.dart';
import '../../../data/model/appointments/mo/appointment_model.dart';
import '../../../domain/entities/Appointments/update_appointments_entities.dart';
import '../../control/appointments/appointments_cubit.dart';
import '../../control/appointments/appointments_state.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({Key? key}) : super(key: key);

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppointmentsCubit, AppointmentsState>(
      listener: (context, state) {
        if (state is DeleteAppointmentsSuccess) {
          AppointmentsCubit.get(context).getAppointments();
        }
        //handle display RateScreen and non duplicate rate for one appointment
        if (CacheHelper.getData('done reservations') != null) {
          List<dynamic> list =
              json.decode(CacheHelper.getData('done reservations'));
          List appointmentRef = [];

          // make reference for appointment has made review
          if (CacheHelper.getData('appointment reviewed') != null) {
            appointmentRef =
                json.decode(CacheHelper.getData('appointment reviewed'));
          }

          print('//////////////////////////////////////////////');
          print(appointmentRef);
          print(list);
          print('////////////////////////////////-------//////////////');

          for (int i = 0; i < list.length; i++) {
            //ensure that id doesn't made review before
            if (!appointmentRef.contains(list[i][0])) {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RateAppointment(
                      reservationId: list[i][0],
                      iconUrl: list[i][1],
                    ),
                  ));
              //prevent from duplicate review by adding the id of appointment has just made review to appointment reference list
              appointmentRef.add(list[i][0]);
              CacheHelper.saveData(
                  key: 'appointment reviewed',
                  value: json.encode(appointmentRef));
            }
          }
        }
      },
      builder: (context, state) {
        print("print(CacheHelper.getData('done reservations'));");
        print('done reservations= ${CacheHelper.getData('done reservations')}');
        print(
            'appointment reviewed= ${CacheHelper.getData('appointment reviewed')}');

        var cubit = AppointmentsCubit.get(context);
        //cover success with empty appointments at first login or like that
        if (state is GetAppointmentsSuccessAndEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/images/empty.svg',
                    height: MediaQuery.of(context).size.height * 0.25,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    S.of(context).noAppointment,
                    style: title1.copyWith(
                        color: CacheHelper.getData('isDark') == true
                            ? ColorManager.sWhite
                            : ColorManager.sBlack),
                  ),
                ],
              ),
            ),
          );
        }
        // shimmer
        if (CacheHelper.getData('usersAppointments') == null) {
          return Scaffold(
            appBar: AppBar(),
            body: RefreshIndicator(
              displacement: 80.0,
              onRefresh: () {
                cubit.getAppointments();
                setState(() {});
                return Future.delayed(const Duration(seconds: 2));
              },
              child: ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return const AppointmentShimmer();
                },
                separatorBuilder: (context, index) => const SizedBox(
                  height: 39,
                ),
                itemCount: 4,
              ),
            ),
          );
        }
        //data from cache memory
        else {
          String stringToJason = CacheHelper.getData('usersAppointments');
          AppointmentModel parsedJson =
              AppointmentModel.fromjason(json.decode(stringToJason));

          return Scaffold(
            appBar: AppBar(
              backgroundColor: CacheHelper.getData('isDark') == true
                  ? ColorManager.editScreenTextFieldBaseColor
                  : null,
              automaticallyImplyLeading: false,
              title: Text(
                S.of(context).yourAppointments,
                style: headLine.copyWith(
                    color: CacheHelper.getData('isDark') == true
                        ? ColorManager.sWhite
                        : ColorManager.sBlack),
              ),
              centerTitle: false,
            ),
            body: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () {
                      cubit.getAppointments();
                      setState(() {});
                      return Future.delayed(const Duration(seconds: 2));
                    },
                    child: ListView.separated(
                      scrollDirection: Axis.vertical,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: buildDetailsContent(
                            parsedJson.data.result[index],
                            context,
                            cubit,
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(
                          height: 12,
                        );
                      },
                      itemCount: parsedJson.data.result.length,
                    ),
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
    MoAppointments appointments,
    context,
    AppointmentsCubit cubit,
  ) {
    return Container(
      decoration: CacheHelper.getData('isDark') == true
          ? BoxDecoration(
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
            )
          : ShapeDecoration(
              color: BreedsTypeCubit.get(context).isDark
                  ? ThemeData.dark().dialogBackgroundColor
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              shadows: const [
                BoxShadow(
                  color: Colors.grey,
                  blurRadius: 7,
                  offset: Offset(0, 0),
                  spreadRadius: 0,
                )
              ],
            ),
      child: Column(
        children: [
          // if (appointments.statues == 0)
          //   ElevatedButton(
          //       style: ElevatedButton.styleFrom(
          //         foregroundColor: Colors.amber,
          //         backgroundColor: Colors.amber.shade100.withOpacity(.4),
          //         elevation: 0,
          //         shape: (RoundedRectangleBorder(
          //           borderRadius: BorderRadius.circular(8),
          //         )),
          //       ),
          //       onPressed: () {
          //         showDialog(
          //           context: context,
          //           builder: (BuildContext context) {
          //             return AlertDialog(
          //               backgroundColor: CacheHelper.getData('isDark') == true
          //                   ? ColorManager.followersBaseBlackColor
          //                   : null,
          //               title: Text(
          //                 'Rate',
          //                 style: TextStyle(
          //                   color: CacheHelper.getData('isDark') == true
          //                       ? ColorManager.sWhite
          //                       : ColorManager.sBlack,
          //                   fontSize: 24,
          //                   fontFamily: 'semi-bold',
          //                 ),
          //               ),
          //               content: Padding(
          //                 padding: const EdgeInsets.all(10.0),
          //                 child: Row(
          //                   children: List.generate(
          //                       5,
          //                       (index) => index < 2
          //                           ? const Icon(
          //                               Icons.star,
          //                               color: Colors.amber,
          //                             )
          //                           : const Icon(
          //                               Icons.star_border,
          //                               color: Colors.amber,
          //                             )),
          //                 ),
          //               ),
          //             );
          //           },
          //         );
          //       },
          //       child: Text('View Review')),

          // head of appointment card Status date and time
          Container(
            decoration: const BoxDecoration(
                borderRadius: BorderRadiusDirectional.only(
              topEnd: Radius.circular(14),
              topStart: Radius.circular(14),
            )),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // appointment status
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // reserved status
                      if (appointments.statues == 0)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius:
                                  CacheHelper.getData('isDark') == true ? 8 : 7,
                              backgroundColor:
                                  CacheHelper.getData('isDark') == true
                                      ? ColorManager.getAppointmentWhite
                                      : null,
                              child: CircleAvatar(
                                radius: CacheHelper.getData('isDark') == true
                                    ? 5
                                    : 7,
                                backgroundColor: Colors.black,
                              ),
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Text(S.of(context).appointmentReserved,
                                style: CacheHelper.getData('isDark') == true
                                    ? GoogleFonts.readexPro().copyWith(
                                        color: ColorManager.sWhite,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700)
                                    : GoogleFonts.readexPro().copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700)),
                          ],
                        )
                      // canceled status
                      else if (appointments.statues == 5)
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 7,
                              backgroundColor: Colors.red[400],
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Text(S.of(context).appointmentCanceled,
                                style: GoogleFonts.readexPro().copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.red[400])),
                          ],
                        )
                      // done status
                      else if (appointments.statues == 3)
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 7,
                              backgroundColor: Colors.green[600],
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Text(S.of(context).appointmentDone,
                                style: !isArabic()
                                    ? title2.copyWith(color: Colors.green[600])
                                    : GoogleFonts.readexPro().copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.green[600])),
                          ],
                        ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        maxLines: 2,
                        '${S.of(context).appointmentExamination} ${appointments.date}',
                        style: CacheHelper.getData('isDark') == true
                            ? FontStyle().textStyle(
                                fontWeight: FontWeight.w700,
                                context: context,
                                color: ColorManager.sWhite,
                              )
                            : FontStyle().textStyle(
                                fontWeight: FontWeight.w700,
                                context: context,
                                color: ColorManager.sBlack,
                              ),
                      ),
                      appointments.statues == 3
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Row(
                                  children: List.generate(
                                      5,
                                      (index) => index < 2
                                          ? const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                            )
                                          : const Icon(
                                              Icons.star_border,
                                              color: Colors.amber,
                                            )),
                                ),
                              ),
                            )
                          : SizedBox.shrink(),
                    ],
                  ),

                  NavigateToRate(appointments),

                  const SizedBox(
                    width: 10,
                  ),

                  Icon(
                    Icons.timer_outlined,
                    color:
                        appointments.statues != 5 ? Colors.amber : Colors.grey,
                  ),
                  Text(
                    ' ${appointments.time}',
                    style: CacheHelper.getData('isDark') == true
                        ? FontStyle().textStyle(
                            fontWeight: FontWeight.w700,
                            context: context,
                            color: ColorManager.sWhite,
                          )
                        : FontStyle().textStyle(
                            fontWeight: FontWeight.w700,
                            context: context,
                            color: ColorManager.sBlack),
                  ),
                  DropdownButton<String>(
                    icon: Icon(Icons.more_vert),
                    value: null,
                    items: const [
                      DropdownMenuItem(
                          value: 'Bill',
                          child: Row(
                            children: [
                              Text('Bill'),
                              Spacer(),
                              Icon(
                                Icons.receipt_long_sharp,
                                color: Color(0xff6096ba),
                              )
                            ],
                          )),
                      DropdownMenuItem(
                        value: 'rate',
                        child: Row(
                          children: [
                            Text('Rate'),
                            Spacer(),
                            Icon(
                              Icons.star_border_purple500,
                              color: Colors.amber,
                            )
                          ],
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      print(value);
                      if (value == 'rate') {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => OnlyViewRate(),
                        ));
                      }
                    },
                  )
                ],
              ),
            ),
          ),

          //section about clinic image , name , pet name and location
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  // backgroundImage: appointments.doctor == null
                  //     ? null
                  //     : CachedNetworkImageProvider(
                  //         "$imageUrl${appointments.doctor!.imageName}",
                  //       ),
                ),
                const SizedBox(
                  width: 12,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //doctor name
                    Text(
                        appointments.doctorUser == null
                            ? "Clinic name"
                            : appointments.clinicName!,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: CacheHelper.getData('isDark') == true
                            ? line1.copyWith(color: ColorManager.sWhite)
                            : null),
                    //pet mame
                    Row(
                      children: [
                        Text(
                          appointments.pet!.petName,
                        ),
                      ],
                    )
                  ],
                ),
                const Spacer(),
                InkWell(
                  onHover: (state) {
                    if (state) {
                      print("on EnlWell Hover");
                    }
                  },
                  onTap: () async {
                    const double lng = 30.018821373208333;
                    const double lat = 31.422570411126486;
                  },
                  child: SvgPicture.asset(
                    'assets/images/google-maps.svg',
                    height: 25,
                    width: 20,
                  ),
                )
              ],
            ),
          ),

          //buttons
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (appointments.statues == 0) {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              backgroundColor:
                                  (CacheHelper.getData('isDark')) == true
                                      ? ColorManager.myPetsBaseBlackColor
                                      : ColorManager.sWhite,
                              title: Text(S.of(context).appointmentModalTitle),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                      "${S.of(context).appointmentModalDescription} ${appointments.pet!.petName}"),
                                  const CircleAvatar(
                                    backgroundImage: CachedNetworkImageProvider(
                                        'https://img.freepik.com/free-vector/emotional-support-animal-concept-illustration_114360-19462.jpg?w=740&t=st=1693530236~exp=1693530836~hmac=754f0eea1ad76b4cfe66e8f471927ff6d1d2c6625ff14e6cb2c81aa69ab9fc90'),
                                    radius: 75,
                                  ),
                                ],
                              ),
                              actions: <Widget>[
                                SizedBox(
                                  width: 150,
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      Navigator.of(context).pop(false);
                                      Clinics modelSend = Clinics(
                                        name: appointments.clinicName,
                                        location: appointments.clinicLocation,
                                        city: '',
                                        code: appointments.clinicCode,
                                        address: '',
                                        phone: appointments.clinicPhone,
                                        speciality: const [
                                          SpecialitiesData(
                                            id: '16b75c4b-eef4-4168-8313-6e7cc3c345e3',
                                            name: 'Veterinary and Pet shop',
                                          ),
                                        ],
                                        admin: null,
                                        clinicId: appointments.clinicId,
                                        image: '',
                                        availabilities: const [],
                                      );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              SpecialistInfoPage(
                                            clinics: modelSend,
                                            nameDoctor: modelSend.name,
                                          ),
                                        ),
                                      );
                                      cubit.deleteAppointments(
                                          appointmentsId: appointments.id);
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
                                      S.of(context).appointmentModalButtonYes,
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
                                      S.of(context).appointmentModalButtonNo,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      }
                      if (appointments.statues != 0) {
                        print('booking');
                        Clinics modelSend = Clinics(
                          name: appointments.clinicName,
                          location: appointments.clinicLocation,
                          city: '',
                          code: appointments.clinicCode,
                          address: '',
                          phone: appointments.clinicPhone,
                          speciality: const [
                            SpecialitiesData(
                              id: '16b75c4b-eef4-4168-8313-6e7cc3c345e3',
                              name: 'Veterinary and Pet shop',
                            ),
                          ],
                          admin: null,
                          clinicId: appointments.clinicId,
                          image: '',
                          availabilities: const [],
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SpecialistInfoPage(
                              clinics: modelSend,
                              nameDoctor: modelSend.name,
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.green,
                      backgroundColor: (CacheHelper.getData('isDark')) == true
                          ? ColorManager.myPetsBaseBlackColor
                          : Colors.green.shade100.withOpacity(.4),
                      elevation: 0,
                      shape: (RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      )),
                    ),
                    child: Text(
                      appointments.statues == 0
                          ? S.of(context).appointmentButtonEdit
                          : S.of(context).appointmentButtonBooking,
                    ),
                  ),

                  // OfflineWidget(
                  // onlineChild:

                  // offlineChild: ElevatedButton(
                  //   onPressed: () {
                  //     print('booking');
                  //     OfflineWidget.showOfflineWidget(context);
                  //   },
                  //   style: ElevatedButton.styleFrom(
                  //     foregroundColor: Colors.green,
                  //     backgroundColor: Colors.green.shade100.withOpacity(.4),
                  //     elevation: 0,
                  //     shape: (RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     )),
                  //   ),
                  //   child: Text(
                  //     appointments.statues == 0
                  //         ? S.of(context).appointmentButtonEdit
                  //         : S.of(context).appointmentButtonBooking,
                  //   ),
                  // ),

                  // ),
                ),

                const SizedBox(
                  width: 10,
                ),
                //call button
                Expanded(
                  child: OfflineWidget(
                    onlineChild: ElevatedButton(
                      onPressed: () {
                        launchUrl(Uri.parse('tel:+2${1000927095}'));
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.myPetsBaseBlackColor
                            : Colors.blue.shade100.withOpacity(.4),
                        elevation: 0,
                        shape: (RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        )),
                      ),
                      child: Text(
                        S.of(context).appointmentButtonCall,
                      ),
                    ),
                    offlineChild: ElevatedButton(
                      onPressed: () {
                        launchUrl(Uri.parse('tel:+2${1000927095}'));
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        backgroundColor: (CacheHelper.getData('isDark')) == true
                            ? ColorManager.myPetsBaseBlackColor
                            : Colors.blue.shade100.withOpacity(.4),
                        elevation: 0,
                        shape: (RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        )),
                      ),
                      child: Text(
                        S.of(context).appointmentButtonCall,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                appointments.statues == 0
                    ? OfflineWidget(
                        onlineChild: Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    backgroundColor:
                                        (CacheHelper.getData('isDark')) == true
                                            ? ColorManager.myPetsBaseBlackColor
                                            : ColorManager.sWhite,
                                    title: Text(
                                        S.of(context).appointmentModalTitle),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                            "${S.of(context).appointmentModalDescription} ${appointments.pet!.petName}"),
                                        const CircleAvatar(
                                          backgroundImage:
                                              CachedNetworkImageProvider(
                                                  'https://img.freepik.com/free-vector/emotional-support-animal-concept-illustration_114360-19462.jpg?w=740&t=st=1693530236~exp=1693530836~hmac=754f0eea1ad76b4cfe66e8f471927ff6d1d2c6625ff14e6cb2c81aa69ab9fc90'),
                                          radius: 75,
                                        ),
                                      ],
                                    ),
                                    actions: <Widget>[
                                      SizedBox(
                                        width: 150,
                                        child: ElevatedButton(
                                          onPressed: () async {
                                            cubit.deleteAppointments(
                                                appointmentsId:
                                                    appointments.id);
                                            Navigator.of(context).pop(true);
                                          },
                                          style: ElevatedButton.styleFrom(
                                            foregroundColor: Colors.red,
                                            backgroundColor: Colors.red.shade100
                                                .withOpacity(.4),
                                            elevation: 0,
                                            shape: (RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            )),
                                          ),
                                          child: Text(
                                            S
                                                .of(context)
                                                .appointmentModalButtonYes,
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
                                            backgroundColor: Colors
                                                .green.shade100
                                                .withOpacity(.4),
                                            elevation: 0,
                                            shape: (RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            )),
                                          ),
                                          child: Text(
                                            S
                                                .of(context)
                                                .appointmentModalButtonNo,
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
                                  (CacheHelper.getData('isDark')) == true
                                      ? ColorManager.myPetsBaseBlackColor
                                      : Colors.red.shade100.withOpacity(.4),
                              elevation: 0,
                              shape: (RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              )),
                            ),
                            child: Text(
                              S.of(context).appointmentButtonCancel,
                            ),
                          ),
                        ),
                        offlineChild: Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              OfflineWidget.showOfflineWidget(context);
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.red,
                              backgroundColor:
                                  (CacheHelper.getData('isDark')) == true
                                      ? ColorManager.myPetsBaseBlackColor
                                      : Colors.red.shade100.withOpacity(.4),
                              elevation: 0,
                              shape: (RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              )),
                            ),
                            child: Text(
                              S.of(context).appointmentButtonCancel,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class AppointmentShimmer extends StatelessWidget {
  const AppointmentShimmer({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      // enabled: false,
      baseColor: ColorManager.shimmerBaseColor,
      highlightColor: ColorManager.shimmerHighlightColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.all(Radius.circular(40))),
              width: MediaQuery.of(context).size.width * 0.90,
              height: 20,
            ),
            const SizedBox(
              height: 30,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const CircleAvatar(radius: 30, backgroundColor: Colors.grey),
                const SizedBox(
                  width: 10,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.all(Radius.circular(40))),
                      width: MediaQuery.of(context).size.width * 0.45,
                      height: 25,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.all(
                          Radius.circular(40),
                        ),
                      ),
                    ),
                  ],
                ),
                // const Spacer(),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.22,
                ),

                const CircleAvatar(radius: 10, backgroundColor: Colors.grey),
              ],
            ),
            const SizedBox(
              height: 35,
            ),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: const BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.all(Radius.circular(40))),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class NavigateToRate extends StatelessWidget {
  MoAppointments appointment;

  NavigateToRate(this.appointment);

  @override
  Widget build(BuildContext context) {
    if (CacheHelper.getData(appointment.id) != true) {
      CacheHelper.saveData(key: appointment.id, value: true);
      navigatorKey.currentState?.push(MaterialPageRoute(
        builder: (context) => RateAppointment(reservationId: appointment.id),
      ));
    }
    return SizedBox.shrink();
  }
}

