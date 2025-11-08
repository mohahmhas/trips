import 'package:flutter/material.dart';

import '../theme/colors.dart';
import '../theme/styles.dart';


class AppButton extends StatelessWidget {
  final String text;
  final Function()? onPressed;
  final double width;
  final double height;
  final Color color;
  final Color? borderColor;

  final EdgeInsetsGeometry? margin;
  final bool filled;
  final TextStyle? style;
  final bool? isLoading;

  const AppButton(
      {super.key,
        required this.text,
        this.onPressed,
        this.isLoading,
        this.width = double.infinity,
        this.margin,
        this.borderColor,
        this.filled = true,
        this.height = 50,
        this.color = ColorsManager.mainButton,
        this.style});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
            color: filled ? color : Colors.white,

            borderRadius: BorderRadius.circular(30),
            border: Border.all(
                color: filled
                    ? Colors.transparent
                    : borderColor ?? ColorsManager.mainButton)),
        child: Center(
          child: isLoading != null && isLoading! ? const CircularProgressIndicator(color: Colors.white,) : Text(
            text,
            style: style ??
                TextStyles.font16WhiteSemiBold.copyWith(
                    color: filled ? Colors.white : ColorsManager.mainButton),
          ),
        ),
      ),
    );
  }
}