import 'package:fluttertoast/fluttertoast.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A small floating message: a soft rounded bar with a round icon, red for a problem and green for a success.
void showCustomSnackBar(String? message, {bool isError = true, bool getXSnackBar = true}) {
  final Color color = isError ? const Color(0xFFD64545) : const Color(0xFF1F7A45);
  if (getXSnackBar) {
    Get.showSnackbar(GetSnackBar(
      backgroundColor: color,
      messageText: Text(message ?? '', style: robotoMedium.copyWith(fontSize: 14, height: 1.3, color: Colors.white)),
      icon: Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, color: Colors.white, size: 22),
      shouldIconPulse: false,
      duration: const Duration(seconds: 3),
      snackStyle: SnackStyle.FLOATING,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 14,
      boxShadows: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 12, offset: const Offset(0, 4))],
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    ));
  }else{
    Fluttertoast.showToast(
      msg: message ?? '',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: color,
      textColor: Colors.white,
      fontSize: 15.0,
    );
  }
}
