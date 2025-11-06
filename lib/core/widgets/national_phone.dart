import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:squeak/core/main_basic/cache_helper.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:squeak/generated/l10n.dart';

import 'components/styles.dart';

class IntlPhoneNumber extends StatefulWidget {
  IntlPhoneNumber({
    super.key,
    required this.controller,
  });

  TextEditingController controller;

  @override
  _IntlPhoneNumberState createState() => _IntlPhoneNumberState();
}

class _IntlPhoneNumberState extends State<IntlPhoneNumber> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: (CacheHelper.getData('isDark')) == true
          ? ColorManager.editScreenTextFieldBaseColor
          : ColorManager.sWhite,
      child: IntlPhoneField(
        // searchFieldStyleMo: TextStyle(
        //     color: (CacheHelper.getData('isDark')) == true
        //         ? ColorManager.sWhite
        //         : ColorManager.black_87),

        pickerDialogStyle: PickerDialogStyle(
          searchFieldInputDecoration: InputDecoration(
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide.none),
            hintText: S.of(context).search,
            hintStyle: TextStyle(
                color: (CacheHelper.getData('isDark')) == true
                    ? ColorManager.sWhite
                    : ColorManager.black_87),
            suffixIcon: Icon(
              Icons.search,
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.gGrey,
            ),
          ),
          searchFieldCursorColor: (CacheHelper.getData('isDark')) == true
              ? ColorManager.black_87
              : ColorManager.sWhite,
          backgroundColor: (CacheHelper.getData('isDark')) == true
              ? ColorManager.gGrey
              : ColorManager.sWhite,
        ),
        showCountryFlag: false,
        dropdownTextStyle: TextStyle(
            color: (CacheHelper.getData('isDark')) == true
                ? ColorManager.sWhite
                : ColorManager.black_87),

        cursorColor: (CacheHelper.getData('isDark')) == true
            ? ColorManager.editScreenBaseBlueColors
            : ColorManager.sWhite,

        style: TextStyle(
            color: (CacheHelper.getData('isDark')) == true
                ? ColorManager.sWhite
                : ColorManager.black_87),
        // textStyle: TextStyle(fontSize: 15),
        // onInputChanged: (PhoneNumber number) {
        //   print(number.phoneNumber);
        // },
        // onInputValidated: (bool value) {
        //   print(value);
        // },
        // selectorConfig: const SelectorConfig(
        //   selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
        // ),
        // ignoreBlank: false,
        // autoValidateMode: AutovalidateMode.disabled,
        // selectorTextStyle: const TextStyle(color: Colors.black, fontSize: 12),
        // initialValue: number,
        controller: widget.controller,
        // formatInput: true,
        // inputBorder: InputBorder.none,
        // keyboardType:
        //     const TextInputType.numberWithOptions(signed: true, decimal: true),
        // onSaved: (PhoneNumber number) {
        //   print('On Saved: $number');
        // },
        initialValue: "EG",
        // languageCode: "EG",
        initialCountryCode: "EG",

        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            vertical: 15,
          ),
          counterStyle: TextStyle(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.black_87),
          fillColor: (CacheHelper.getData('isDark')) == true
              ? ColorManager.editScreenBaseBlueColors
              : ColorManager.sWhite,
          suffixIcon: Icon(IconlyLight.call,
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : ColorManager.red),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : appColor,
            ),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: (CacheHelper.getData('isDark')) == true
                  ? ColorManager.editScreenBaseBlueColors
                  : appColor,
            ),
          ),
        ),
      ),
    );
  }

// void getPhoneNumber(String phoneNumber) async {
//   PhoneNumber number =
//       await PhoneNumber.getRegionInfoFromPhoneNumber(phoneNumber, 'EG');
//
//   setState(() {
//     this.number = number;
//   });
// }
}
