class CodeModel {
  int? code;
  String? message;
  Data? data;

  CodeModel({this.code, this.message, this.data});

  CodeModel.fromJson(Map<String, dynamic> json) {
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
  int? isUse;
  String? createrEmail;
  int? timeType;
  int? validityNum;
  int? postNum;
  int? productNum;
  int? adNum;
  int? subAccountNum;
  var start_time;
  var end_time;

  Data(
      {this.id,
        this.isUse,
        this.createrEmail,
        this.timeType,
        this.validityNum,
        this.postNum,
        this.productNum,
        this.adNum,
        this.end_time,
        this.start_time,
        this.subAccountNum});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    isUse = json['is_use'];
    createrEmail = json['creater_email'];
    timeType = json['time_type'];
    validityNum = json['validity_num'];
    postNum = json['post_num'];
    productNum = json['product_num'];
    adNum = json['ad_num'];
    subAccountNum = json['sub_account_num'];
    start_time = json['start_time'];
    end_time = json['end_time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['is_use'] = this.isUse;
    data['creater_email'] = this.createrEmail;
    data['time_type'] = this.timeType;
    data['validity_num'] = this.validityNum;
    data['post_num'] = this.postNum;
    data['product_num'] = this.productNum;
    data['ad_num'] = this.adNum;
    data['sub_account_num'] = this.subAccountNum;
    return data;
  }
}
