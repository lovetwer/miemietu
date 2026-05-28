import 'package:flutter/material.dart';
import 'toast.dart' as app_toast;

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void showToast(String msg) {
  final context = appNavigatorKey.currentContext;
  if (context == null) return;
  app_toast.Toast.show(context, msg);
}
