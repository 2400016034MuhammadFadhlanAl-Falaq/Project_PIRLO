import 'package:flutter/material.dart';
import 'router/router.dart';
import 'theme/app_theme.dart';
import 'widgets/mobile_frame.dart';

class PirloApp extends StatelessWidget {
  const PirloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PIRLO_APP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      builder: (context, child) {
        return MobileFrame(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
