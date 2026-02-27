class UserInfoModel {
  int? code;
  String? message;
  Data? data;

  UserInfoModel({this.code, this.message, this.data});

  UserInfoModel.fromJson(Map<String, dynamic> json) {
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
  int? userId;
  String? name;
  String? avatar;
  String? email;
  String? phone;
  String? nickName;
  int? type;
  var cateIds;
  String? profileBg;
  Supplier? supplier;

  Data(
      {this.userId,
        this.name,
        this.avatar,
        this.email,
        this.phone,
        this.nickName,
        this.type,
        this.cateIds,
        this.profileBg,
        this.supplier});

  Data.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    name = json['name'];
    avatar = json['avatar'];
    email = json['email'];
    phone = json['phone'];
    nickName = json['nick_name'];
    type = json['type'];
    cateIds = json['cate_ids'];
    profileBg = json['profile_bg'];
    supplier = json['supplier'] != null
        ? new Supplier.fromJson(json['supplier'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    data['name'] = this.name;
    data['avatar'] = this.avatar;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['nick_name'] = this.nickName;
    data['type'] = this.type;
    data['cate_ids'] = this.cateIds;
    data['profile_bg'] = this.profileBg;
    if (this.supplier != null) {
      data['supplier'] = this.supplier!.toJson();
    }
    return data;
  }
}

class Supplier {
  int? supplierId;
  String? supplierName;
  String? brFile;
  String? brFileName;
  String? introduce;
  int? acceptOverseas;
  int? acceptEnterprise;
  int? acceptIndividual;
  String? location;
  var contact_number;
  var is_follow;
  var post_num;
  var follow_num;
  var product_num;
  List<Files>? files;

  Supplier(
      {this.supplierId,
        this.supplierName,
        this.brFile,
        this.brFileName,
        this.introduce,
        this.acceptOverseas,
        this.acceptEnterprise,
        this.acceptIndividual,
        this.location,
        this.contact_number,
        this.is_follow,
        this.post_num,
        this.follow_num,
        this.product_num,
        this.files});

  Supplier.fromJson(Map<String, dynamic> json) {
    supplierId = json['supplier_id'];
    supplierName = json['supplier_name'];
    brFile = json['br_file'];
    brFileName = json['br_file_name'];
    introduce = json['introduce'];
    acceptOverseas = json['accept_overseas'];
    acceptEnterprise = json['accept_enterprise'];
    acceptIndividual = json['accept_individual'];
    is_follow = json['is_follow'];
    post_num = json['post_num'];
    follow_num = json['follow_num'];
    product_num = json['product_num'];
    location = json['location'];
    contact_number = json['contact_number'];
    if (json['files'] != null) {
      files = <Files>[];
      json['files'].forEach((v) {
        files!.add(new Files.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['supplier_id'] = this.supplierId;
    data['supplier_name'] = this.supplierName;
    data['br_file'] = this.brFile;
    data['br_file_name'] = this.brFileName;
    data['introduce'] = this.introduce;
    data['accept_overseas'] = this.acceptOverseas;
    data['accept_enterprise'] = this.acceptEnterprise;
    data['accept_individual'] = this.acceptIndividual;
    data['location'] = this.location;
    if (this.files != null) {
      data['files'] = this.files!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Files {
  String? path;
  String? name;

  Files({this.path, this.name});

  Files.fromJson(Map<String, dynamic> json) {
    path = json['path'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['path'] = this.path;
    data['name'] = this.name;
    return data;
  }
}
