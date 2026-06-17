import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DialogCustom {
  static dialogCustom(
      {String? title,
      String? subTitle,
      IconData icon = Icons.warning,
      Color? color = Colors.green}) {
    return Get.dialog(
      Center(
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 16),
              Text(
                title!,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                subTitle!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('OK'),
              )
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
