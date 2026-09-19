import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget) {
    return pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812), // same as news_app.dart
        minTextAdapt: true,
        builder: (_, _) => MaterialApp(home: Scaffold(body: widget)),
      ),
    );
  }
}
