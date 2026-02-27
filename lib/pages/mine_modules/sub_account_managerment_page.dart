import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_swipe_action_cell/core/cell.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/mine_modules/sub_account_model.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';

import '../../common/colors.dart';
import '../../common/foodbuyer_colors.dart';
import '../../common/style.dart';
import '../../utils/persisten_storage.dart';
import '../bottom_nav_moudules/bottom_tab_controller.dart';

class SubAccountManagermentPage extends StatefulWidget {


  var type;  /// 0:切換，1：聊天室新增賬號
  ///
  ///
  var accountType;
  SubAccountManagermentPage(this.type,this.accountType,{Key? key}) : super(key: key);

  @override
  State<SubAccountManagermentPage> createState() =>
      _SubAccountManagermentPageState();
}

class _SubAccountManagermentPageState extends State<SubAccountManagermentPage> {


  TextEditingController emailController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController enterPassword = TextEditingController();

  EasyRefreshController easyRefreshController = EasyRefreshController(
    controlFinishRefresh: false,
    controlFinishLoad: true,
  );
  ///sub list
  int page = 1;
  List dataArr = [];

  requestDataWithList()async{
    var params = {
      'page':page,
      'page_size':2000
    };
    var json = await DioManager().kkRequest(
        widget.accountType =='Suppler'?
        Address.supplierSubAccountList:
        Address.companySubAccountList,
        params: params);

    SubAccountManagerModel model = SubAccountManagerModel.fromJson(json);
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


    setState(() {

    });
  }
  /// sub create 
  requestDataWithCreate()async{
    var params = {
      'email':emailController.text,
      'name':nameController.text,
      'password':password.text,
      'confirmed_password':enterPassword.text,
    };
    var json = await DioManager().kkRequest(
        widget.accountType =='Suppler'?
        Address.supplierSubAccountCreate:
        Address.companySubAccountCreate,
        bodyParams: params);
    if(json['code'] == 200){
      requestDataWithList();
      Get.back();
    }
    // BotToast.showText(text: json['message']['message']);
  }

  /// sub delete
  requestDataWithDelete(var userId)async{
    var params = {
      'user_id':userId
    };
    var json = await DioManager().kkRequest(
        widget.accountType =='Suppler'?
        Address.supplierSubAccountDelete:
        Address.companySubAccountDelete,

        bodyParams: params);
    if(json['code'] == 200){
      requestDataWithList();
      // Get.back();
    }
    BotToast.showText(text: json['message']['message']);
  }

  /// sup detail
   requestDataWithDetail(var id)async{
    var params = {
      'sub_account_user_id':id,
    };
    var json = await DioManager().kkRequest(
        widget.accountType =='Suppler'?
        Address.supplierSubAccoutLogin:
        Address.companySubAccoutLogin,
        bodyParams: params);
    SupAccountModel model = SupAccountModel.fromJson(json);

    await PersistentStorage().setStorage('token', model.data?.token);
    await PersistentStorage().setStorage('supplierToken', model.data?.supplierToken);
    await PersistentStorage()
        .setStorage('socket_key', model.data?.socketKey);
    await PersistentStorage().setStorage('id', model.data?.id);
    await PersistentStorage().setStorage('phone', model.data?.phone);

    Get.offAll(TabPage1());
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
        title: Text(I18nContent.subAccountManagement.tr),
        // actions: [TextButton(onPressed: () {}, child: Text('Edit'))],
      ),
      body: Column(
        children: [
          Expanded(
              child: EasyRefresh(
                controller: easyRefreshController,
                onRefresh: () async {
                  page = 1;
                  requestDataWithList();
                },
                onLoad: ()async{
                  page++;
                  requestDataWithList();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 15),
                  itemBuilder: (BuildContext context, int index) {
                    SubAccountManagerList model = dataArr[index];
                    return SwipeActionCell(
                        key: ObjectKey(dataArr[index]),
                      trailingActions: <SwipeAction>[
                        SwipeAction(
                            title: I18nContent.delete.tr,
                            onTap: (CompletionHandler handler) async {
                              requestDataWithDelete(model.userId!);
                              await handler(true);
                              setState(() {});
                            },
                            color: Colors.red),
                      ],
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: () {
                                // Get.back(result: model.email!);
                              widget.type ==0?Get.defaultDialog(
                                  title: I18nContent.hint.tr,
                                  content: Column(
                                    children: [
                                      Text(I18nContent.doYouWantToSwitchToSubAccount.tr)
                                    ],
                                  ),
                                  confirm: MaterialButton(onPressed: (){
                                    requestDataWithDetail(model.userId);
                                  },child: Text(I18nContent.enterLabel.tr),),
                                  cancel:  MaterialButton(onPressed: (){
                                    Get.back();
                                  },child: Text(I18nContent.searchCancel.tr),),
                                ):Get.back(result: model.email);
                                // requestDataWithDetail(model.userId);
                              },
                              child: Container(
                                padding: const EdgeInsets.only(left: 25, right: 25),
                                height: 75,
                                color: Colors.white,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 50,
                                          height: 50,
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              color: kDTCloud50,
                                              borderRadius:
                                              BorderRadius.all(Radius.circular(25)),
                                            ),
                                            clipBehavior: Clip.hardEdge,
                                            child: CachedNetworkImage(
                                              imageUrl:
                                              '${Address.storage}/'
                                                  '${model.avatar}',
                                              fit: BoxFit.cover,
                                              progressIndicatorBuilder:
                                                  (context, url, downloadProgress) =>
                                                  CircularProgressIndicator(
                                                      value: downloadProgress.progress),
                                              errorWidget: (context, url, error) =>
                                              const Icon(Icons.error),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 10,
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              '${model.nickName}',),
                                            const SizedBox(
                                              height: 5,
                                            ),
                                            Text(
                                              'Hong Kong',
                                              style: TextStyle(
                                                  color: AppColor.smallTextColor),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Image.asset(
                                      'images/ic_arrow_right.png',
                                      width: 10,
                                      height: 10,
                                    )
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              color: AppColor.lineColor,
                              height: 1,
                            )
                          ],
                        ),
                    );
                  },
                  itemCount: dataArr.length,
                ),
              )
          ),
          GestureDetector(
            onTap: (){
              Get.defaultDialog(
                title: I18nContent.addSubAccount.tr,
                content:Column(
                  children: [
                    // Container(
                    //   height: 45,
                    //   child: TextField(
                    //     autofocus: true,
                    //     decoration: InputDecoration(
                    //         hintText: '請輸入電郵'
                    //     ),
                    //     controller: emailController,
                    //   ),
                    // ),
                    Center(
                      child: Container(
                        padding: EdgeInsets.only(left: 5),
                        alignment: Alignment.center,
                        width: Get.width - 50,
                        height: 40,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                            boxShadow:[
                              BoxShadow(
                                color: Colors.grey.shade200,
                                offset: Offset(0, 0),
                                blurRadius: 3,
                                spreadRadius: 1,
                              ),
                            ]
                        ),
                        child: TextField(
                          autofocus: true,
                          controller: nameController,
                          keyboardType:TextInputType.emailAddress,
                          style: TextStyle(
                              fontSize: 14
                          ),
                          decoration: InputDecoration(
                            hintText: I18nContent.pleaseName.tr,
                            hintStyle: TextStyle(fontSize: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 5,),
                    Center(
                      child: Container(
                        padding: EdgeInsets.only(left: 5),
                        alignment: Alignment.center,
                        width: Get.width - 50,
                        height: 40,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                            boxShadow:[
                              BoxShadow(
                                color: Colors.grey.shade200,
                                offset: Offset(0, 0),
                                blurRadius: 3,
                                spreadRadius: 1,
                              ),
                            ]
                        ),
                        child: TextField(
                          controller: emailController,
                          keyboardType:TextInputType.emailAddress,
                          style: TextStyle(
                              fontSize: 14
                          ),
                          decoration: InputDecoration(
                            hintText: I18nContent.emailAddressLabel.tr,
                            hintStyle: TextStyle(fontSize: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 5,),
                    Center(
                      child: Container(
                        padding: EdgeInsets.only(left: 5),
                        alignment: Alignment.center,
                        width: Get.width - 50,
                        height: 40,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                            boxShadow:[
                              BoxShadow(
                                color: Colors.grey.shade200,
                                offset: Offset(0, 0),
                                blurRadius: 3,
                                spreadRadius: 1,
                              ),
                            ]
                        ),
                        child: TextField(
                          controller: password,
                          obscureText: true,
                          style: TextStyle(
                              fontSize: 14
                          ),
                          decoration: InputDecoration(
                            hintText: I18nContent.pleaseEnterYourPassword.tr,
                            hintStyle: TextStyle(fontSize: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 5,),
                    Center(
                      child: Container(
                        padding: EdgeInsets.only(left: 5),
                        alignment: Alignment.center,
                        width: Get.width - 50,
                        height: 40,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                            boxShadow:[
                              BoxShadow(
                                color: Colors.grey.shade200,
                                offset: Offset(0, 0),
                                blurRadius: 3,
                                spreadRadius: 1,
                              ),
                            ]
                        ),
                        child: TextField(
                          controller: enterPassword,
                          obscureText: true,
                          style: TextStyle(
                              fontSize: 14
                          ),
                          decoration: InputDecoration(
                            hintText: I18nContent.confirmedPassword.tr,
                            hintStyle: TextStyle(fontSize: 14),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),

                  ],
                ),
                confirm: MaterialButton(onPressed: (){
                  if(!GetUtils.isEmail(emailController.text)){
                    BotToast.showText(text: '請輸入正確的電郵');
                    return;
                  }
                  if(password.text.isEmpty){
                    BotToast.showText(text: '請輸入密碼');
                    return;
                  }
                  if(enterPassword.text != password.text){
                    BotToast.showText(text: '兩次密碼不一致');
                    return;
                  }
                  requestDataWithCreate();
                },child: Text(I18nContent.enterLabel.tr),),
                cancel:  MaterialButton(onPressed: (){
                  Get.back();
                },child: Text(I18nContent.searchCancel.tr),),
              );
            },
            child: Container(
              color: Colors.white,
              height: 80,
              margin: EdgeInsets.only(bottom: kBottomNavigationBarHeight),
              child: Center(
                child: Container(
                  height: 65,
                  margin: EdgeInsets.only(left: 35, right: 25),
                  padding: EdgeInsets.only(right: 0),
                  child: DottedBorder(
                    color: Colors.grey,
                    borderType: BorderType.RRect,
                    radius: Radius.circular(4),
                    strokeWidth: 0.5,
                    child: ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                I18nContent.addSubAccountManagement.tr,
                                style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.smallTextColor,
                                    fontWeight: FontWeight.w600),
                              ),
                              SizedBox(
                                width: 25,
                              ),
                              Image.asset(
                                'images/ic_add.png',
                                width: 25,
                                height: 25,
                              ),
                            ],
                          ),
                        )),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}


class SubAccountManagerModel {
  int? code;
  String? message;
  Data? data;

  SubAccountManagerModel({this.code, this.message, this.data});

  SubAccountManagerModel.fromJson(Map<String, dynamic> json) {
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
  List<SubAccountManagerList>? list;
  int? totalRows;
  int? totalPage;

  Data({this.list, this.totalRows, this.totalPage});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['list'] != null) {
      list = <SubAccountManagerList>[];
      json['list'].forEach((v) {
        list!.add( SubAccountManagerList.fromJson(v));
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

class SubAccountManagerList {
  int? id;
  String? nickName;
  String? avatar;
  String? email;
  int? userId;

  SubAccountManagerList({this.email,this.id, this.nickName, this.avatar, this.userId});

  SubAccountManagerList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nickName = json['nick_name'];
    avatar = json['avatar'];
    userId = json['user_id'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['nick_name'] = this.nickName;
    data['avatar'] = this.avatar;
    data['user_id'] = this.userId;
    return data;
  }
}
