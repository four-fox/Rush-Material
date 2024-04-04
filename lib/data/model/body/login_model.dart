class LoginModel {
  String? fcmToken;
  String? email;
  String? password;

  LoginModel({this.fcmToken,this.email, this.password});

  LoginModel.fromJson(Map<String, dynamic> json) {
    fcmToken = json['fcm_token'];
    email = json['email'];
    password = json['password'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fcm_Token'] = fcmToken;
    data['email'] = email;
    data['password'] = password;
    return data;
  }
}
