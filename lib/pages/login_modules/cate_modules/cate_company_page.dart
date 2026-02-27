import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/login_modules/cate_modules/intererted_cate_page.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';

import '../register_modules/sign_up_enterprise_buyer_page.dart';
class CateCompanyPage extends StatefulWidget {


  var type;  ///0注册，1推广

  CateCompanyPage(this.type,{Key? key}) : super(key: key);

  @override
  State<CateCompanyPage> createState() => _CateCompanyPageState();
}

class _CateCompanyPageState extends State<CateCompanyPage> {


  CateCompanyModel? _companyModel;
  List cateArr = [];

  requestData()async{
    var json = await DioManager().kkRequest(Address.companyCate);
    CateCompanyModel model = CateCompanyModel.fromJson(json);
    _companyModel = model;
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
        title: Text(I18nContent.selectBusinessType.tr),
        actions: [
          TextButton(onPressed: (){
            cateArr.clear();
            // for(int i = 0;i<widget.subCateList.length;i++){
            //   if(widget.subCateList[i].select==true){
            //     cateArr.add(widget.subCateList[i].cateId);
            //   }else if(widget.subCateList[i].select==false){
            //     cateArr.remove(widget.subCateList[i].cateId);
            //   }
            // }
            for(int i = 0;i<_companyModel!.data!.list!.length;i++){

              if(_companyModel!.data!.list![i].isAll==true){
                cateArr.add(_companyModel!.data!.list![i].cateId);
              }else{
                cateArr.remove(_companyModel!.data!.list![i].cateId);
              }

              for(int j = 0;j<_companyModel!.data!.list![i].subCateList!.length;j++){
                  if(_companyModel!.data!.list![i].subCateList![j].select==true){
                    cateArr.add(_companyModel!.data!.list![i].subCateList![j].cateId);
                  }else if(_companyModel!.data!.list![i].subCateList![j].select==false){
                    cateArr.remove(_companyModel!.data!.list![i].subCateList![j].cateId);
                  }
              }
            }
            if(cateArr.isEmpty){
              BotToast.showText(text: '至少選擇一個分類');
              return;
            }
            print(cateArr);
            widget.type==0?
            Get.to(InterestedCatePage(1,cateArr)):
            Get.back(result: cateArr);
          }, child: Text(I18nContent.enterLabel.tr))
        ],
      ),
      body:SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverList(delegate: SliverChildBuilderDelegate((context,index){
              return GestureDetector(
                onTap: (){
                  print('asdf');

                  _companyModel!.data!.list![index].isAll =! _companyModel!.data!.list![index].isAll;

                  if( _companyModel!.data!.list![index].isAll == true){
                    for(int i = 0;i<_companyModel!.data!.list![index].subCateList!.length;i++){
                      // _companyModel!.data!.list![index].subCateList![i].select = true;
                    }
                  }else if(_companyModel!.data!.list![index].isAll == false){
                    for(int i = 0;i<_companyModel!.data!.list![index].subCateList!.length;i++){
                      // _companyModel!.data!.list![index].subCateList![i].select = false;
                    }
                  }

                  setState(() {

                  });
                },
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 10,horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${_companyModel?.data?.list?[index].cateName}',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                            fontSize: 18
                          ),),
                         _companyModel?.data?.list?[index].isAll==true?
                          Image.asset('images/ic_cate_check.png',
                            width: 25,height: 25,):
                          Image.asset('images/ic_check.png',
                            width: 25,height: 25,),
                        ],
                      ),
                      _companyModel?.data?.list?[index].subCateList?.length==0?SizedBox():
                      ListView.builder(
                        padding: EdgeInsets.all(0),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (context,a){
                          SubCateList model = _companyModel!.data!.list![index].subCateList![a];
                        return GestureDetector(
                          onTap: (){
                            print('object');

                            model.select =! model.select;

                           // var s = _companyModel!.data!.list![index].subCateList!.every((element){
                           //    if(element.select ==true){
                           //      return true;
                           //    }
                           //    return false;
                           //  });
                           //   _companyModel!.data!.list![index].isAll = s;
                            setState(() {

                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 10,horizontal: 3),
                            margin: EdgeInsets.only(top: 5),
                            // padding: EdgeInsets.symmetric(vertical: 15,horizontal: 3),
                            color: Colors.white,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${model.cateName}',style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                  fontSize: 12
                                ),),
                                model.select==true?
                                Image.asset('images/ic_cate_check.png',
                                  width: 15,height: 15,):
                                Image.asset('images/ic_check.png',
                                  width: 15,height: 15,),
                              ],
                            ),
                          ),
                        );
                      },itemCount:
                      _companyModel?.data?.list?[index].isAll==false?0:
                      _companyModel?.data?.list?[index].subCateList?.length??0,),
                    ],
                  ),
                ),
              );
            },childCount: _companyModel?.data?.list?.length??0)),
          ],
        ),
      )
    );
  }
}
//
// class SecondaryPage extends StatefulWidget {
//
//   List<SubCateList> subCateList;
//
//   SecondaryPage(this.subCateList,{Key? key}) : super(key: key);
//
//   @override
//   State<SecondaryPage> createState() => _SecondaryPageState();
// }
//
// class _SecondaryPageState extends State<SecondaryPage> {
//
//
//   List cateArr = [];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         actions: [
//           TextButton(onPressed: (){
//             cateArr.clear();
//             for(int i = 0;i<widget.subCateList.length;i++){
//               if(widget.subCateList[i].select==true){
//                 cateArr.add(widget.subCateList[i].cateId);
//               }else if(widget.subCateList[i].select==false){
//                 cateArr.remove(widget.subCateList[i].cateId);
//               }
//             }
//             if(cateArr.isEmpty){
//               BotToast.showText(text: '至少選擇一個分類');
//               return;
//             }
//             print(cateArr);
//             Get.to(SignUpEnterPriseBuyerPage(cateArr));
//           }, child: Text(I18nContent.enterLabel.tr))
//         ],
//       ),
//       body: ListView.builder(itemBuilder: (context,index){
//         return Container(
//           child: ListTile(
//             title: Text('${widget.subCateList[index].cateName}'),
//             trailing: widget.subCateList[index].select==true?
//             Image.asset('images/ic_cate_check.png',
//               width: 25,height: 25,):
//             Image.asset('images/ic_check.png',
//               width: 25,height: 25,),
//             onTap: (){
//               widget.subCateList[index].select =! widget.subCateList[index].select;
//               setState(() {
//
//               });
//             },
//           ),
//         );
//       },itemCount: widget.subCateList.length,),
//     );
//   }
// }
//
//
//
//




class CateCompanyModel {
  int? code;
  String? message;
  Data? data;

  CateCompanyModel({this.code, this.message, this.data});

  CateCompanyModel.fromJson(Map<String, dynamic> json) {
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
  List<CateCompanyList>? list;

  Data({this.list});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <CateCompanyList>[];
      json['list'].forEach((v) {
        list!.add(CateCompanyList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.list != null) {
      data['list'] = this.list!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CateCompanyList {
  int? cateId;
  String? cateName;
  List<SubCateList>? subCateList;
  bool isAll = false;

  CateCompanyList({this.cateId, this.cateName, this.subCateList});

  CateCompanyList.fromJson(Map<String, dynamic> json) {
    cateId = json['cate_id'];
    cateName = json['cate_name'];
    if (json['sub_cate_list'] != null) {
      subCateList = <SubCateList>[];
      json['sub_cate_list'].forEach((v) {
        subCateList!.add(new SubCateList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cate_id'] = this.cateId;
    data['cate_name'] = this.cateName;
    if (this.subCateList != null) {
      data['sub_cate_list'] = this.subCateList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubCateList {
  int? cateId;
  String? cateName;
  bool select = false;

  SubCateList({
    this.cateId,
    this.cateName,
  });

  SubCateList.fromJson(Map<String, dynamic> json) {
    cateId = json['cate_id'];
    cateName = json['cate_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cate_id'] = this.cateId;
    data['cate_name'] = this.cateName;
    return data;
  }
}
