import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBack;
  final Color? backgroundColor;
  final Color? textColor;
  final Widget? action;
  final bool showBack;

  const CustomTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.backgroundColor,
    this.textColor,
    this.action,
    this.showBack = true,
  });

  double get _statusBarHeight {
    if (Platform.isAndroid) {
      return MediaQueryData.fromView(PlatformDispatcher.instance.views.first).padding.top;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: statusBarHeight),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        border: const Border(
          bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1),
        ),
      ),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            if (showBack)
              GestureDetector(
                onTap: () {
                  if (onBack != null) {
                    onBack!();
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: Icon(
                      Icons.arrow_back_ios,
                      size: 20,
                      color: textColor ?? const Color(0xFF1F1F1F),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: 48),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? const Color(0xFF1F1F1F),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (action != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(child: action!),
              )
            else
              const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize {
    final view = PlatformDispatcher.instance.views.first;
    final statusBarHeight = MediaQueryData.fromView(view).padding.top;
    return Size.fromHeight(48 + statusBarHeight);
  }
}