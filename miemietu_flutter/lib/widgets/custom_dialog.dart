import 'package:flutter/material.dart';

class CustomDialog extends StatelessWidget {
  final String? title;
  final String? message;
  final Widget? content;
  final String confirmText;
  final String? cancelText;
  final Color? confirmColor;
  final Color? cancelColor;
  final bool barrierDismissible;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const CustomDialog({
    super.key,
    this.title,
    this.message,
    this.content,
    this.confirmText = '确定',
    this.cancelText,
    this.confirmColor,
    this.cancelColor,
    this.barrierDismissible = true,
    this.onConfirm,
    this.onCancel,
  });

  static Future<bool> show({
    required BuildContext context,
    String? title,
    String? message,
    Widget? content,
    String confirmText = '确定',
    String? cancelText,
    Color? confirmColor,
    Color? cancelColor,
    bool barrierDismissible = true,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => CustomDialog(
        title: title,
        message: message,
        content: content,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
        cancelColor: cancelColor,
        barrierDismissible: barrierDismissible,
        onConfirm: () => Navigator.of(ctx).pop(true),
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 24),
          if (title != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                title!,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F1F1F),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          if (title != null && (message != null || content != null))
            const SizedBox(height: 12),
          if (message != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                message!,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF666666),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          if (content != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: content!,
            ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: Row(
              children: [
                if (cancelText != null)
                  Expanded(
                    child: InkWell(
                      onTap: onCancel ?? () => Navigator.of(context).pop(false),
                      child: Center(
                        child: Text(
                          cancelText!,
                          style: TextStyle(
                            fontSize: 16,
                            color: cancelColor ?? const Color(0xFF666666),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (cancelText != null)
                  Container(width: 1, color: const Color(0xFFEEEEEE)),
                Expanded(
                  child: InkWell(
                    onTap: onConfirm ?? () => Navigator.of(context).pop(true),
                    child: Center(
                      child: Text(
                        confirmText,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: confirmColor ?? const Color(0xFF55BB8A),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
