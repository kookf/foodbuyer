import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
import '../register_modules/sign_up_individual_buyer_page.dart';
import '../register_modules/sign_up_supplier_page.dart';
import 'intererted_cate_page.dart';

class CatePage extends StatefulWidget {

  ///0,感兴趣
  ///1 供应商
  ///2 推送
  ///3 帖子选择分类
  int type;

   CatePage(this.type,{Key? key}) : super(key: key);

  @override
  State<CatePage> createState() => _CatePageState();
}

class _CatePageState extends State<CatePage> {


  CateModel? _cateModel;
  requestDataWithCateList()async{
    var json = await DioManager().kkRequest(Address.supplierCate2);

    CateModel model = CateModel.fromJson(json);

    _cateModel = model;
    setState(() {

    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithCateList();
  }

  List cateArr = [];
  List cateNameArr = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:widget.type==0?
        Text(I18nContent.selectAcategoryofinterest.tr)
            :widget.type==2?
        Text(I18nContent.pushCategory.tr):widget.type==3?
        Text(I18nContent.selectArticleCategory.tr):
        Text(I18nContent.selectSupplierCategory.tr),

        actions: [
          TextButton(onPressed: (){

           cateArr.clear();
            for(int i = 0;i<_cateModel!.data!.list!.length;i++){
              if(_cateModel!.data!.list![i].select==true){
                cateArr.add(_cateModel!.data!.list![i].cateId);
                cateNameArr.add(_cateModel!.data!.list![i].cateName);
              }else if(_cateModel!.data!.list![i].select==false){
                cateArr.remove(_cateModel!.data!.list![i].cateId);
                cateNameArr.remove(_cateModel!.data!.list![i].cateName);
              }
            }
            if(cateArr.isEmpty){
              BotToast.showText(text: '至少選擇一個分類');
              return;
            }

           widget.type==0?Get.to(SignUpIndividualBuyerPage(cateArr)):
           widget.type==2?Get.back(result: {'cate':cateArr,'name':cateNameArr}):
           widget.type ==3?Get.back(result: {'cate':cateArr,'name':cateNameArr}):
           widget.type ==1?Get.to(InterestedCatePage(0,cateArr)):null;

           // Get.to(SignUpSupplierPage(cateArr)):null;

           print(cateArr);
          }, child: Text(I18nContent.enterLabel.tr))
        ],
      ),
      body: Column(
        children: [
          Expanded(child:cateList1(),
          // ListView.builder(
          //   itemBuilder: (context,index){
          //   return GestureDetector(
          //     onTap: (){
          //       _cateModel!.data!.list![index].select =! _cateModel!.data!.list![index].select!;
          //
          //       print('object');
          //       setState(() {
          //
          //       });
          //
          //     },
          //     child: Container(
          //       child: ListTile(
          //         title: Text('${_cateModel?.data?.list?[index].cateName}'),
          //         trailing:
            //      _cateModel!.data!.list![index].select==true?
          //         Image.asset('images/ic_checked.png',width: 15,height: 15,):
          //         Image.asset('images/ic_check.png',width: 15,height: 15,),
          //       ),
          //     ),
          //   );
          // },
          //   itemCount: _cateModel?.data?.list?.length??0,),
          ),
          Container(
            height: 55,
            child: MaterialButton(onPressed: (){

            },),
          )
        ],
      )
    );
  }

  Widget cateList1(){
    return ListView.builder(itemBuilder: (context,index){
      return Column(
        children: [
          Container(
            child: ListTile(
              onTap: (){
                _cateModel!.data!.list![index].select =! _cateModel!.data!.list![index].select!;
                setState(() {

                });
              },
              title: Text('${_cateModel?.data?.list?[index].cateName}',
                style: Theme.of(context).textTheme.labelLarge!.copyWith(),
              ),
              trailing: _cateModel!.data!.list![index].select==true?
              Image.asset('images/ic_cate_check.png',
                width: 25,height: 25,):
              Image.asset('images/ic_check.png',
                width: 25,height: 25,),
            ),
          ),
          Container(
            height: 0.2,
            color: Colors.grey,
          )
        ],
      );
    },itemCount: _cateModel?.data?.list?.length??0,);
  }

  Widget CataList(){
    return GridView.builder(
        padding: EdgeInsets.all(15),
        gridDelegate:
    SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,mainAxisSpacing: 5,crossAxisSpacing: 5
    ),itemCount: _cateModel?.data?.list?.length??0,
        itemBuilder: (context,index){
      return GestureDetector(
        onTap: (){
          _cateModel!.data!.list![index].select =! _cateModel!.data!.list![index].select!;
          print('object');
          setState(() {
          });
        },
        child: Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(12))
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
          color: Colors.grey.shade200,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  margin: EdgeInsets.all(0),
                  child: CachedNetworkImage(
                    // width: 55,
                    height: 120,
                    imageUrl: '${Address.storage}/${_cateModel?.data?.list?[index].cate_image}',
                    fit: BoxFit.fill,
                    errorWidget: (context, url, error) =>
                    const Icon(Icons.error),
                  ),
                ),
                Container(
                  alignment: Alignment.bottomCenter,
                  height: 30,
                  color: kDTCloud500,
                  child: Align(
                    alignment: Alignment.center,
                    child: Text('${_cateModel?.data?.list?[index].cateName}',
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: Colors.white
                    ),
                    ),
                  ),
                )
              ],
            ),
          ),
              Padding(
                padding: const EdgeInsets.only(top: 8,right: 8,),
                child: Align(
                  alignment: Alignment.topRight,
                  child:_cateModel!.data!.list![index].select==true?
                  Image.asset('images/ic_cate_check.png',
                    width: 30,height: 30,):
                  Image.asset('images/ic_check.png',
                    width: 30,height: 30,),
                ),
              )
            ],
          ),
        ),
      );
    });
  }
}

class CateModel {
  int? code;
  String? message;
  Data? data;

  CateModel({this.code, this.message, this.data});

  CateModel.fromJson(Map<String, dynamic> json) {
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
  List<CateList>? list;

  Data({this.list});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <CateList>[];
      json['list'].forEach((v) {
        list!.add(CateList.fromJson(v));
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

class CateList {
  int? cateId;
  String? cateName;
  var cate_image;
  var selected;

  bool? select = false;

  CateList({this.cateId, this.cateName,this.cate_image});

  CateList.fromJson(Map<String, dynamic> json) {
    cateId = json['cate_id'];
    cateName = json['cate_name'];
    cate_image = json['cate_image'];
    selected = json['selected'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cate_id'] = this.cateId;
    data['cate_name'] = this.cateName;
    return data;
  }
}
