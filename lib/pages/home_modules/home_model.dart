class HomeModel {
  int? code;
  String? message;
  Data? data;

  HomeModel({this.code, this.message, this.data});

  HomeModel.fromJson(Map<String, dynamic> json) {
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
  List<HomeList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <HomeList>[];
      json['list'].forEach((v) {
        list!.add(new HomeList.fromJson(v));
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

class HomeList {
  int? id;
  String? cateName;
  String? nickName;
  String? supplier_name;
  String? avatar;
  String? title;
  String? body;
  String? res;
  int? resType;
  int? isProduct;
  var price;
  var title_en;
  var unit;
  var cate_ids;
  var cate_names;
  int? replyCount;
  int? zanCount;
  int? followCount;
  String? createdAt;
  String? updatedAt;
  int? isZan;
  int? isFollow;


  HomeList(
      {this.id,
        this.cateName,
        this.nickName,
        this.avatar,
        this.title,
        this.title_en,
        this.unit,
        this.body,
        this.res,
        this.resType,
        this.isProduct,
        this.price,
        this.cate_ids,
        this.cate_names,
        this.supplier_name,
        this.replyCount,
        this.zanCount,
        this.followCount,
        this.createdAt,
        this.updatedAt,
        this.isZan,
        this.isFollow});

  HomeList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    cateName = json['cate_name'];
    nickName = json['nick_name'];
    avatar = json['avatar'];
    title = json['title'];
    cate_ids = json['cate_ids'];
    body = json['body'];
    title_en = json['title_en'];
    unit = json['unit'];
    supplier_name = json['supplier_name'];
    res = json['res'];
    resType = json['res_type'];
    isProduct = json['is_product'];
    price = json['price'];
    cate_names = json['cate_names'];
    replyCount = json['reply_count'];
    zanCount = json['zan_count'];
    followCount = json['follow_count'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    isZan = json['is_zan'];
    isFollow = json['is_follow'];
    // height = 1.0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['cate_name'] = this.cateName;
    data['nick_name'] = this.nickName;
    data['avatar'] = this.avatar;
    data['title'] = this.title;
    data['body'] = this.body;
    data['res'] = this.res;
    data['res_type'] = this.resType;
    data['is_product'] = this.isProduct;
    data['price'] = this.price;
    data['reply_count'] = this.replyCount;
    data['zan_count'] = this.zanCount;
    data['follow_count'] = this.followCount;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['is_zan'] = this.isZan;
    data['is_follow'] = this.isFollow;
    return data;
  }
}
