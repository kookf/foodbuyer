import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/mine_modules/plan_method_modules/code_model.dart';
import 'package:get/get.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';

class MyPlanPage extends StatefulWidget {
  const MyPlanPage({Key? key}) : super(key: key);

  @override
  State<MyPlanPage> createState() => _MyPlanPageState();
}

class _MyPlanPageState extends State<MyPlanPage> {



  StripeInfoModel? _stripeInfoModel;

  TextEditingController codeController = TextEditingController();

  requestDataWithInfo()async{
    var json = await DioManager().kkRequest(Address.stripeInfo);

    StripeInfoModel model = StripeInfoModel.fromJson(json);

    _stripeInfoModel = model;
    setState(() {

    });
  }


  CodeModel? _codeModel;
  requestDataWithCouponUse(var code)async{
    var params = {
      'coupon_code':code,
    };
    var json = await DioManager().kkRequest(Address.couponUse,bodyParams:params);
    if(json['code']==400){
      BotToast.showText(text: json['message']);
      // return;
    }
    requestDataWithInfo();

  }
  requestDataWithCouponGet(var code)async{
    var params = {
      'coupon_code':code,
    };
    var json = await DioManager().kkRequest(Address.couponGet,bodyParams:params);
    if(json['code']==400){
      BotToast.showText(text: json['message']);
      return;
    }
    CodeModel model = CodeModel.fromJson(json);
    _codeModel = model;
    setState(() {

    });
  }
  
  /// 取消订阅
  /// 0 订阅到期取消 1 立即取消 (立即取消，才可以订阅其他的方案)
  requestDataWithCancel(var now)async{
    var params = {
      'plan':_stripeInfoModel?.data?.plan,
      'now':now,
    };
    var json = await DioManager().kkRequest(Address.stripeCancel,bodyParams: params);
    requestDataWithInfo();
    BotToast.showText(text: json['message']);
  }
  requestDataWithStripeResume()async{

    var params = {
      'plan':_stripeInfoModel?.data?.plan
    };
    var json = await DioManager().kkRequest(Address.stripeResume,bodyParams: params);
    requestDataWithInfo();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithInfo();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.myPlan.tr),
      ),
      body:      _stripeInfoModel?.data?.plan==null?SizedBox(
      ):ListView(
        children: [
          Center(child: Text(I18nContent.purchasedPlans.tr,style: Theme.of(context).textTheme.headlineLarge,)),

          Container(
            color: kDTCloud500,
            width: Get.width,
            alignment: Alignment.center,
            // height: 200,
            child: Column(
              children: [

                SizedBox(height: 15,),
                _stripeInfoModel?.data?.plan_expire==null?SizedBox():
                Text('有效期 ${_stripeInfoModel?.data?.plan_expire}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    color: Colors.white
                ),),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    Text('${_stripeInfoModel?.data?.vipName}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: Colors.white
                    ),),
                    _stripeInfoModel?.data?.canceled == true?Text('（取消中）'):SizedBox()
                  ],
                ),
                SizedBox(height: 15,),
                _stripeInfoModel?.data?.plan==null?SizedBox(): _stripeInfoModel?.data?.plan>0?TextButton(onPressed: (){
                  requestDataWithCancel(0);
                }, child: Text('取消訂閱',style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.white
                ),)):SizedBox(),
                _stripeInfoModel?.data?.plan==null?SizedBox():_stripeInfoModel?.data?.plan>0?TextButton(onPressed: (){
                  requestDataWithCancel(1);
                }, child: Text('立即取消訂閱',style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.white
                ),)):SizedBox(),
                _stripeInfoModel?.data?.canceled == true? TextButton(onPressed: (){
                  requestDataWithStripeResume();
                }, child: Text('恢复订阅',style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.white
                ),)):SizedBox(),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: 15,left: 15,right: 15),
            height: 300,
            width: Get.width - 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(15)),
              border: Border.all(color: kDTCloud500,width: 5)
            ),
            child: Column(
              children: [
                Expanded(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${I18nContent.currentMembershipLevel.tr}:${_stripeInfoModel?.data?.vipName}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w500
                    ),),
                    Text('${I18nContent.post.tr}:${_stripeInfoModel?.data?.post}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w500
                    )),
                    Text('${I18nContent.postProduct.tr}:${_stripeInfoModel?.data?.product}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w500
                    )),
                    Text('${I18nContent.notice.tr}:${_stripeInfoModel?.data?.ad}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w500
                    )),
                    Text('${I18nContent.subAccountManagement.tr}:${_stripeInfoModel?.data?.subAccount}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w500
                    )),
                  ],
                ),),
                Expanded(child: Container(
                  width: Get.width,
                  color: Colors.white,
                  child: Column(
                    children: [
                      Text(I18nContent.enterPromoCode.tr,style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w700,color: kDTCloud500,fontSize: 24
                      ),),
                      SizedBox(height: 15,),
                      Expanded(
                        child: Container(
                          color: kDTCloud500,
                          alignment: Alignment.center,
                          child: Container(
                            padding: EdgeInsets.only(left: 5),
                            color: Colors.white,
                            child: TextField(
                              textAlign: TextAlign.center,
                              controller: codeController,
                              decoration: InputDecoration(
                                hintText: I18nContent.enterPromoCode.tr,
                                border: InputBorder.none
                              ),
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                ))
              ],
            )
          ),
          SizedBox(height: 15,),
        _codeModel==null?SizedBox():Column(
            children: [
              Center(child: Text('有效期${_codeModel?.data?.validityNum}${getType()}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w500
              ),)),
              Center(child: Text('多送${_codeModel?.data?.postNum}次文章發佈',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w500
              ),)),
              Center(child: Text('多送${_codeModel?.data?.productNum}次產品發佈',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w500
              ),)),
              Center(child: Text('多送${_codeModel?.data?.adNum}次廣告推送',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w500
              ))),
              Center(child: Text('多送${_codeModel?.data?.subAccountNum}子账号',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w500
              ))),
              SizedBox(height: 25,),
              Center(
                child: Text('使用时间：${_codeModel?.data?.start_time} ~ ${_codeModel?.data?.end_time}',style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w500,fontSize: 12
                ),),
              )
            ],
          ),
          SizedBox(height: 25,),
          Container(
            margin: EdgeInsets.only(left: 15,right: 15),
            width: Get.width,
            child: MaterialButton(onPressed: (){
              requestDataWithCouponGet(codeController.text);
              requestDataWithCouponUse(codeController.text);
            },height: 45,shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(20))
            ),color: kDTCloud500,
            child: Text(I18nContent.usePromoCode.tr,style: Theme.of(context).textTheme.titleLarge!.copyWith(
              color: Colors.white
            ),),
            ),
           ),
          SizedBox(height: 25,),
        ],
      ),
    );
  }

  getType(){
    if(_codeModel?.data?.timeType == 0){
      return '';
    }else if(_codeModel?.data?.timeType == 1){
      return '日';
    }else if(_codeModel?.data?.timeType == 2){
      return '月';
    }else if(_codeModel?.data?.timeType == 3){
      return '年';
    }
  }
}

class StripeInfoModel {
  int? code;
  String? message;
  Data? data;

  StripeInfoModel({this.code, this.message, this.data});

  StripeInfoModel.fromJson(Map<String, dynamic> json) {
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
  int? post;
  int? product;
  int? ad;
  int? subAccount;
  String? vipName;

  var plan;
  var canceled;
  var plan_expire;

  Data({this.post, this.product, this.ad,
    this.subAccount,
    this.plan,
    this.canceled,
    this.plan_expire,
    this.vipName});

  Data.fromJson(Map<String, dynamic> json) {
    post = json['post'];
    product = json['product'];
    ad = json['ad'];
    subAccount = json['sub_account'];
    vipName = json['vip_name'];
    plan = json['plan'];
    canceled = json['canceled'];
    plan_expire = json['plan_expire'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['post'] = this.post;
    data['product'] = this.product;
    data['ad'] = this.ad;
    data['sub_account'] = this.subAccount;
    data['vip_name'] = this.vipName;
    return data;
  }
}

