import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';

class AdsListPage extends StatefulWidget {
  const AdsListPage({Key? key}) : super(key: key);

  @override
  State<AdsListPage> createState() => _AdsListPageState();
}

class _AdsListPageState extends State<AdsListPage> {


  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );

  int page = 1;
  List dataArr = [];


  requestDataWithList()async{
    var params = {
      'page':page,
      'page_size':20,
    };
    var json = await DioManager().kkRequest(Address.suppliersAds,bodyParams: params);
    AdsModel model = AdsModel.fromJson(json);
    if (page == 1) {
      dataArr.clear();
      dataArr.addAll(model.data!.list!);
      easyRefreshController.resetFooter();
    } else if (model.data!.list!.isNotEmpty) {
      dataArr.addAll(model.data!.list!);
      easyRefreshController.finishLoad(IndicatorResult.success);
    } else {
      easyRefreshController.finishLoad(IndicatorResult.noMore);
    }
    setState(() {});
  }


  /// status:0 未审核 1 已审核
  /// send_status 0 未发送 1发送中 2发送完毕

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithList();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EasyRefresh(
        onRefresh: ()async{
          page = 1;
          requestDataWithList();
        },
        onLoad: ()async{
          page++;
          requestDataWithList();
        },
        controller: easyRefreshController,
        child: ListView.builder(itemBuilder: (context,index){

          AdsList model = dataArr[index];

          return Column(
            children: [
              Container(
                child: ListTile(
                  title: Text('${model.title}'),
                  subtitle: Text('${model.body}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${model.createdAt}'),
                      model.sendStatus==0? Text('未發送'):model.sendStatus==1?Text('发送中'):Text('发送完毕'),
                    ],
                  ),
                  // isThreeLine: true,
                ),
              ),
              Container(
                height: 0.3,
                color: kDTCloudGray,
              )
            ],
          );
        },itemCount: dataArr.length,),
      ),
    );
  }
}


class AdsModel {
  int? code;
  String? message;
  Data? data;

  AdsModel({this.code, this.message, this.data});

  AdsModel.fromJson(Map<String, dynamic> json) {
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
  List<AdsList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <AdsList>[];
      json['list'].forEach((v) {
        list!.add(new AdsList.fromJson(v));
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

class AdsList {
  int? id;
  String? title;
  String? body;
  int? status;
  int? sendStatus;
  String? createdAt;

  AdsList(
      {this.id,
        this.title,
        this.body,
        this.status,
        this.sendStatus,
        this.createdAt});

  AdsList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    body = json['body'];
    status = json['status'];
    sendStatus = json['send_status'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['body'] = this.body;
    data['status'] = this.status;
    data['send_status'] = this.sendStatus;
    data['created_at'] = this.createdAt;
    return data;
  }
}
