class OrderModel {
  int? code;
  String? message;
  Data? data;

  OrderModel({this.code, this.message, this.data});

  OrderModel.fromJson(Map<String, dynamic> json) {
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
  List<OrderModelList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <OrderModelList>[];
      json['list'].forEach((v) {
        list!.add(new OrderModelList.fromJson(v));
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

class OrderModelList {
  int? orderId;
  String? orderNo;
  String? createdAt;
  int? orderStatus;
  var room_key;

  OrderModelList({this.orderId, this.orderNo, this.createdAt, this.orderStatus,
  this.room_key,
  });

  OrderModelList.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    orderNo = json['order_no'];
    createdAt = json['created_at'];
    orderStatus = json['order_status'];
    room_key = json['room_key'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['order_id'] = this.orderId;
    data['order_no'] = this.orderNo;
    data['created_at'] = this.createdAt;
    data['order_status'] = this.orderStatus;
    return data;
  }
}
