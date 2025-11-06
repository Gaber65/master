import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/core/themes/text_style.dart';
import 'package:squeak/generated/l10n.dart';

import '../../../../../main.dart';

class OnlyViewRate extends StatefulWidget {
  OnlyViewRate({super.key});

  @override
  State<OnlyViewRate> createState() => _OnlyViewRateState();
}

class _OnlyViewRateState extends State<OnlyViewRate> {


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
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
                        'View Rate',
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
                      return Image.asset(
                        index >= 3
                            ? 'assets/images/star.png'
                            : 'assets/images/star2.png',
                        width: 35,
                      );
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
                              fit: BoxFit.fill,
                              imageUrl:
                              'https://i.pinimg.com/originals/0d/13/c7/0d13c79b9b42ee17bf3db43c49da241d.jpg'),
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
                      return Image.asset(
                        index >= 3
                            ? 'assets/images/star.png'
                            : 'assets/images/star2.png',
                        width: 35,
                      );
                    }),
                  ),
                  const SizedBox(
                    height: 20,
                  ),



                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
