import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';

class AppToast {
  static void show(
    BuildContext context, {
    required String message,
    required Color color,
    required String icon,
  }) {
    FToast fToast = FToast();
    fToast.init(context);

    fToast.showToast(
      fadeDuration: const Duration(milliseconds: 250),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 1),
            color: Colors.white,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset("assets/images/$icon", height: 34, width: 34),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  message,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color.fromARGB(255, 51, 51, 51),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      gravity: ToastGravity.TOP,
      toastDuration: const Duration(seconds: 1),
      positionedToastBuilder: (context, child, gravity) {
        return Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          child: child,
        );
      },
    );
  }

  static void success(BuildContext context, String msg) => show(
    context,
    message: msg,
    color: const Color.fromARGB(255, 22, 136, 75),
    icon: "success.png",
  );

  static void error(BuildContext context, String msg) => show(
    context,
    message: msg,
    color: const Color.fromARGB(255, 130, 26, 36),
    icon: "caution.png",
  );

  static void warning(BuildContext context, String msg) =>
      show(context, message: msg, color: Colors.orange, icon: "caution.png");
}
