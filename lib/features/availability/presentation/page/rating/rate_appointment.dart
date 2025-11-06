import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/network/end-points.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/features/availability/presentation/control/rate_appointment/rate_appointment_cubit.dart';
import 'package:squeak/generated/l10n.dart';

import '../../../../../main.dart';

class RateAppointment extends StatefulWidget {
  final String reservationId;
  final String iconUrl;

  RateAppointment(
      {required this.reservationId, required this.iconUrl, super.key});

  @override
  State<RateAppointment> createState() => _RateAppointmentState();
}

class _RateAppointmentState extends State<RateAppointment> {
  int _ratingCleanliness = 0;
  int _ratingDoctor = 0;
  TextEditingController rateController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RateAppointmentCubit(),
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pop(context);
          return false;
        },
        child: Scaffold(
          backgroundColor: ColorManager.lightYellow,
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height * 0.35,
                        child: Image.asset(
                          'assets/images/2.png',
                          fit: BoxFit.fill,
                        )),
                    Center(
                      child: Column(
                        children: [
                          SizedBox(
                            height: (MediaQuery.of(context).size.height * 0.07),
                          ),
                          Text(
                            S.of(context).reviewTitle,
                            textAlign: TextAlign.center,
                            style: headLine.copyWith(
                              color: ColorManager.sWhite,
                              fontFamily: 'italianno',
                              fontSize: 54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 10,
                      ),
                      // Text(
                      //   S.of(context).reviewTitle,
                      //   textAlign: TextAlign.center,
                      //   style: headLine.copyWith(
                      //     fontFamily: 'bold',
                      //     fontSize: 39,
                      //     fontWeight: FontWeight.w700,
                      //   ),
                      // ),

                      //text Cleanliness of the Clinic
                      Row(
                        children: [
                          Text(
                            '${S.of(context).CleanlinessOfClinic}:',
                            style: title1.copyWith(
                                color: CacheHelper.getData('isDark') == true
                                    ? ColorManager.sWhite
                                    : ColorManager.sBlack),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 25,
                      ),
                      //stars Cleanliness of the Clinic
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return InkWell(
                              onTap: () {
                                setState(() {
                                  _ratingCleanliness = index + 1;
                                });
                                print(_ratingCleanliness);
                              },
                              child: Image.asset(
                                index >= _ratingCleanliness
                                    ? 'assets/images/star.png'
                                    : 'assets/images/star2.png',
                                width: 35,
                              ));
                        }),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      //text Doctor's Service
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            '${S.of(context).DoctorService}:',
                            style: title1.copyWith(
                                color: CacheHelper.getData('isDark') == true
                                    ? ColorManager.sWhite
                                    : ColorManager.sBlack),
                          ),
                          const Spacer(),
                          Container(
                            height: 60,
                            width: 60,
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle, color: Colors.red),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: CachedNetworkImage(
                                  fit: BoxFit.fill, imageUrl: '$imageUrl${widget.iconUrl}'),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 25,
                      ),
                      //stars Doctor's Service
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return InkWell(
                              onTap: () {
                                setState(() {
                                  _ratingDoctor = index + 1;
                                });
                                print(_ratingDoctor);
                              },
                              child: Image.asset(
                                index >= _ratingDoctor
                                    ? 'assets/images/star.png'
                                    : 'assets/images/star2.png',
                                width: 35,
                              ));
                        }),
                      ),
                      const SizedBox(
                        height: 20,
                      ),

                      TextFormField(
                        maxLength: 1000,
                        keyboardType: TextInputType.text,
                        controller: rateController,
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
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenBaseBlueColors
                                  : ColorManager.editScreenRed,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: (CacheHelper.getData('isDark')) == true
                                  ? ColorManager.editScreenBaseBlueColors
                                  : ColorManager.editScreenRed,
                            ),
                          ),
                          hintText: 'Feedback',
                          filled: true,
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      BlocConsumer<RateAppointmentCubit, RateAppointmentState>(
                        listener: (context, state) {},
                        builder: (context, state) {
                          return ElevatedButton(
                            style: ButtonStyle(
                                backgroundColor: _ratingCleanliness == 0 ||
                                        _ratingDoctor == 0
                                    ? const MaterialStatePropertyAll(
                                        ColorManager.grey)
                                    : const MaterialStatePropertyAll(
                                        ColorManager.green)),
                            onPressed: () {
                              print(widget.reservationId);
                              print(_ratingCleanliness);
                              print(_ratingDoctor);
                              print(rateController.text);

                              context.read<RateAppointmentCubit>().createReview(
                                  widget.reservationId,
                                  _ratingCleanliness,
                                  _ratingDoctor,
                                  rateController.text ?? '');
                              if (_ratingCleanliness != 0 ||
                                  _ratingDoctor != 0) {
                                print('press submit review');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      S.of(context).reviewMessage,
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                    backgroundColor: ColorManager.green,
                                  ),
                                );

                                Fluttertoast.showToast(
                                    msg: S.of(context).reviewMessage2,
                                    backgroundColor: ColorManager.gGrey,
                                    timeInSecForIosWeb: 2,
                                    gravity: ToastGravity.CENTER);

                                Navigator.pop(context);
                              }
                            },
                            child: Text(
                              S.of(context).submit,
                            ),
                          );
                        },
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
