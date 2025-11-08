import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';
import '../theme/styles.dart';

enum AppTextFieldType { email, password, text, number, phone, name, price, any }

class AppTextFormField extends StatelessWidget {
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final TextStyle? inputTextStyle;
  final TextStyle? hintStyle;
  final String hintText;
  final String? nameText;
  final TextStyle? nameTextStyle;
  final bool? isObscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final Color? backgroundColor;
  final TextEditingController? controller;
  final int? maxLines;
  final Function(String?) validator;
  final AppTextFieldType type;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Function(String)? onChanged;
  final bool enabled;
  final String countryCode;

  final int? maxChar;

  const AppTextFormField({
    super.key,
    this.contentPadding,
    this.keyboardType,
    this.onChanged,
    this.focusedBorder,
    this.enabledBorder,
    this.inputTextStyle,
    this.prefixIcon,
    this.hintStyle,
    this.nameText,
    this.nameTextStyle,
    this.inputFormatters,
    required this.hintText,
    this.isObscureText,
    this.suffixIcon,
    this.backgroundColor,
    this.controller,
    this.enabled = true,
    this.maxLines = 1,
    this.countryCode = 'LY',
    this.maxChar,
    required this.type,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (nameText != null)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            child: Text(
              nameText!,
              style: nameTextStyle ?? TextStyles.font16WhiteSemiBold,
            ),
          ),
       TextFormField(
          enabled: enabled,
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType?? _customKeyBoard(type),
          inputFormatters: inputFormatters ?? _customRegex(type, maxChar),
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixIcon: prefixIcon,
            isDense: true,
            contentPadding: contentPadding ??
                EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            focusedBorder: focusedBorder ??
                OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: ColorsManager.cardBackgroundWhite,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
            enabledBorder: enabledBorder ??
                OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xffE2E8F0), // AppColors.grey(0),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1.3,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1.3,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            disabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: Colors.grey,
                width: 1.3,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            hintStyle: hintStyle,
            hintText: hintText,
            suffixIcon: suffixIcon,
            fillColor: backgroundColor ?? Colors.white,
            filled: true,
          ),
          obscureText: isObscureText ?? false,
          // style: TextStyles.font13BlackRegular,
          validator: (value) {
            return validator(value);
          },
        ),
      ],
    );
  }

  _customRegex(AppTextFieldType type, int? max) {
    switch (type) {
      case AppTextFieldType.email:
        return [
          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9@_.]+')),
          LengthLimitingTextInputFormatter(max ?? 250),
        ];
      case AppTextFieldType.password:
        return [
          // FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9@.]+')),
          LengthLimitingTextInputFormatter(max ?? 200),
        ];
      case AppTextFieldType.text:
        return [
          //  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u0600-\u06FF ]+')),
          // FilteringTextInputFormatter.deny(
          //     RegExp(r'[!@#<>?":_`~;[\]\\|=+)(*&^%0-9-]')),
          FilteringTextInputFormatter.deny(RegExp(r'[٠١٢٣٤٥٦٧٨٩]')),
          LengthLimitingTextInputFormatter(max ?? 1000),
        ];
      case AppTextFieldType.number:
        return [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9]+')),
          LengthLimitingTextInputFormatter(max ?? 250),
        ];
      case AppTextFieldType.phone:
        return [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9]+')),
          LengthLimitingTextInputFormatter(max ?? 20),
        ];
      case AppTextFieldType.name:
        return [
          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u0600-\u06FF ]+')),
          FilteringTextInputFormatter.deny(
              RegExp(r'[!@#<>?":_`~;[\]\\|=+)(*&^%0-9-]')),
          FilteringTextInputFormatter.deny(
              RegExp(r'[!@#<>؟"؛٪:_`~;[\]\\|=+)(*&^%0-9-]')),
          FilteringTextInputFormatter.deny(RegExp(r'[٠١٢٣٤٥٦٧٨٩]')),
          LengthLimitingTextInputFormatter(max ?? 50),
        ];
      case AppTextFieldType.price:
        return [
          // FilteringTextInputFormatter.allow(RegExp(r'[0-9]+')),
          FilteringTextInputFormatter.allow(
            RegExp(r'^\d+\.?\d{0,2}'),
          ),




          LengthLimitingTextInputFormatter(max ?? 14),
        ];
      case AppTextFieldType.any:
        return [];
    }
  }

  _customKeyBoard(AppTextFieldType type) {
    switch (type) {
      case AppTextFieldType.email:
        return TextInputType.emailAddress;
      case AppTextFieldType.password:
        return TextInputType.visiblePassword;
      case AppTextFieldType.text:
        return TextInputType.text;
      case AppTextFieldType.number:
        return TextInputType.number;
      case AppTextFieldType.phone:
        return TextInputType.phone;
      case AppTextFieldType.name:
        return TextInputType.text;
      case AppTextFieldType.price:
        return TextInputType.number;
      case AppTextFieldType.any:
        return TextInputType.text;
    }
  }
}