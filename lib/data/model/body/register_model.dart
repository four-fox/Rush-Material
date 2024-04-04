class RegisterModel {

  String? fcmToken;
  String? email;
  String? password;
  String? fName;
  String? lName;
  String? phone;
  String? socialId;
  String? loginMedium;

  RegisterModel({this.fcmToken,this.email, this.password, this.fName, this.lName, this.socialId,this.loginMedium});

  RegisterModel.fromJson(Map<String, dynamic> json) {
    fcmToken = json['fcm_token'];
    email = json['email'];
    password = json['password'];
    fName = json['f_name'];
    lName = json['l_name'];
    phone = json['phone'];
    socialId = json['social_id'];
    loginMedium = json['login_medium'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fcm_token'] = fcmToken;
    data['email'] = email;
    data['password'] = password;
    data['f_name'] = fName;
    data['l_name'] = lName;
    data['phone'] = phone;
    data['social_id'] = socialId;
    data['login_medium'] = loginMedium;
    return data;
  }
}
