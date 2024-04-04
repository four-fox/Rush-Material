import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../utill/color_resources.dart';
import '../../utill/dimensions.dart';
import '../../utill/styles.dart';


extension EmailValidator on String {
  bool isValidEmail() {
    return RegExp(
        r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$')
        .hasMatch(this);
  }
}

class SignupTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? textInputType;
  final int? maxLine;
  final FocusNode? focusNode;
  final FocusNode? nextNode;
  final TextInputAction? textInputAction;
  final bool isPhoneNumber;
  final bool isValidator;
  final String? validatorMessage;
  final Color? fillColor;
  final TextCapitalization capitalization;
  final bool isBorder;
  final TextAlign? textAlign;
  final bool isEnable;
  final bool isPassword;
  final bool isShowSuffixIcon;
  final bool isIcon;
  final String? suffixIconUrl;
  const SignupTextField(
      {Key? key, this.controller,this.isShowSuffixIcon=false,this.isIcon = false,this.suffixIconUrl,
        this.isPassword = false,
        this.hintText,
        this.textInputType,
        this.maxLine,
        this.focusNode,
        this.nextNode,
        this.textInputAction,
        this.isPhoneNumber = false,
        this.isValidator=false,
        this.validatorMessage,
        this.capitalization = TextCapitalization.none,
        this.fillColor,
        this.isBorder = false, this.textAlign,
        this.isEnable = true,
      }) : super(key: key);

  @override
  State<SignupTextField> createState() => _SignupTextFieldState();
}

class _SignupTextFieldState extends State<SignupTextField> {
  bool _obscureText = true;
  @override
  Widget build(context) {
    return Container(alignment: Alignment.centerLeft,
      width: double.infinity,
      decoration: BoxDecoration(
        border: widget.isBorder? Border.all(width: .8,color: Colors.grey.withOpacity(0.3)):null,
        color: Colors.white,
        borderRadius: widget.isPhoneNumber ? const BorderRadius.only(topRight: Radius.circular(6), bottomRight: Radius.circular(6)) : BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 1)) // changes position of shadow
        ],
      ),
      child: TextFormField(style:Theme.of(context).textTheme.displayMedium!.copyWith(color: Theme.of(context).highlightColor, fontSize: Dimensions.fontSizeDefault),
        textAlign: widget.textAlign != null? widget.textAlign! : widget.isBorder? TextAlign.start:TextAlign.start,
        controller: widget.controller,
        maxLines: widget.maxLine ?? 1,
        textCapitalization: widget.capitalization,
        maxLength: widget.isPhoneNumber ? 15 : null,
        focusNode: widget.focusNode,
        keyboardType: widget.textInputType ?? TextInputType.text,
        obscureText: widget.isPassword ? _obscureText : false,
        //keyboardType: TextInputType.number,
        enabled: widget.isEnable,
        initialValue: null,
        textInputAction: widget.textInputAction ?? TextInputAction.next,
        onFieldSubmitted: (v) {
          FocusScope.of(context).requestFocus(widget.nextNode);
        },
        //autovalidate: true,
        inputFormatters: [widget.isPhoneNumber ? FilteringTextInputFormatter.digitsOnly : FilteringTextInputFormatter.singleLineFormatter],
        validator: (input){
          if(input!.isEmpty){
            if(widget.isValidator){
              return widget.validatorMessage??"";
            }
          }
          return null;

        },
        decoration: InputDecoration(

          suffixIcon: widget.isShowSuffixIcon
              ? widget.isPassword
              ? IconButton(
              icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility , color: Theme.of(context).highlightColor),
              onPressed: _toggle)
              : widget.isIcon
              ? Padding(
            padding:  EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: Dimensions.paddingSizeSmall),
            child: Image.asset(
              widget.suffixIconUrl!,
              width: 15,
              height: 15,
            ),
          )
              : null
              : null,
          hintText: widget.hintText ?? '',
          filled: widget.fillColor != null,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 15),
          isDense: true,
          counterText: '',
          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).primaryColor)),
          hintStyle: Theme.of(context).textTheme.displayMedium!.copyWith(fontSize: Dimensions.fontSizeDefault,
              color:Get.isDarkMode? Theme.of(context).hintColor.withOpacity(.5): ColorResources.colorGreyChateau),
          errorStyle: const TextStyle(height: 1.5),
          border: InputBorder.none,
        ),
      ),
    );
  }
  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }
}
