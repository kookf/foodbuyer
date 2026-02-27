import 'package:flutter/cupertino.dart';

class OrderDetailModel {
  int? code;
  String? message;
  Data? data;

  OrderDetailModel({this.code, this.message, this.data});

  OrderDetailModel.fromJson(Map<String, dynamic> json) {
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
  int? orderId;
  String? orderNo;
  var promoCode;
  var user_id;
  var target_id;
  var promoCash;
  var fromName;
  var fromPhone;
  var fromAddr;
  var toName;
  var toPhone;
  var toAddr;
  var flow_no;
  var num;
  var online_payfor;
  var logo;

  var supplier_id;
  var room_key;
  var term;
  List<Products>? products;
  List? supplier;

  var totalPrice;

  Data(
      {this.orderId,
        this.orderNo,
        this.user_id,
        this.target_id,
        this.promoCode,
        this.promoCash,
        this.fromName,
        this.fromPhone,
        this.fromAddr,
        this.toName,
        this.toPhone,
        this.toAddr,
        this.products,
        this.num,
        this.term,
        this.online_payfor,
        this.flow_no,
        this.supplier,
        this.logo,

        this.supplier_id,
        this.room_key,
        this.totalPrice});

  Data.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    orderNo = json['order_no'];

    user_id = json['user_id'];
    target_id = json['target_id'];

    promoCode = json['promo_code'];
    promoCash = json['promo_cash'];
    fromName = json['from_name'];
    fromPhone = json['from_phone'];
    fromAddr = json['from_addr'];
    toName = json['to_name'];
    num = json['num'];
    term = json['term'];
    online_payfor = json['online_payfor'];
    flow_no = json['flow_no'];

    supplier = json['supplier'];

    room_key = json['room_key'];
    supplier_id = json['supplier_id'];
    toPhone = json['to_phone'];
    toAddr = json['to_addr'];
    if (json['products'] != null) {
      products = <Products>[];
      json['products'].forEach((v) {
        products!.add(new Products.fromJson(v));
      });
    }
    totalPrice = json['total_price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['order_id'] = this.orderId;
    data['order_no'] = this.orderNo;
    data['promo_code'] = this.promoCode;
    data['promo_cash'] = this.promoCash;
    data['from_name'] = this.fromName;
    data['from_phone'] = this.fromPhone;
    data['from_addr'] = this.fromAddr;
    data['to_name'] = this.toName;
    data['to_phone'] = this.toPhone;
    data['to_addr'] = this.toAddr;
    if (this.products != null) {
      data['products'] = this.products!.map((v) => v.toJson()).toList();
    }
    data['total_price'] = this.totalPrice;
    return data;
  }
}

class Products {
  int? orderId;
  int? postId;
  String? title;
  int? num;
  String? price;
  String? res;
  int? resType;
  var title_en;
  var unit;
  var priceTF = TextEditingController();


  Products(
      {this.orderId,
        this.postId,
        this.title,
        this.num,
        this.price,
        this.res,
        this.unit,
        this.title_en,
        this.resType});

  Products.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    postId = json['post_id'];
    title = json['title'];
    num = json['num'];
    unit = json['unit'];
    title_en = json['title_en'];
    price = json['price'];
    res = json['res'];
    resType = json['res_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['order_id'] = this.orderId;
    data['post_id'] = this.postId;
    data['title'] = this.title;
    data['num'] = this.num;
    data['unit'] = this.unit;
    data['title_en'] = this.title_en;
    data['price'] = this.price;
    data['res'] = this.res;
    data['res_type'] = this.resType;
    return data;
  }
}
