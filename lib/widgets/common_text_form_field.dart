import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_color.dart';
import '../theme/app_theme.dart';

class CommonTextFormField extends StatefulWidget {
  const CommonTextFormField({
    super.key,
    required this.txt,
    required this.hint,
    this.ctr,
    this.onTap,
    required this.readOnly,
    required this.isObscure,
    this.inputFormatters,
    required this.textInputType,
  });

  final String txt;
  final String hint;
  final TextEditingController? ctr;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType textInputType;
  final bool readOnly;
  final bool isObscure;
  final VoidCallback? onTap;

  @override
  State<CommonTextFormField> createState() => _CommonTextFormFieldState();
}

class _CommonTextFormFieldState extends State<CommonTextFormField> {
  late bool _passwordVisible;

  @override
  void initState() {
    super.initState();
    _passwordVisible = true;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      child: TextFormField(
        autovalidateMode: AutovalidateMode.always,
        inputFormatters: widget.inputFormatters,
        controller: widget.ctr,
        autofocus: false,
        obscureText: widget.isObscure ? _passwordVisible : false,
        cursorColor: AppColor.primaryColor,
        readOnly: widget.readOnly,
        style: kTextStyle1.copyWith(
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
        onTap: widget.onTap,
        keyboardType: widget.textInputType,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: widget.hint,
          labelStyle: const TextStyle(color: AppColor.primaryColor),
          suffixIcon: widget.isObscure
              ? IconButton(
            onPressed: () {
              setState(() {
                _passwordVisible = !_passwordVisible;
              });
            },
            icon: Icon(
              _passwordVisible ? Icons.visibility_off : Icons.visibility,
              color: AppColor.primaryColor,
            ),
          )
              : null,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          //labelText: txt,
          hintStyle: kTextStyle2.copyWith(color: AppColor.colorGray12),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 15,
          ),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              gapPadding: 10,
              borderSide: const BorderSide(color: AppColor.primaryColor)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              gapPadding: 10,
              borderSide: const BorderSide(color: AppColor.primaryColor)),
        ),
      ),
    );
  }
}
