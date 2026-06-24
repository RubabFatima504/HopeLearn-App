import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_colors.dart';

class BackButtonCircle extends StatelessWidget {
  const BackButtonCircle({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.maybePop(context),
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.backButtonBorder, width: 1.5),
        ),
        child: Icon(
          Icons.arrow_back,
          color: AppColors.backButtonBorder,
          size: 18.r,
        ),
      ),
    );
  }
}
