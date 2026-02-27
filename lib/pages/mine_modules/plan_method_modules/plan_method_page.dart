import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/components/my_webview.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';

import '../../../components/in_app_webiew_example.screen.dart';
import 'my_plan_page.dart';
class PlanMethodPage extends StatefulWidget {
  const PlanMethodPage({Key? key}) : super(key: key);

  @override
  State<PlanMethodPage> createState() => _PlanMethodPageState();
}



class _PlanMethodPageState extends State<PlanMethodPage> with SingleTickerProviderStateMixin{


  StripeInfoModel? _stripeInfoModel;

  requestDataWithInfo()async{
    var json = await DioManager().kkRequest(Address.stripeInfo);

    StripeInfoModel model = StripeInfoModel.fromJson(json);

    _stripeInfoModel = model;
    setState(() {

    });
  }

  var priceJson;
  requestDataWithStripeConfig()async{
    var json = await DioManager().kkRequest(Address.stripeConfig);
    priceJson = json;
    setState(() {

    });
  }

  // https://app.foodbuyer.com.hk/payment?token=265|2Jv1fAlcDq5KWMIgipqzDAueXvczQQrIE7NtyZYv&plan=1

  //
  // token 是登录用户的token
  // plan 是订阅的id,  1,2,3
  // 在加个语言参数
  // lang=
  // en
  // zh_HK
  // zh_CN
  String urlStr = '';

  late TabController _tabController;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    initData();
    requestDataWithInfo();
    requestDataWithStripeConfig();
    _tabController = TabController(length: 2, vsync: this);
    // initUrlStr();
  }
  String token = '';
  initData()async{
    token = await PersistentStorage().getStorage('token');
  }


  initUrlStr(int plan){
    return urlStr = 'http://app.foodbuyer.com.hk/payment?token=${token}&plan=${plan}&lang=zh_HK';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(onPressed: (){
            Get.to(MyPlanPage());
          }, child: Text(I18nContent.myPlan.tr))
        ],
      ),
      body: Column(
        children: [

          // Text('當前會員等級:${_stripeInfoModel?.data?.vipName}'),
          // Text('發帖:${_stripeInfoModel?.data?.post}'),
          // Text('發商品:${_stripeInfoModel?.data?.product}'),
          // Text('廣告通知:${_stripeInfoModel?.data?.ad}'),
          // Text('子賬號:${_stripeInfoModel?.data?.subAccount}'),

          Center(child: Text(I18nContent.plan.tr,style: Theme.of(context).
          textTheme.headlineSmall!.copyWith(
            color: Colors.black,fontWeight: FontWeight.w500,fontSize: 21
          ),)),

          Container(
            height: 45,
            child: TabBar(
                controller: _tabController,
                tabs: [
                  Text(I18nContent.monthlyFee.tr),
                  Text(I18nContent.annualFee.tr),
            ]),
          ),

          Expanded(child: TabBarView(
            controller: _tabController,
            children: [
              monthlyFee(),
              annualFee(),
            ],

          )),

        ],
      ),
    );
  }

  Widget monthlyFee(){
    return priceJson==null?SizedBox():
      ListView(
      children: [
        Container(
          margin: EdgeInsets.all(10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              border: Border.all(color: kDTCloud500,width: 5)
          ),
          height: 180,
          width: Get.width,
          child: Column(
            children: [
              SizedBox(height: 15,),
              Text(I18nContent.planTitle1.tr,style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,color: kDTCloud500,fontSize: 21
              ),),
              Text('HK\$${priceJson['data']['plans'][0]['price']??''}',style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,
                  color: kDTCloud500,fontSize: 30
              ),),
              SizedBox(height: 15,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(onPressed: ()async{
                    var language =   await PersistentStorage().getStorage('language');
                    if(language == 'english'){
                      dialogText('${priceJson['data']['plans'][0]['remark_en']??''}');

                    }else{
                      dialogText('${priceJson['data']['plans'][0]['remark']??''}');

                    }                  },
                    color: kDTCloud500,
                    height: 45,
                    minWidth: 120,
                    shape: const RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                    child: Text(I18nContent.learnMore.tr,
                      style: TextStyle(color: Colors.white),),),
                  SizedBox(width: 5,),
                  MaterialButton(onPressed: (){
                    Get.to(InAppWebViewExampleScreen(initUrlStr(1)));
                  },
                    color: kDTCloud500,
                    height: 45,
                    minWidth: 120,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                    child: Text(I18nContent.clickHereToBuy.tr,
                      style: TextStyle(color: Colors.white),),)
                ],
              )
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.all(10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(25)),
              border: Border.all(color: kDTCloud500,width: 5)
          ),
          height: 180,
          width: Get.width,
          child: Column(
            children: [
              SizedBox(height: 15,),
              Text(I18nContent.planTitle2.tr,style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,color: kDTCloud500,fontSize: 21
              ),),
              Text('HK\$${priceJson['data']['plans'][1]['price']??''}',style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,
                  color: kDTCloud500,fontSize: 30
              ),),
              SizedBox(height: 15,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(onPressed: ()async{
                    var language =   await PersistentStorage().getStorage('language');
                    if(language == 'english'){
                      dialogText('${priceJson['data']['plans'][1]['remark_en']??''}');

                    }else{
                      dialogText('${priceJson['data']['plans'][1]['remark']??''}');

                    }

                  },child: Text(I18nContent.learnMore.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  ),
                  SizedBox(width: 5,),
                  MaterialButton(onPressed: (){

                    Get.to(InAppWebViewExampleScreen(initUrlStr(2)));
                  },child: Text(I18nContent.clickHereToBuy.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  )
                ],
              )
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.all(10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(25)),
              border: Border.all(color: kDTCloud500,width: 5)
          ),
          height: 180,
          width: Get.width,
          child: Column(
            children: [
              SizedBox(height: 15,),
              Text(I18nContent.planTitle3.tr,style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,color: kDTCloud500,fontSize: 21
              ),),
              Text('HK\$${priceJson['data']['plans'][2]['price']??''}',style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,
                  color: kDTCloud500,fontSize: 30
              ),),
              SizedBox(height: 15,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(onPressed: ()async{
                    var language =   await PersistentStorage().getStorage('language');
                    if(language == 'english'){
                      dialogText('${priceJson['data']['plans'][2]['remark_en']??''}');

                    }else{
                      dialogText('${priceJson['data']['plans'][2]['remark']??''}');

                    }

                  },child: Text(I18nContent.learnMore.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  ),
                  SizedBox(width: 5,),
                  MaterialButton(onPressed: (){

                    Get.to(InAppWebViewExampleScreen(initUrlStr(3)));
                  },child: Text(I18nContent.clickHereToBuy.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  )
                ],
              )

            ],
          ),
        ),
      ],
    );
  }


  Widget annualFee(){
    return priceJson==null?SizedBox():
     ListView(
      children: [
        Container(
          margin: EdgeInsets.all(10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              border: Border.all(color: kDTCloud500,width: 5)
          ),
          height: 180,
          width: Get.width,
          child: Column(
            children: [
              SizedBox(height: 15,),
              Text(I18nContent.planTitle4.tr,style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,color: kDTCloud500,fontSize: 21
              ),),
              Text('HK\$${priceJson['data']['plans'][3]['price']??''}',style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,
                  color: kDTCloud500,fontSize: 30
              ),),
              SizedBox(height: 15,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(onPressed: ()async{
                    var language =   await PersistentStorage().getStorage('language');
                    if(language == 'english'){
                      dialogText('${priceJson['data']['plans'][3]['remark_en']??''}');

                    }else{
                      dialogText('${priceJson['data']['plans'][3]['remark']??''}');

                    }
                  },
                    color: kDTCloud500,
                    height: 45,
                    minWidth: 120,
                    shape: const RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                    child: Text(I18nContent.learnMore.tr,
                      style: TextStyle(color: Colors.white),),),
                  SizedBox(width: 5,),
                  MaterialButton(onPressed: (){
                    Get.to(InAppWebViewExampleScreen(initUrlStr(4)));
                  },
                    color: kDTCloud500,
                    height: 45,
                    minWidth: 120,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                    child: Text(I18nContent.clickHereToBuy.tr,
                      style: TextStyle(color: Colors.white),),)
                ],
              )
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.all(10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(25)),
              border: Border.all(color: kDTCloud500,width: 5)
          ),
          height: 180,
          width: Get.width,
          child: Column(
            children: [
              SizedBox(height: 15,),
              Text(I18nContent.planTitle5.tr,style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,color: kDTCloud500,fontSize: 21
              ),),
              Text('HK\$${priceJson['data']['plans'][4]['price']??''}',style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,
                  color: kDTCloud500,fontSize: 30
              ),),
              SizedBox(height: 15,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(onPressed: ()async{
                    var language =   await PersistentStorage().getStorage('language');
                    if(language == 'english'){
                      dialogText('${priceJson['data']['plans'][4]['remark_en']??''}');

                    }else{
                      dialogText('${priceJson['data']['plans'][4]['remark']??''}');

                    }
                  },child: Text(I18nContent.learnMore.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  ),
                  SizedBox(width: 5,),
                  MaterialButton(onPressed: (){

                    Get.to(InAppWebViewExampleScreen(initUrlStr(5)));
                  },child: Text(I18nContent.clickHereToBuy.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  )
                ],
              )
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.all(10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(25)),
              border: Border.all(color: kDTCloud500,width: 5)
          ),
          height: 180,
          width: Get.width,
          child: Column(
            children: [
              SizedBox(height: 15,),
              Text(I18nContent.planTitle6.tr,style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,color: kDTCloud500,fontSize: 21
              ),),
              Text('HK\$${priceJson['data']['plans'][5]['price']??''}',style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w500,
                  color: kDTCloud500,fontSize: 30
              ),),
              SizedBox(height: 15,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MaterialButton(onPressed: ()async{
                    // dialogText(I18nContent.planText3.tr);
                  var language =   await PersistentStorage().getStorage('language');
                  if(language == 'english'){
                    dialogText('${priceJson['data']['plans'][5]['remark_en']??''}');

                  }else{
                    dialogText('${priceJson['data']['plans'][5]['remark']??''}');

                  }
                  print(language);

                  },child: Text(I18nContent.learnMore.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  ),
                  SizedBox(width: 5,),
                  MaterialButton(onPressed: (){
                    initUrlStr(3);
                    Get.to(InAppWebViewExampleScreen(initUrlStr(6)));
                  },child: Text(I18nContent.clickHereToBuy.tr,style: TextStyle(color: Colors.white),),color: kDTCloud500,
                    minWidth: 120,height: 45,
                    shape: RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ),
                  )
                ],
              )

            ],
          ),
        ),
      ],
    );
  }

  ///彈框

  void dialogText(var msg) {
    Get.defaultDialog(
      cancel: TextButton(
        onPressed: () {
          Get.back();
        },
        child: Text(
          I18nContent.enterLabel.tr,
        ),
      ),
      title: I18nContent.plan1.tr,
      content: Container(
        padding: EdgeInsets.only(right: 25),
        // color: Colors.red,
        child: Text('${msg}'),
      ),
    );
  }
}


