import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rush_delivery_boy/utill/color_resources.dart';
import '../../../controller/auth_controller.dart';
import '../../../controller/localization_controller.dart';
import '../../../controller/profile_controller.dart';
import '../../../controller/splash_controller.dart';
import '../../../helper/email_checker.dart';
import '../../../utill/DropDownClass.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../../../utill/styles.dart';
import '../../base/custom_button.dart';
import '../../base/custom_snackbar.dart';
import '../../base/custom_text_field.dart';
import '../../base/signup_textfield.dart';
import '../dashboard/dashboard_screen.dart';
import '../forget_password/forget_password_screen.dart';
import '../forget_password/widget/code_picker_widget.dart';
import 'login_screen.dart';
import 'widget/html_view_screen.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _identityTypeController = TextEditingController();
  final TextEditingController _identityNumberController =
      TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  GlobalKey<FormState>? _formKey;

  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final FocusNode _identityTypeFocus = FocusNode();
  final FocusNode _identityNumberFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  String? _countryDialCode = "+1";
  String? _countryCode = "US";
  String? _fcmToken = "";

  // RegisterModel register = RegisterModel();
  bool isEmailVerified = false;
  bool isBtnPressed = false;
  addUser(AuthController authController) async {
    if (_formKey!.currentState!.validate()) {
      _formKey!.currentState!.save();
      isEmailVerified = true;

      String firstName = _firstNameController.text.trim();
      String lastName = _lastNameController.text.trim();
      String email = _emailController.text.trim();
      String phone = _phoneController.text.trim();
      String phoneNumber =  _phoneController.text.trim();
      String password = _passwordController.text.trim();
      String confirmPassword = _confirmPasswordController.text.trim();
      String address = _addressController.text;
      String identityType = _identityTypeController.text;
      String identityNumber = _identityNumberController.text;

      // if (identityNumber.isEmpty) {
      //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      //     content: Text('Identity Number field is required'),
      //     backgroundColor: Colors.red,
      //   ));
      // } else if (_identityTypeController.text == "") {
      //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      //     content: Text('Identity Type is required'),
      //     backgroundColor: Colors.red,
      //   ));
      // } else

        if (firstName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('first name field is required'),
          backgroundColor: Colors.red,
        ));
      } else if (lastName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("last name field is required"),
          backgroundColor: Colors.red,
        ));
      } else if (email.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("enter valid email address"),
          backgroundColor: Colors.red,
        ));
      } else if (EmailChecker.isNotValid(email)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("enter valid email address"),
          backgroundColor: Colors.red,
        ));
      } else if (phone.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Phone Number is required"),
          backgroundColor: Colors.red,
        ));
      } else if (password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Password is required"),
          backgroundColor: Colors.red,
        ));
      }
      // else if (authController.ListOfIdentityImgs.isEmpty) {
      //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      //     content: Text("Identity Images is required"),
      //     backgroundColor: Colors.red,
      //   ));
      // }
      else if (confirmPassword.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Confirm Password is required"),
          backgroundColor: Colors.red,
        ));
      } else if (password != confirmPassword) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Password Not Match"),
          backgroundColor: Colors.red,
        ));
      } else if (authController.isActiveTerms != true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("You must have to Agree terms & Conditions"),
          backgroundColor: Colors.red,
        ));
      } else {
        print(
            "FName:${_firstNameController.text}\nlName:${_lastNameController.text}\nemail:${_emailController.text}\nphone:${phoneNumber}\npassword:${_passwordController.text}");
        String countryCode = _countryDialCode!.replaceAll('+', '');
        String phone = _phoneController!.text.trim();
        String _password = _passwordController!.text.trim();
        if (phone.isEmpty) {
          showCustomSnackBar('enter_phone_number'.tr);
        } else if (_password.isEmpty) {
          showCustomSnackBar('enter_password'.tr);
        } else if (_password.length < 6) {
          showCustomSnackBar('password_should_be'.tr);
        } else {


          if(isBtnPressed == false){
            isBtnPressed = true;
            Future.delayed(const Duration(seconds: 2), () async{
                isBtnPressed = false;
            });
            try{
              _fcmToken = await FirebaseMessaging.instance.getToken();
            }catch(e){
              print(e);
            }
            authController
                .signup(
              fcmToken:_fcmToken,
                profilePic: authController.image,
                identityImages: authController.ListOfIdentityImgs,
                fName: firstName,
                lName: lastName,
                countryCode: countryCode,
                phone: phoneNumber,
                email: email,
                password: password,
                confirmPassword: confirmPassword,
                address: address,
                identityType: _identityTypeController.text,
                identityNumber: _identityNumberController.text)
                .then((status) async {
              if (status.isSuccess) {
                showCustomSnackBar(status.message, isError: false);
                Get.offAll(const LoginScreen());
                authController.ListOfIdentityImgs.clear();
              } else {

                if(status.message == '403'){
                  showCustomSnackBar("Phone number or Email already exist");
                }else{
                  showCustomSnackBar(status.message);
                }



              }

            });
          }

        }

        // register.fName = _firstNameController.text;
        // register.lName = _lastNameController.text;
        // register.email = _emailController.text;
        // register.phone = phoneNumber;
        // register.password = _passwordController.text;
        // await Provider.of<AuthProvider>(context, listen: false)
        //     .registration(register, route);
      }
    } else {
      isEmailVerified = false;
    }
  }

  @override
  void initState() {
    super.initState();

    // if(GetPlatform.isAndroid ){
      FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance; // Change here
      _firebaseMessaging.getToken().then((token){
        _fcmToken = token;
        print("token auth $token");
      });
    // }else{
    //   _fcmToken = "ReplaceableString";
    // }
    _formKey = GlobalKey<FormState>();
  }

  @override
  void dispose() {
    _emailController!.dispose();
    _passwordController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).canvasColor,
      body: Padding(
        padding: EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Form(
          key: _formKey,
          child: GetBuilder<AuthController>(
            builder: (authController) {
              return ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  SizedBox(height: Dimensions.topSpace),
                  Padding(
                    padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
                    child: Image.asset(
                      "assets/icon/rushLogo.png",
                      height: 20,
                      fit: BoxFit.scaleDown,
                      matchTextDirection: true,
                    ),
                  ),
                  Center(
                      child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(AppConstants.appName,
                              style: rubikMedium.copyWith(
                                  fontSize: Dimensions.fontSizeLarge)),
                          Text(' APP',
                              style: rubikMedium.copyWith(
                                  fontSize: Dimensions.fontSizeLarge,
                                  color: Get.isDarkMode
                                      ? Theme.of(context)
                                          .hintColor
                                          .withOpacity(.5)
                                      : Theme.of(context).primaryColor)),
                        ],
                      ),
                      SizedBox(height: Dimensions.paddingSizeDefault),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text('${'welcome_to'.tr} ${AppConstants.companyName}',
                              style: rubikMedium.copyWith(
                                  fontSize: Dimensions.fontSizeExtraLarge,
                                  color: Get.isDarkMode
                                      ? Theme.of(context)
                                          .hintColor
                                          .withOpacity(.5)
                                      : Theme.of(context).primaryColor)),
                          SizedBox(width: 40, child: Image.asset(Images.hand))
                        ],
                      ),
                      Stack(
                        children: [
                          authController.image != null
                              ? GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) =>
                                          ProfilePictureDialog(
                                        imageFile: authController.image!.path
                                            .toString(),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    height: MediaQuery.of(context).size.height *
                                        .14,
                                    width:
                                        MediaQuery.of(context).size.width * .28,
                                    alignment: Alignment.center,
                                    child: Padding(
                                      padding: const EdgeInsets.all(18.0),
                                      // child:controller.croppedFileData != null ? Image.file(File(controller.croppedFileData!.path.toString())):Image.asset(Consts.UploadImage),
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(100),
                                      image: DecorationImage(
                                          image: FileImage(File(authController
                                              .image!.path
                                              .toString())),
                                          fit: BoxFit.fill),
                                      // borderRadius: BorderRadius.circular(100),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: <Color>[
                                          Theme.of(context).primaryColor,
                                          Theme.of(context).canvasColor
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  height:
                                      MediaQuery.of(context).size.height * .14,
                                  width:
                                      MediaQuery.of(context).size.width * .28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                        image: NetworkImage(
                                            "https://www.itdp.org/wp-content/uploads/2021/06/avatar-man-icon-profile-placeholder-260nw-1229859850-e1623694994111.jpg"),
                                        fit: BoxFit.fill),
                                    borderRadius: BorderRadius.circular(100),
                                    // gradient: LinearGradient(
                                    //   begin: Alignment.topCenter,
                                    //   end: Alignment.bottomCenter,
                                    //   colors: <Color>[primarycolor, secondarycolor],
                                    // ),
                                  ),
                                ),
                          Positioned(
                            bottom: 0,
                            right: 1,
                            child: GestureDetector(
                              onTap: () {
                                authController
                                    .showGetProfileImageSheet(context);
                              },
                              child: Icon(
                                Icons.camera_alt,
                                color: Theme.of(context).primaryColor,
                                size: 30,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )),
                  SizedBox(height: Dimensions.loginSpace),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Sign Up",
                          style: rubikMedium.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: Get.isDarkMode
                                  ? Theme.of(context).hintColor.withOpacity(.5)
                                  : Theme.of(context).primaryColor)),
                      SizedBox(height: Dimensions.fontSizeExtraSmall),
                      Text('to_reach_your_customer_destination'.tr,
                          style: rubikRegular.copyWith(
                              color: Theme.of(context).hintColor)),
                    ],
                  ),
                  SizedBox(height: Dimensions.loginSpace),
                  Column(
                    children: [
                      // for first and last name
                      Container(
                        margin: const EdgeInsets.only(left: 15, right: 15),
                        child: Row(
                          children: [
                            Expanded(
                                child: SignupTextField(
                              isBorder: true,
                              hintText: "First Name",
                              textInputType: TextInputType.name,
                              focusNode: _fNameFocus,
                              nextNode: _lNameFocus,
                              isPhoneNumber: false,
                              capitalization: TextCapitalization.words,
                              controller: _firstNameController,
                            )),
                            SizedBox(width: Dimensions.paddingSizeDefault),
                            Expanded(
                                child: SignupTextField(
                              isBorder: true,
                              hintText: "Last Name",
                              focusNode: _lNameFocus,
                              nextNode: _emailFocus,
                              capitalization: TextCapitalization.words,
                              controller: _lastNameController,
                            )),
                          ],
                        ),
                      ),

                      Container(
                        margin: EdgeInsets.only(
                            left: Dimensions.marginSizeDefault,
                            right: Dimensions.marginSizeDefault,
                            top: Dimensions.marginSizeSmall),
                        child: SignupTextField(
                          isBorder: true,
                          hintText: "Enter Your Email",
                          focusNode: _emailFocus,
                          nextNode: _phoneFocus,
                          textInputType: TextInputType.emailAddress,
                          controller: _emailController,
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.only(
                            left: Dimensions.marginSizeDefault,
                            right: Dimensions.marginSizeDefault,
                            top: Dimensions.marginSizeSmall),
                        child: Row(children: [
                          CodePickerWidget(
                            onChanged: (CountryCode countryCode) {
                              _countryDialCode = countryCode.dialCode;
                              _countryCode = countryCode.code;
                            },
                            initialSelection: _countryCode,
                            // favorite: [
                            //   _countryDialCode!,
                            //   _countryDialCode!,
                            //   _countryDialCode!,
                            // ],
                            showDropDownButton: true,
                            padding: EdgeInsets.zero,
                            showFlagMain: true,
                            textStyle: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .color),
                          ),
                          Expanded(
                              child: SignupTextField(
                            isBorder: true,
                            hintText: "Enter Phone Number",
                            controller: _phoneController,
                            focusNode: _phoneFocus,
                            nextNode: _passwordFocus,
                            isPhoneNumber: true,
                            textInputAction: TextInputAction.next,
                            textInputType: TextInputType.phone,
                          )),
                        ]),
                      ),

                      Container(
                        margin: const EdgeInsets.only(
                            left: Dimensions.marginSizeDefault,
                            right: Dimensions.marginSizeDefault,
                            top: Dimensions.marginSizeSmall),
                        child: SignupTextField(
                          isPassword: true,
                          isShowSuffixIcon: true,
                          isBorder: true,
                          hintText: "Password",
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          nextNode: _confirmPasswordFocus,
                          textInputAction: TextInputAction.next,
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.only(
                            left: Dimensions.marginSizeDefault,
                            right: Dimensions.marginSizeDefault,
                            top: Dimensions.marginSizeSmall),
                        child: SignupTextField(
                          isShowSuffixIcon: true,
                          isPassword: true,
                          hintText: "Re-Enter Password",
                          isBorder: true,
                          controller: _confirmPasswordController,
                          focusNode: _confirmPasswordFocus,
                          textInputAction: TextInputAction.done,
                        ),
                      ),

                      SizedBox(height: 10),

                      SizedBox(
                        width: MediaQuery.of(context).size.width * .85,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Optional",
                                    style: rubikMedium.copyWith(
                                        fontSize: 10,color: Colors.grey
                                    )),
                                SizedBox(height: 5),
                                Container(
                                  width: MediaQuery.of(context).size.width * .4,
                                  padding: EdgeInsets.symmetric(horizontal: 2),
                                  decoration: BoxDecoration(
                                      color: Color(0xffFFFFFF),
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                          color: Theme.of(context).hintColor)),
                                  child: DropDownClass(
                                      list: [
                                        "Passport",
                                        "Driving License",
                                        "Identity Card",
                                        "Company ID"
                                      ],
                                      hint: "Select Identity",
                                      dropDownColor: Colors.white,
                                      listener: (val) {
                                        _identityTypeController.text = val;
                                      }),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Optional",
                                    style: rubikMedium.copyWith(
                                        fontSize: 10,color: Colors.grey
                                    )),
                                SizedBox(height: 5),
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * .4,
                                  child: SignupTextField(
                                    isBorder: true,
                                    hintText: "Identity Number",
                                    textInputType: TextInputType.name,
                                    focusNode: _identityNumberFocus,
                                    nextNode: _addressFocus,
                                    isPhoneNumber: false,
                                    capitalization: TextCapitalization.words,
                                    controller: _identityNumberController,
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),

                      SizedBox(height: 10),

                      SizedBox(
                        width: MediaQuery.of(context).size.width * .85,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            authController.ListOfIdentityImgs.length <= 1
                                ? GestureDetector(
                                    onTap: () {
                                      authController
                                          .showGetProfileImageSheetIdentity(
                                              context);
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      height: 30,
                                      width: 100,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).primaryColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text("Add Images",
                                          style: rubikMedium.copyWith(
                                              fontSize: 12,
                                              color: Colors.white)),
                                    ),
                                  )
                                : SizedBox.shrink(),
                            SizedBox(
                              width: 10,
                            ),
                            SizedBox(
                                width: MediaQuery.of(context).size.width * .55,
                                height: 40,
                                child: ListView.builder(
                                  itemCount:
                                      authController.ListOfIdentityImgs.length,
                                  scrollDirection: Axis.horizontal,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: EdgeInsets.all(2),
                                      child: GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) =>
                                                ProfilePictureDialog(
                                              imageFile: authController
                                                  .ListOfIdentityImgs[index]
                                                  .path
                                                  .toString(),
                                            ),
                                          );
                                        },
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              height: 40,
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  .1,
                                              decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                  image: DecorationImage(
                                                      image: FileImage(File(
                                                          authController
                                                              .ListOfIdentityImgs[
                                                                  index]
                                                              .path
                                                              .toString())),
                                                      fit: BoxFit.fill)),
                                            ),
                                            Positioned(
                                                right: -5,
                                                top: -5,
                                                child: GestureDetector(
                                                    onTap: () {
                                                      authController
                                                              .ListOfIdentityImgs
                                                          .remove(authController
                                                                  .ListOfIdentityImgs[
                                                              index]);
                                                      authController.update();
                                                    },
                                                    child: Icon(
                                                      Icons.cancel,
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                      size: 20,
                                                    )))
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ))
                          ],
                        ),
                      ),

                      SizedBox(height: 10),

                      SizedBox(
                        width: MediaQuery.of(context).size.width * .85,
                        child: SignupTextField(
                          isBorder: true,
                          hintText: "Address",
                          textInputType: TextInputType.name,
                          focusNode: _addressFocus,
                          nextNode: _addressFocus,
                          isPhoneNumber: false,
                          capitalization: TextCapitalization.words,
                          controller: _addressController,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: (){
                            authController.toggleActiveTerms();
                          },
                          child: Container(
                            width: Dimensions.rememberMeSizeDefault,
                            height: Dimensions.rememberMeSizeDefault,
                            decoration: BoxDecoration(
                                color: authController.isActiveTerms
                                    ? Theme.of(context).primaryColor
                                    : ColorResources.colorWhite,
                                border: Border.all(
                                    color: authController.isActiveTerms
                                        ? Colors.transparent
                                        : Theme.of(context).highlightColor),
                                borderRadius: BorderRadius.circular(3)),
                            child: authController.isActiveTerms
                                ? Icon(Icons.done,
                                    color: ColorResources.colorWhite,
                                    size: Dimensions.rememberMeSizeDefault)
                                : const SizedBox.shrink(),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Agree our',
                          style: rubikRegular.copyWith(
                            color: Get.isDarkMode
                                ? Theme.of(context).hintColor.withOpacity(.5)
                                : Theme.of(context).primaryColor,
                          ),
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        GestureDetector(

                          onTap: (){
                            Get.to(() => HtmlViewScreen(
                                title: 'terms_and_conditions'.tr,
                                url: Get.find<SplashController>()
                                    .configModel!
                                    .termsConditions));
                          },
                          child: Text(
                            'terms_and_conditions'.tr,
                            style: rubikRegular.copyWith(
                                color: Get.isDarkMode
                                    ? Theme.of(context)
                                        .hintColor
                                        .withOpacity(.5)
                                    : Theme.of(context).primaryColor,
                                decoration: TextDecoration.underline),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(
                        left: Dimensions.marginSizeLarge,
                        right: Dimensions.marginSizeLarge,
                        bottom: Dimensions.marginSizeLarge,
                        top: Dimensions.marginSizeLarge),
                    child:

                        // Provider.of<AuthProvider>(context).isLoading
                        //     ? Center(
                        //   child: CircularProgressIndicator(
                        //     valueColor: AlwaysStoppedAnimation<Color>(
                        //       Theme.of(context).primaryColor,
                        //     ),
                        //   ),
                        // )
                        //     :

                        CustomButton(
                      onTap: () {
                        addUser(authController);
                      },
                      btnTxt: 'SignUp',
                    ),
                  )
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
