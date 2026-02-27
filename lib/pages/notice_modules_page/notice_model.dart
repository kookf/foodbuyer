class NoticeModel {
  int? code;
  String? message;
  Data? data;

  NoticeModel({this.code, this.message, this.data});

  NoticeModel.fromJson(Map<String, dynamic> json) {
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
  List<NoticeList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <NoticeList>[];
      json['list'].forEach((v) {
        list!.add( NoticeList.fromJson(v));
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

class NoticeList {
  int? id;
  String? createdAt;
  String? title;
  String? body;
  var supplierName;
  var supplierId;
  var supplierUserId;

  NoticeList(
      {this.id,
        this.createdAt,
        this.title,
        this.body,
        this.supplierName,
        this.supplierId,
        this.supplierUserId});

  NoticeList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    createdAt = json['created_at'];
    title = json['title'];
    body = json['body'];
    supplierName = json['supplier_name'];
    supplierId = json['supplier_id'];
    supplierUserId = json['supplier_user_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['created_at'] = this.createdAt;
    data['title'] = this.title;
    data['body'] = this.body;
    data['supplier_name'] = this.supplierName;
    data['supplier_id'] = this.supplierId;
    data['supplier_user_id'] = this.supplierUserId;
    return data;
  }
}
