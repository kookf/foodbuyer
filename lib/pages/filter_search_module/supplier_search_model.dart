class SupplierSearchModel {
  int? code;
  String? message;
  Data? data;

  SupplierSearchModel({this.code, this.message, this.data});

  SupplierSearchModel.fromJson(Map<String, dynamic> json) {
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
  List<SupplierSearchList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <SupplierSearchList>[];
      json['list'].forEach((v) {
        list!.add(new SupplierSearchList.fromJson(v));
      });
    }
    totalRows = json['total_rows'];
    totalPage = json['total_page'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.list != null) {
      data['list'] = this.list!.map((v) => v.toJson()).toList();
    }
    data['total_rows'] = this.totalRows;
    data['total_page'] = this.totalPage;
    return data;
  }
}

class SupplierSearchList {
  int? id;
  String? name;
  String? avatar;
  String? email;
  String? phone;
  String? nickName;
  int? type;
  String? supplierName;
  int? supplierId;
  String? location;
  bool isSelect = false;

  SupplierSearchList(
      {this.id,
        this.name,
        this.avatar,
        this.email,
        this.phone,
        this.nickName,
        this.type,
        this.supplierName,
        this.supplierId,
        this.location});

  SupplierSearchList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    avatar = json['avatar'];
    email = json['email'];
    phone = json['phone'];
    nickName = json['nick_name'];
    type = json['type'];
    supplierName = json['supplier_name'];
    supplierId = json['supplier_id'];
    location = json['location'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['avatar'] = this.avatar;
    data['email'] = this.email;
    data['phone'] = this.phone;
    data['nick_name'] = this.nickName;
    data['type'] = this.type;
    data['supplier_name'] = this.supplierName;
    data['supplier_id'] = this.supplierId;
    data['location'] = this.location;
    return data;
  }
}
