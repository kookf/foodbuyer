class AddOrderModel {
  int? code;
  String? message;
  Data? data;

  AddOrderModel({this.code, this.message, this.data});

  AddOrderModel.fromJson(Map<String, dynamic> json) {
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
  List<AddOrderModelList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <AddOrderModelList>[];
      json['list'].forEach((v) {
        list!.add(new AddOrderModelList.fromJson(v));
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

class AddOrderModelList {
  int? id;
  String? productName;
  String? price;
  String? res;
  int? resType;
  int? isFollow;
  int? num;

  AddOrderModelList(
      {this.id,
        this.productName,
        this.price,
        this.res,
        this.resType,
        this.num,
        this.isFollow});

  AddOrderModelList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productName = json['product_name'];
    price = json['price'];
    res = json['res'];
    resType = json['res_type'];
    isFollow = json['is_follow'];
    num = json['num'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['product_name'] = this.productName;
    data['price'] = this.price;
    data['res'] = this.res;
    data['res_type'] = this.resType;
    data['is_follow'] = this.isFollow;
    return data;
  }
}
