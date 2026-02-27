import 'package:expansion_tile_group/expansion_tile_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class HelperPage extends StatefulWidget {
  const HelperPage({Key? key}) : super(key: key);

  @override
  State<HelperPage> createState() => _HelperPageState();
}

class _HelperPageState extends State<HelperPage> {


  HelperModel? _helperModel;

  requestDataWithList()async{

    var params = {
      'page':'1',
      'page_size':2000,
    };
    var json = await DioManager().kkRequest(Address.UserQa,params: params);

    HelperModel model = HelperModel.fromJson(json);

    _helperModel = model;
    setState(() {

    });

  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithList();
  }

  @override
  Widget build(BuildContext context) {
    return  Scaffold(

      appBar: AppBar(
        title: Text(I18nContent.supportCentre.tr),
      ),
      body: ListView.builder(itemBuilder: (context,index){
        return Container(
          // padding: EdgeInsets.only(top: 5),
          // padding: EdgeInsets.all(5),
          // decoration: const BoxDecoration(
          //     color: Colors.red,
          //     borderRadius: BorderRadius.all(Radius.circular(8))),

          child:ExpansionTileItem(

              // expandedCrossAxisAlignment: CrossAxisAlignment.start,
              // iconColor: kDTCloud500,
              // collapsedIconColor: Colors.grey,
              initiallyExpanded: false,
              expendedBorderColor: Colors.blue,

              // borderRadius: BorderRadius.all(Radius.circular(15)),
              border: Border.all(color: Colors.grey,width: 0.1),
              title: Text('${_helperModel?.data?.list?[index].title}'),
              childrenPadding: EdgeInsets.only(left: 15,bottom: 15),
              children: [
                HtmlWidget(
                    '${_helperModel?.data?.list?[index].body}',
                  onTapUrl: (url){
                     launch('${url}');
                     return true;
                  },
                ),
              ]
          ),
        );
      },itemCount: _helperModel?.data?.list?.length??0,),
    );
  }
}

class HelperModel {
  int? code;
  String? message;
  Data? data;

  HelperModel({this.code, this.message, this.data});

  HelperModel.fromJson(Map<String, dynamic> json) {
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
  List<HelperList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <HelperList>[];
      json['list'].forEach((v) {
        list!.add(new HelperList.fromJson(v));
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

class HelperList {
  int? id;
  String? title;
  String? body;

  HelperList({this.id, this.title, this.body});

  HelperList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    body = json['body'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['body'] = this.body;
    return data;
  }
}
