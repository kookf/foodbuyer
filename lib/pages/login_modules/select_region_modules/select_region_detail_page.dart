import 'package:flutter/material.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';
import '../../../common/colors.dart';
import '../../../lang/message.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';

class SelectCountryDetailPage extends StatefulWidget {
  const SelectCountryDetailPage({Key? key}) : super(key: key);

  @override
  State<SelectCountryDetailPage> createState() => _SelectCountryDetailPageState();
}

class _SelectCountryDetailPageState extends State<SelectCountryDetailPage> {


  int select = 0;

  ///1 英文，2 中午

  List dataArr = [
    I18nContent.hongKongCountry.tr,
    I18nContent.macao.tr,
    I18nContent.china.tr
  ];

  LocationModel? _locationModel;

  requestDataWithList()async{
    var json = await DioManager().kkRequest(Address.locationList);

    LocationModel model = LocationModel.fromJson(json);

    _locationModel = model;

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
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.selectRegion.tr),
        actions: [
          TextButton(
              onPressed: () async {
                Get.back(result: _locationModel?.data?.list?[select-1].
                locationName);

                print(select);
                print('location == ${_locationModel?.data?.list?[select-1].locationId}name==${_locationModel?.data?.list?[select-1].
                locationName}');

                await PersistentStorage().setStorage('region', _locationModel?.data?.list?[select-1].
                locationId);
              },
              child: Text(I18nContent.enterLabel.tr))
        ],
      ),
      body: ListView.builder(
        itemBuilder: (context, index) {
          return Column(
            children: [
              GestureDetector(
                onTap: () {
                  select = index + 1;
                  setState(() {});
                },
                child: Container(
                  height: 55,
                  color: Colors.white,
                  padding: EdgeInsets.only(left: 15, right: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${_locationModel?.data?.list?[index].locationName}'),
                      Image.asset(
                        'images/ic_check.png',
                        width: 25,
                        height: 25,
                        color: select == index + 1
                            ? AppColor.themeColor
                            : Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 0.5,
                color: AppColor.lineColor,
              )
            ],
          );
        },
        itemCount: _locationModel?.data?.list?.length??0,
      ),
    );
  }
}

class LocationModel {
  int? code;
  String? message;
  Data? data;

  LocationModel({this.code, this.message, this.data});

  LocationModel.fromJson(Map<String, dynamic> json) {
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
  List<LocationList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <LocationList>[];
      json['list'].forEach((v) {
        list!.add(LocationList.fromJson(v));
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

class LocationList {
  int? locationId;
  String? locationName;
  String? alias;
  String? telPrefix;
  String? lang;

  LocationList(
      {this.locationId,
        this.locationName,
        this.alias,
        this.telPrefix,
        this.lang});

  LocationList.fromJson(Map<String, dynamic> json) {
    locationId = json['location_id'];
    locationName = json['location_name'];
    alias = json['alias'];
    telPrefix = json['tel_prefix'];
    lang = json['lang'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['location_id'] = this.locationId;
    data['location_name'] = this.locationName;
    data['alias'] = this.alias;
    data['tel_prefix'] = this.telPrefix;
    data['lang'] = this.lang;
    return data;
  }
}
