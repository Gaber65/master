import 'package:flutter/material.dart';
import 'package:squeak/core/resources/color_manager.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class ToastState {
  static String success = 'success';
  static String error = 'error';
  static String info = 'info';
}

showToast({
  required context,
  required text,
  required state,
}) {
  return showTopSnackBar(
    Overlay.of(context),
    state == 'success'
        ? CustomSnackBar.success(
            message: text,
          )
        : state == 'error'
            ? CustomSnackBar.error(
                message: text,
              )
            : CustomSnackBar.info(
                message: text,
                backgroundColor: Colors.amber,
              ),
  );
}
