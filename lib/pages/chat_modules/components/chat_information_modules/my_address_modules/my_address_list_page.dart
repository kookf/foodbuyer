import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
import 'address_create_page.dart';
import 'my_address_page.dart';

class MyAddressListPage extends StatefulWidget {
  var type; /// 0返回，

  MyAddressListPage({this.type,
    Key? key}) : super(key: key);

  @override
  State<MyAddressListPage> createState() => _MyAddressListPageState();
}

class _MyAddressListPageState extends State<MyAddressListPage> {
  
 
  MyAddressModel? _addressModel;
  requestData()async{

    var json = await DioManager().kkRequest(Address.addressList);
    
    MyAddressModel model = MyAddressModel.fromJson(json);
    
    _addressModel = model;
    
    setState(() {
      
    });

  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestData();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.myAddress.tr),
        actions: [
          TextButton(onPressed: ()async{
          var data = await Get.to(AddressCreatePage(type: 1,));
          if(data == 'refresh'){
            requestData();
          }}, child: Text(I18nContent.insterAddress.tr)),
        ],
      ),

      body: ListView.builder(itemBuilder: (context,index){
        return GestureDetector(
          onTap: ()async{
            if(widget.type == 0){
              var params = {
                'id':'${_addressModel?.data?.list?[index].id}',
                'ad1':'${_addressModel?.data?.list?[index].addr1}',
                'ad2':'${_addressModel?.data?.list?[index].addr2}',
                'ad3':'${_addressModel?.data?.list?[index].addr3}',
              };
              Get.back(
                result: params
              );
            }
         },
          child: Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('${_addressModel?.data?.list?[index].addr1}'),
                          SizedBox(width: 5,),
                          _addressModel?.data?.list?[index].isDefault==1?
                          Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border:Border.all(
                                width: 0.9,
                                color: kDTCloud700
                              ),
                              borderRadius: BorderRadius.all(Radius.circular(3))
                            ),
                            width: 35,
                            height: 20,
                            child:Text('默认',style: Theme.of(context).textTheme.labelSmall!.copyWith(
                              color: kDTCloud700
                            ),),
                          ):SizedBox(),
                          SizedBox(width: 10,),
                          IconButton(onPressed: ()async{
                            var data = await  Get.to(AddressCreatePage(
                              add1:_addressModel?.data?.list?[index].addr1,
                              add2: _addressModel?.data?.list?[index].addr2,
                              add3:_addressModel?.data?.list?[index].addr3,
                              isDefault: _addressModel?.data?.list?[index].isDefault,
                              addressId: _addressModel?.data?.list?[index].id,
                              type: 0,));
                            if(data == 'refresh'){
                              requestData();
                            }
                          }, icon: Image.asset('images/ic_edit_address.png',
                            width: 25,height: 25,))
                          // Image.asset('images/ic_edit_address.png',width: 15,height: 15,),
                        ],
                      ),
                      SizedBox(height: 15,),
                      Text('${_addressModel?.data?.list?[index].addr2}'),
                      SizedBox(height: 15,),
                      Text('${_addressModel?.data?.list?[index].addr3}'),
                    ],
                  ),
                ),
                Container(
                  height: 0.5,
                  color: Colors.grey.shade200,
                )
              ],
            ),
          ),
        );
      },itemCount: _addressModel?.data?.list?.length??0,),
    );
  }
}


class MyAddressModel {
  int? code;
  String? message;
  Data? data;

  MyAddressModel({this.code, this.message, this.data});

  MyAddressModel.fromJson(Map<String, dynamic> json) {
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
  List<MyAddressList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <MyAddressList>[];
      json['list'].forEach((v) {
        list!.add(MyAddressList.fromJson(v));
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

class MyAddressList {
  int? id;
  String? addr1;
  String? addr2;
  String? addr3;
  int? isDefault;

  MyAddressList({this.id, this.addr1, this.addr2, this.addr3, this.isDefault});

  MyAddressList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    addr1 = json['addr1'];
    addr2 = json['addr2'];
    addr3 = json['addr3'];
    isDefault = json['is_default'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['addr1'] = this.addr1;
    data['addr2'] = this.addr2;
    data['addr3'] = this.addr3;
    data['is_default'] = this.isDefault;
    return data;
  }
}
