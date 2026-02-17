import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart' as form;
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rush_delivery_boy/data/api/api_client.dart';
import 'package:rush_delivery_boy/data/model/response/userinfo_model.dart';
import 'package:rush_delivery_boy/utill/app_constants.dart';
import 'package:http_parser/http_parser.dart';

class AuthRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  AuthRepo({required this.apiClient, required this.sharedPreferences});

  Future<Response> login(
      fcmToken,String countryCode, String phone, String password) async {
    return await apiClient.postData(AppConstants.loginUri,
        {"country_code": countryCode, "phone": phone, "password": password,"fcm_token": fcmToken});
  }

  Future SignUp(
      {fcmToken,
      profilePic,
      fName,
      lName,
      countryCode,
      phone,
      email,
      password,
      confirmPassword,
      identityType,
      List? identityImages,
      identityNumber,
      address}) async {
    http.MultipartRequest request = http.MultipartRequest(
        'POST', Uri.parse('${AppConstants.baseUri}${AppConstants.signupUri}'));
    request.headers.addAll(<String, String>{"Accept": "application/json"});

    if (identityImages != null) {
      for (int i = 0; i < identityImages.length; i++) {
        File pickedFileIdentity = File(identityImages[i].path);
        request.files.add(http.MultipartFile(
            'identity_image[]',
            pickedFileIdentity.readAsBytes().asStream(),
            pickedFileIdentity.lengthSync(),
            contentType: MediaType("image", pickedFileIdentity.path.split('.').last),
            filename: pickedFileIdentity.path.split('/').last));
      }
    }
    if (profilePic != null) {
      File pickedFile = File(profilePic.path);
      request.files.add(http.MultipartFile(
          'image', pickedFile.readAsBytes().asStream(), pickedFile.lengthSync(),
          filename: pickedFile.path.split('/').last));
    }
    Map<String, String> _fields = {};

    _fields.addAll(<String, String>{
      // "image": profilePic,
      "fcm_token": fcmToken,
      "f_name": fName,
      "l_name": lName,
      "country_code": countryCode,
      "phone": phone,
      "email": email,
      "password": password,
      "confirm_password": confirmPassword,
    if(identityType != null)  "identity_type": identityType,
      if(identityNumber != null)  "identity_number": identityNumber,
      "address": address
    });

    request.  fields.addAll(_fields);
    if (kDebugMode) {
      print('========>$profilePic/${_fields.toString()}');
    }
    final response = await http.post( Uri.parse('${AppConstants.baseUri}${AppConstants.signupUri}',),headers: request.headers,body: _fields);
    return response;

    // return await apiClient.postData(AppConstants.signupUri,
    //     {
    //
    //     });
  }

  Future<http.StreamedResponse> updateProfile(UserInfoModel userInfoModel,
      String password, File? file, String token) async {
    http.MultipartRequest request = http.MultipartRequest('POST',
        Uri.parse('${AppConstants.baseUri}${AppConstants.profileUpdateUri}'));
    request.headers.addAll(<String, String>{'Authorization': 'Bearer $token'});
    // request.headers.addAll(<String, String>{'Authorization': 'Bearer r6xmCXl8nVFDJmn0GbQ3dkE3JPeJ6NoJ1VsxSWNvYEjDngThU8'});
    if (file != null) {
      request.files.add(http.MultipartFile(
          'image', file.readAsBytes().asStream(), file.lengthSync(),
          filename: file.path.split('/').last));
    }
    Map<String, String> _fields = {};

    _fields.addAll(<String, String>{
      '_method': 'put',
      'f_name': userInfoModel.fName!,
      'l_name': userInfoModel.lName!,
      'address': userInfoModel.address!,
      'password': password,
      'confirm_password': password,
    });

    request.fields.addAll(_fields);
    if (kDebugMode) {
      print('========>$file/${_fields.toString()}');
    }
    http.StreamedResponse response = await request.send();
    return response;
  }

  Future<bool> saveUserToken(String token, id) async {
    apiClient.token = token;

    if (id != null) {
      await sharedPreferences!.setString(AppConstants.userId, id);
    }

    apiClient.updateHeader(
        token, sharedPreferences.getString(AppConstants.languageCode));
    return await sharedPreferences.setString(AppConstants.token, token);
  }

  // Future<Response> updateToken() async {
  //   String? _deviceToken;
  //   if (GetPlatform.isIOS) {
  //     NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
  //       alert: true, announcement: false, badge: true, carPlay: false,
  //       criticalAlert: false, provisional: false, sound: true,
  //     );
  //     if(settings.authorizationStatus == AuthorizationStatus.authorized) {
  //       _deviceToken = await _saveDeviceToken();
  //       debugPrint('=========>Device Token ======$_deviceToken');
  //     }
  //   }else {
  //     _deviceToken = await _saveDeviceToken();
  //     debugPrint('=========>Device Token ======$_deviceToken');
  //   }
  //   if(!GetPlatform.isWeb) {
  //     FirebaseMessaging.instance.subscribeToTopic('six_valley_delivery');
  //   }
  //   return await apiClient.postData(AppConstants.tokenUri,
  //
  //       {"_method": "put", "fcm_token": _deviceToken},
  //     headers:  {
  //       'Content-Type': 'application/json; charset=UTF-8',
  //       'Authorization': 'Bearer ${sharedPreferences.get(AppConstants.token)}'
  //     },
  //   );
  // }
  //
  //
  // Future<String?> _saveDeviceToken() async {
  //   String? _deviceToken = '';
  //   if(!GetPlatform.isWeb) {
  //     _deviceToken = await (FirebaseMessaging.instance.getToken());
  //   }
  //   return _deviceToken;
  // }

  String getUserToken() {
    return sharedPreferences.getString(AppConstants.token) ?? "";
  }

  bool isLoggedIn() {
    return sharedPreferences.containsKey(AppConstants.token);
  }

  Future<bool> clearSharedData() async {
    if (!GetPlatform.isWeb) {
      apiClient.postData(
          AppConstants.tokenUri, {"_method": "put", "fcm_token": 'no'});
    }
    await sharedPreferences.remove(AppConstants.token);
    return true;
  }

  // for  Remember Email
  Future<void> saveUserNumberAndPassword(String number, String password) async {
    try {
      await sharedPreferences.setString(AppConstants.userPassword, password);
      await sharedPreferences.setString(AppConstants.userEmail, number);
    } catch (e) {
      rethrow;
    }
  }

  String getUserEmail() {
    return sharedPreferences.getString(AppConstants.userEmail) ?? "";
  }

  String getUserPassword() {
    return sharedPreferences.getString(AppConstants.userPassword) ?? "";
  }

  Future<bool> clearUserNumberAndPassword() async {
    await sharedPreferences.remove(AppConstants.userPassword);
    return await sharedPreferences.remove(AppConstants.userEmail);
  }
}
