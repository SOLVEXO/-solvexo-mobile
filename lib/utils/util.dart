// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:book_store_app/core/design/luxe_overlays.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
// import 'package:url_launcher/url_launcher.dart';

class Util {
  static void hideKeyBoard(BuildContext context) {
    FocusScope.of(context).requestFocus(FocusNode());
  }

  static String deviceType() {
    return Platform.isIOS ? "ios" : "android";
  }

  // static Future<void> openUrl(String url) async {
  //   if (!await launchUrl(Uri.parse(url))) {
  //     throw Exception('Could not launch $url');
  //   }
  // }
  // static showCalenderDialogue(
  //   BuildContext context,
  //   Function(String) date, {
  //   DateTime? initialDate,
  // }) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => CalendarDialog(
  //       initialDate: initialDate,
  //       onDateSelected: (selectedDate) {
  //         date(DateFormat('yyyy-MM-dd').format(selectedDate));
  //         print('Selected date: $selectedDate');
  //       },
  //     ),
  //   );
  // }

  static showCustomBottomSheet(
    context, {
    required Widget widget,
    required String title,
  }) {
    LuxeSheet.show(title: title, child: widget);
  }

  static showCustomSuccessDialogue(context, {String? text}) {
    LuxeDialog.show(
      icon: Icons.check_circle_outline_rounded,
      title: "${"success".tr}!",
      message: text ?? '',
      cancelLabel: null,
      confirmLabel: 'okay',
      barrierDismissible: false,
    ).then((_) {
      Get.back();
    });
  }

  static Future<String> selectTime(
    BuildContext context, {
    TimeOfDay? minTime,
  }) async {
    TimeOfDay? picked;
    bool isValid = false;

    while (!isValid) {
      picked = await showTimePicker(
        initialEntryMode: TimePickerEntryMode.dialOnly,
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (picked != null) {
        if (minTime == null ||
            (picked.hour > minTime.hour ||
                (picked.hour == minTime.hour &&
                    picked.minute >= minTime.minute))) {
          isValid = true;
        } else {
          await LuxeDialog.show(
            title: "invalid_time",
            message: "${'please_select_a_time_later_than'.tr} ${minTime.format(context)}.",
            cancelLabel: null,
            confirmLabel: 'okay',
          );
        }
      } else {
        return "";
      }
    }

    int hour = picked!.hour;
    String period = hour >= 12 ? "PM" : "AM";
    hour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    String formattedTime =
        "${hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')} $period";

    debugPrint("Selected Time: $formattedTime");
    return formattedTime;
  }

  static TimeOfDay? parseTimeOfDay(String formattedTime) {
    try {
      final RegExp timeRegex = RegExp(r'(\d{1,2}):(\d{2}) (AM|PM)');
      final Match? match = timeRegex.firstMatch(formattedTime);

      if (match != null) {
        int hour = int.parse(match.group(1)!);
        int minute = int.parse(match.group(2)!);
        String period = match.group(3)!;

        if (period == "PM" && hour != 12) {
          hour += 12;
        } else if (period == "AM" && hour == 12) {
          hour = 0;
        }

        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) {
      debugPrint("Error parsing time: $e");
    }
    return null; // Return null if parsing fails
  }

  static String getFileSizeString({required int bytes, int decimals = 0}) {
    const suffixes = ["bytes", "kb", "mb", "gb", "tb"];
    var i = (log(bytes) / log(1024)).floor();
    return ((bytes / pow(1024, i)).toStringAsFixed(decimals)) + suffixes[i];
  }

  static Future<File?> filePicker() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'pdf', 'doc', 'jpeg', 'png', 'txt', 'docx'],
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      // Util().upload(file);
      debugPrint("File ${getFileSizeString(bytes: file.lengthSync())}");
      return file;
    } else {
      return null;

      // User canceled the picker
    }
  }
}
