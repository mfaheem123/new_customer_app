import 'package:customer/view/widgets/color.dart';
import 'package:customer/constant/app_constant.dart';
import 'package:flutter/material.dart';

class ThemeStyles {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: AppConstant.fontFamily,
        scaffoldBackgroundColor: CustomColor.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: CustomColor.Button_background_Color,
        ),
      );
}
