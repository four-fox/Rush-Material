import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_delivery_boy/controller/profile_controller.dart';
import 'package:sixvalley_delivery_boy/data/model/response/response_model.dart';
import 'package:sixvalley_delivery_boy/data/model/response/userinfo_model.dart';
import 'package:sixvalley_delivery_boy/data/repository/auth_repo.dart';
import 'package:sixvalley_delivery_boy/view/base/custom_snackbar.dart';

import '../utill/app_constants.dart';
import '../utill/styles.dart';
import '../view/base/custom_button.dart';

class AuthController extends GetxController implements GetxService {
  final AuthRepo authRepo;
  AuthController({required this.authRepo});

  final bool _notification = true;
  XFile? _pickedFile;
  final String _loginErrorMessage = '';
  String get loginErrorMessage => _loginErrorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool get notification => _notification;
  XFile? get pickedFile => _pickedFile;

  File? file;
  final picker = ImagePicker();

  int _selectionTabIndex = 1;
  int get selectionTabIndex => _selectionTabIndex;

  UserInfoModel? _userInfoModel;
  UserInfoModel? get userInfoModel => _userInfoModel;

  void choose() async {
    final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
        maxHeight: 500,
        maxWidth: 500);
    if (pickedFile != null) {
      file = File(pickedFile.path);
    }
    update();
  }

  void setIndexForTabBar(int index, {bool isNotify = true}) {
    _selectionTabIndex = index;
    if (isNotify) {
      update();
    }
  }

  Future<ResponseModel> login(
      fcmToken,String countryCode, String phone, String password) async {
    _isLoading = true;
    update();
    Response response = await authRepo.login(fcmToken,countryCode, phone, password);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      String userId = response.body["data"]["id"].toString();
      authRepo.saveUserToken(response.body['token'],userId);
      SharedPreferences? sharedPreferences = await SharedPreferences.getInstance();
      await sharedPreferences.setString(AppConstants.token, response.body['token']);
      print("getter Token : ${sharedPreferences.getKeys()}");
      // await authRepo.updateToken();
      responseModel = ResponseModel(true, 'successful');
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    _isLoading = false;
    update();
    return responseModel;
  }

  void pickImage() async {
    _pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    update();
  }


  Future<ResponseModel> signup(
  {fcmToken,profilePic,imageList,fName,lName,countryCode,phone,address,email,password,confirmPassword,identityType,identityNumber,identityImages}) async {
    _isLoading = true;
    update();
   final response = await authRepo.SignUp(fcmToken: fcmToken,profilePic: profilePic,fName:fName,lName:lName,countryCode: countryCode,phone: phone,address:address ,email: email, password: password,confirmPassword:confirmPassword ,identityType:identityType ,identityNumber:identityNumber ,identityImages: identityImages);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      // authRepo.saveUserToken(response.body['token']);

      // await authRepo.updateToken();
      responseModel = ResponseModel(true, 'successful');

    } else {


      responseModel = ResponseModel(false, "${response.statusCode}");
    }
    _isLoading = false;
    update();
    return responseModel;
  }


  Future<ResponseModel> updateUserInfo(
      UserInfoModel updateUserModel, String pass) async {
    _isLoading = true;
    update();

    ResponseModel responseModel;
final token = Get.find<AuthController>().getUserToken();
print("getter Token : $token");
    http.StreamedResponse response = await authRepo.updateProfile(
        updateUserModel, pass, file, Get.find<AuthController>().getUserToken());
    _isLoading = false;
    if (response.statusCode == 200) {
      Get.find<ProfileController>().getProfile();
      Map map = jsonDecode(await response.stream.bytesToString());
      String? message = map["message"];
      _userInfoModel = updateUserModel;
      responseModel = ResponseModel(true, message);
      Get.back();
      showCustomSnackBar(message, isError: false);
    } else {
      responseModel = ResponseModel(
          false, '${response.statusCode} ${response.reasonPhrase}');
    }
    update();
    return responseModel;
  }

  // Future<void> updateToken() async {
  //   await authRepo.updateToken();
  // }

  String _verificationCode = '';

  String get verificationCode => _verificationCode;

  void updateVerificationCode(String query) {
    _verificationCode = query;
    update();
  }

  bool _isActiveRememberMe = false;
  bool _isActiveTerms = false;

  bool get isActiveRememberMe => _isActiveRememberMe;
  bool get isActiveTerms => _isActiveTerms;

  void toggleRememberMe() {
    _isActiveRememberMe = !_isActiveRememberMe;
    update();
  }

  void toggleActiveTerms() {
    _isActiveTerms = !_isActiveTerms;
    update();
  }

  bool isLoggedIn() {
    return authRepo.isLoggedIn();
  }

  Future<bool> clearSharedData() async {
    return await authRepo.clearSharedData();
  }

  void saveUserNumberAndPassword(String number, String password) {
    authRepo.saveUserNumberAndPassword(number, password);
  }

  String getUserEmail() {
    return authRepo.getUserEmail();
  }

  String getUserPassword() {
    return authRepo.getUserPassword();
  }

  Future<bool> clearUserEmailAndPassword() async {
    return authRepo.clearUserNumberAndPassword();
  }

  String getUserToken() {
    return authRepo.getUserToken();
  }

  void initData() {
    _pickedFile = null;
  }



  // Replace with your actual file paths or use FilePicker to pick files
  List<XFile> ListOfIdentityImgs = [];


  Future pickImageGallaryIdendity() async {
    try {
      final pickedFile =
      await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {


        ListOfIdentityImgs.add(pickedFile) ;
        // await cropImage();
        Get.back();
        update();
      }
    } catch (e) {
      print("Error Here: $e");
    }
  }

  Future captureImageIdendity() async {
    try {
      final pickedFile =
      await ImagePicker().pickImage(source: ImageSource.camera);
      if (pickedFile != null) {

        ListOfIdentityImgs.add(pickedFile) ;
        // await cropImage();
        Get.back();
        update();
      }
    } catch (e) {
      print("Error Here: $e");
    }
  }


  void showGetProfileImageSheetIdentity(context) {
    showModalBottomSheet(
      backgroundColor: Colors.black.withOpacity(.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(40),
          topLeft: Radius.circular(40),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        return Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 8.0),
              Center(
                child: Container(
                  width: 40,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              SizedBox(height: 16.0),
              GestureDetector(
                onTap: () {
                  captureImageIdendity();
                },
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.camera_alt, color: Colors.white, size: 38),
                      SizedBox(width: 12.0),
                      Text("Capture Image",
                          style: TextStyle(
                              color: Colors.white,
                              fontFamily: "SFProDisplay-Bold",
                              fontSize: 15))
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                height: 2,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(height: 16.0),
              GestureDetector(
                onTap: () {
                  pickImageGallaryIdendity();
                },
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.photo_library_sharp,
                          color: Colors.white, size: 38),
                      SizedBox(width: 12.0),
                      Text("Upload from Gallery",
                          style: TextStyle(
                              color: Colors.white,
                              fontFamily: "SFProDisplay-Bold",
                              fontSize: 15))
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.0),
            ],
          ),

        );
      },
    );
  }


  // Replace with your actual image path or use ImagePicker to pick an image
  XFile? image ;

  Future pickImageGallary() async {
    try {
      final pickedFile =
      await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {


        image = pickedFile;
        // await cropImage();
        Get.back();
        update();
      }
    } catch (e) {
      print("Error Here: $e");
    }
  }

  Future captureImage() async {
    try {
      final pickedFile =
      await ImagePicker().pickImage(source: ImageSource.camera);
      if (pickedFile != null) {

        image = pickedFile;
        // await cropImage();
        Get.back();
   update();
      }
    } catch (e) {
      print("Error Here: $e");
    }
  }




  void showGetProfileImageSheet(context) {
    showModalBottomSheet(
      backgroundColor: Colors.black.withOpacity(.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(40),
          topLeft: Radius.circular(40),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        return Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 8.0),
              Center(
                child: Container(
                  width: 40,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              SizedBox(height: 16.0),
              GestureDetector(
                onTap: () {
                captureImage();
                },
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.camera_alt, color: Colors.white, size: 38),
                      SizedBox(width: 12.0),
                      Text("Capture Image",
                          style: TextStyle(
                              color: Colors.white,
                              fontFamily: "SFProDisplay-Bold",
                              fontSize: 15))
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                height: 2,
                color: Theme.of(context).primaryColor,
              ),
              SizedBox(height: 16.0),
              GestureDetector(
                onTap: () {
                  pickImageGallary();
                },
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.photo_library_sharp,
                          color: Colors.white, size: 38),
                      SizedBox(width: 12.0),
                      Text("Upload from Gallery",
                          style: TextStyle(
                              color: Colors.white,
                              fontFamily: "SFProDisplay-Bold",
                              fontSize: 15))
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.0),
            ],
          ),
        );
      },
    );
  }



}
// Dialog popup widget to show the enlarged profile picture
class ProfilePictureDialog extends StatelessWidget {
  ProfilePictureDialog({Key? key, required this.imageFile}) : super(key: key);
  final String imageFile;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GestureDetector(
        onTap: () {
          // Close the dialog when the profile picture is tapped
          Navigator.pop(context);
        },
        child: Hero(
          tag: 'profile_picture', // Use the same tag as in the original screen
          child: Container(
            height: 450,
            width: 400,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              image: DecorationImage(
                  image: FileImage(File(imageFile)), fit: BoxFit.fill),
            ),
          ),
        ),
      ),
    );
  }
}


// Dialog popup widget to show the enlarged profile picture
class profileVerificationDialog extends StatelessWidget {
  profileVerificationDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child:
      Container(
        width: 300,
        height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: Colors.white
          ),
        child:       Column(children: [
          SizedBox(height: 30,),
            SizedBox(
                height: 100,
                child: Image.asset("assets/image/login.png")),
          SizedBox(height: 10,),
          Text("Account Not Verified",
              style: rubikBold.copyWith(fontSize: 20,
                  color: Get.isDarkMode
                      ? Theme.of(context)
                      .hintColor
                      .withOpacity(.5)
                      : Theme.of(context).primaryColor),),
          SizedBox(height:2,),
          SizedBox(
           width: 250,
            child: Text("Wait for Admin to verify your account. After verification , you can login and proceed.",textAlign: TextAlign.center,
                style: TextStyle(
                    color:Theme.of(context).primaryColor,
                    fontFamily: "SFProDisplay-Bold",
                    fontSize: 15)),
          ),
          SizedBox(height:10,),

          SizedBox(
            width: 100,
            height: 35,
            child: CustomButton(
              btnTxt: "OK!",
              onTap:(){
                Navigator.pop(context);
              }
            ),
          ),

        ],)
      )




    );
  }
}