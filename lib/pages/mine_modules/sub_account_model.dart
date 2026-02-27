class SupAccountModel {
  int? code;
  String? message;
  Data? data;

  SupAccountModel({this.code, this.message, this.data});

  SupAccountModel.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['code'] = this.code;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  int? type;
  String? nickName;
  String? name;
  String? phone;
  var avatar;
  int? status;
  int? loginState;
  String? emailVerifiedAt;
  String? socketKey;
  String? token;
  String? supplierToken;

  Data(
      {this.id,
        this.type,
        this.nickName,
        this.name,
        this.phone,
        this.avatar,
        this.status,
        this.loginState,
        this.emailVerifiedAt,
        this.socketKey,
        this.token,
        this.supplierToken});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    nickName = json['nick_name'];
    name = json['name'];
    phone = json['phone'];
    avatar = json['avatar'];
    status = json['status'];
    loginState = json['login_state'];
    emailVerifiedAt = json['email_verified_at'];
    socketKey = json['socket_key'];
    token = json['token'];
    supplierToken = json['supplier_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['nick_name'] = this.nickName;
    data['name'] = this.name;
    data['phone'] = this.phone;
    data['avatar'] = this.avatar;
    data['status'] = this.status;
    data['login_state'] = this.loginState;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['socket_key'] = this.socketKey;
    data['token'] = this.token;
    data['supplier_token'] = this.supplierToken;
    return data;
  }
}
