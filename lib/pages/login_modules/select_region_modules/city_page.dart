import 'package:flutter/material.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
class CityPage extends StatefulWidget {
  const CityPage({Key? key}) : super(key: key);

  @override
  State<CityPage> createState() => _CityPageState();
}

class _CityPageState extends State<CityPage> {

  CityModel? _cityModel;

  requestDataWithCityList()async{

    var params = {
      'location_id':3,
      'pid':'',
      'cid':'',
      'root_id':1
    };
    var json = await DioManager().kkRequest(Address.cityList,bodyParams: params);
    CityModel cityModel = CityModel.fromJson(json);
    _cityModel = cityModel;
    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithCityList();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView.builder(itemBuilder: (context,index){
        return Container(
          child: ListTile(
            title: Text('${_cityModel?.data?.list?[index].cityName}'),
            trailing: Icon(Icons.arrow_forward_ios,size: 15,),
            onTap: (){
              // if(_cityModel!.data!.list![index].subCity!.isEmpty){
              //   var params = {
              //     'cityName':_cityModel!.data!.list![index].cityName,
              //     'cityPid':_cityModel!.data!.list![index].cityPid,
              //   };
              //   Get.back(result: params);
              // }else{
              //   Get.to(SecondaryPage(_cityModel!.data!.list![index].subCity));
              // }
              Get.to(SecondaryPage(pid: _cityModel!.data!.list![index].cityId,cid: '',
                cityName: _cityModel!.data!.list![index].cityName!,));
            },
          ),
        );
      },itemCount: _cityModel?.data?.list?.length??0,),
    );
  }
}


class SecondaryPage extends StatefulWidget {

  var pid;
  var cid;
  String cityName;

  SecondaryPage({required this.cityName,this.pid,this.cid,Key? key}) : super(key: key);

  @override
  State<SecondaryPage> createState() => _SecondaryPageState();
}

class _SecondaryPageState extends State<SecondaryPage> {

  CityModel? _cityModel;

  requestDataWithCityList()async{

    var params = {
      'location_id':3,
      'pid':widget.pid,
      'cid':0,
      'root_id':0
    };
    var json = await DioManager().kkRequest(Address.cityList,bodyParams: params);
    CityModel cityModel = CityModel.fromJson(json);
    _cityModel = cityModel;
    if(cityModel.data!.list!.isEmpty){
      var params = {
        'cityName':widget.cityName,
        'pid':widget.pid,
        // 'cityId':widget.cid,
        // 'id':_cityModel?.data?.list?[0].cityId,
      };
      Get.back();
      Get.back(result:params);
    }
    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithCityList();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView.builder(itemBuilder: (context,index){
        return Container(
          child: ListTile(
            title: Text('${_cityModel?.data?.list?[index].cityName}'),
            trailing: Icon(Icons.arrow_forward_ios,size: 15,),
            onTap: (){
              // var params = {
              //   'cityName':_cityModel?.data?.list?[index].cityName,
              //   'cityId':_cityModel?.data?.list?[index].cityId,
              // };
              // Get.back();
              // Get.back(result: params);
              Get.to(ThreePage(pid: widget.pid,cid: _cityModel?.data?.list?[index].cityId,
                cityName: _cityModel?.data?.list?[index].cityName,));
            },
          ),
        );
      },
        itemCount: _cityModel?.data?.list?.length??0,),
    );
  }
}


class ThreePage extends StatefulWidget {


  var pid;
  var cid;
  var cityName;
  ThreePage({this.cid,this.pid,this.cityName,Key? key}) : super(key: key);

  @override
  State<ThreePage> createState() => _ThreePageState();
}

class _ThreePageState extends State<ThreePage> {

  CityModel? _cityModel;

  requestDataWithCityList()async{

    var params = {
      'location_id':3,
      'pid':widget.pid,
      'cid':widget.cid,
      'root_id':0
    };
    var json = await DioManager().kkRequest(Address.cityList,bodyParams: params);
    CityModel cityModel = CityModel.fromJson(json);
    _cityModel = cityModel;
    _cityModel = cityModel;
    if(cityModel.data!.list!.isEmpty){
      var params = {
        'cityName':widget.cityName,
        'pid':widget.pid,
        'cityId':widget.cid,
        // 'id':_cityModel?.data?.list?[0].cityId,
      };
      Get.back();
      Get.back();
      Get.back(result:params);
    }
    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithCityList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView.builder(itemBuilder: (context,index){
        return Container(
          child: ListTile(
            title: Text('${_cityModel?.data?.list?[index].cityName}'),
            trailing: Image.asset('images/ic_checked.png',width: 20,height: 20,),
            onTap: (){
              var params = {
                'cityName':_cityModel?.data?.list?[index].cityName,
                'pid':widget.pid,
                'cityId':widget.cid,
                'id':_cityModel?.data?.list?[index].cityId,
              };
              Get.back();
              Get.back();
              Get.back(result: params);
            },
          ),
        );
      },
        itemCount: _cityModel?.data?.list?.length??0,),
    );
  }
}




class CityModel {
  int? code;
  String? message;
  Data? data;

  CityModel({this.code, this.message, this.data});

  CityModel.fromJson(Map<String, dynamic> json) {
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
  List<CityList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <CityList>[];
      json['list'].forEach((v) {
        list!.add(new CityList.fromJson(v));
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

class CityList {
  int? cityId;
  String? cityName;
  var sub_city_number;

  CityList({this.cityId, this.cityName,this.sub_city_number});

  CityList.fromJson(Map<String, dynamic> json) {
    cityId = json['city_id'];
    cityName = json['city_name'];
    sub_city_number = json['sub_city_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['city_id'] = this.cityId;
    data['city_name'] = this.cityName;
    return data;
  }
}
