import 'dart:async';
import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/my_address_modules/my_address_list_page.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/order_page.dart';
import 'package:food_buyer/pages/home_modules/post_create_page.dart';
import 'package:food_buyer/pages/login_modules/login_in_page.dart';
import 'package:food_buyer/pages/login_modules/login_page.dart';
import 'package:food_buyer/pages/login_modules/select_region_modules/select_language_page.dart';
import 'package:food_buyer/pages/mine_modules/my_invoice_modules/my_invoice_page.dart';
import 'package:food_buyer/pages/mine_modules/plan_method_modules/plan_method_page.dart';
import 'package:food_buyer/pages/mine_modules/post_updata_modules/post_page.dart';
import 'package:food_buyer/pages/mine_modules/preferences_modules/preferences_page.dart';
import 'package:food_buyer/pages/mine_modules/setting_fingerprint_login/setting_fingerprint_login_page.dart';
import 'package:food_buyer/pages/mine_modules/sub_account_managerment_page.dart';
import 'package:food_buyer/pages/mine_modules/sub_account_model.dart';
import 'package:food_buyer/pages/mine_modules/supplier_follow_page.dart';
import 'package:food_buyer/pages/mine_modules/updata_cate_modules/updata_cate_page.dart';
import 'package:food_buyer/pages/vip_modules/vip_page.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/dio_manager.dart';
import '../../utils/event_utils.dart';
import '../../utils/socket_utils.dart';
import '../../utils/websocket_kk.dart';
import '../bottom_nav_moudules/bottom_tab_controller.dart';
import '../favourite_modules/follow_list_modules/follow_list_page.dart';
import '../login_modules/select_region_modules/select_region_page.dart';
import '../payment_modules/payment_page.dart';
import 'account_profile_page.dart';
import 'ads_list_page.dart';
import 'buyer_invoice_page.dart';
import 'commodity_managetment_modules/commodity_managetment_page.dart';
import 'commodity_managetment_modules/product_cate_page.dart';
import 'helper_page.dart';
import 'notification_page.dart';
import 'supplier_detail_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({Key? key}) : super(key: key);

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {

  List <String>accountMenuName = [
    '',
    I18nContent.follow,
    I18nContent.supportCentre,
    I18nContent.contactUs,
    I18nContent.myInvoice, /// 我的发票隐藏
    I18nContent.languageSettings,
    // I18nContent.personalPreferences.tr
  ];

  List accountMenuImage = [
    '',
    'images/ic_favourite.png',
    'images/ic_support_centre.png',
    'images/ic_contactus.png',
    'images/ic_create_post.png', /// 我的发票隐藏
    'images/ic_setting.png',
    // 'images/ic_setting.png',
  ];

  List <String>supplierMenuName = [
    '',
    I18nContent.accountManagement,
    I18nContent.subAccountManagement,
    // I18nContent.createPost.tr,
    // I18nContent.createProduct.tr,
    I18nContent.promotionNotification,
    I18nContent.commodityManagement,
    I18nContent.editPost,
    I18nContent.myInvoice, /// 我的发票隐藏
    I18nContent.follow,
    I18nContent.supportCentre,
    I18nContent.contactUs,
    I18nContent.languageSettings,
    I18nContent.settings,
    I18nContent.preferences,
    I18nContent.fingerprintLogin,
    I18nContent.myAddress,
    I18nContent.orderList,
  ];
  List supplierMenuImage = [
    '',
    'images/ic_accmanagerment.png',
    'images/ic_sup_acmanager.png',
    // 'images/ic_create_post.png',
    // 'images/ic_create_product.png',
    'images/ic_promotion.png',
    'images/ic_create_product.png',

    'images/ic_create_post.png',
    'images/ic_create_post.png', /// 我的发票隐藏
    'images/ic_favourite.png',
    'images/ic_support_centre.png',
    'images/ic_contactus.png',
    'images/ic_setting.png',
    'images/ic_setting.png',
    'images/ic_setting.png',
    'images/ic_setting.png',
    'images/ic_setting.png',
    'images/ic_setting.png',
    'images/ic_setting.png',
  ];

  List <String> supplierChildName = [
    '',
    // I18nContent.accountManagement,
    // I18nContent.subAccountManagement,
    // I18nContent.createPost.tr,
    // I18nContent.createProduct.tr,
    I18nContent.promotionNotification,
    I18nContent.commodityManagement,
    I18nContent.editPost,

    I18nContent.follow,
    I18nContent.supportCentre,
    I18nContent.contactUs,
    I18nContent.languageSettings,
    I18nContent.settings,
  ];
  List <String> supplierChildImage = [
    '',
    // 'images/ic_accmanagerment.png',
    // 'images/ic_sup_acmanager.png',
    // 'images/ic_create_post.png',
    // 'images/ic_create_product.png',
    'images/ic_promotion.png',
    'images/ic_create_product.png',

    'images/ic_create_post.png',
    'images/ic_favourite.png',
    'images/ic_support_centre.png',
    'images/ic_contactus.png',
    'images/ic_setting.png',
    'images/ic_setting.png',
  ];


  List <String> enterPriceName = [
    '',
    I18nContent.subAccountManagement,
    I18nContent.follow,
    I18nContent.supportCentre,
    I18nContent.contactUs,
    I18nContent.languageSettings,
  ];
  List enterPriceImage = [
    '',
    'images/ic_sup_acmanager.png',
    'images/ic_favourite.png',
    'images/ic_support_centre.png',
    'images/ic_contactus.png',
    'images/ic_setting.png',
    // 'images/ic_setting.png',
  ];

  /// 获取个人信息
  ProfileModel? profileModel;
  requestDataWithProfile() async {
    var params = {
      'user_id':await PersistentStorage().getStorage('id'),
    };
    var json = await DioManager().kkRequest(
      Address.userInfo,bodyParams: params
    );
    ProfileModel model = ProfileModel.fromJson(json);
    profileModel = model;
    await PersistentStorage().setStorage('type', profileModel?.data?.type);
    setState(() {});
  }
  /// 退出登录
  requestDataWithLoginOut()async{
    var json = await DioManager().kkRequest(Address.loginOut);
    if(json['code'] == 200){
      WebSocketUtility().autoClose = false;
      WebSocketUtility().closeSocket();
      await PersistentStorage().removeStorage('token');
      await PersistentStorage().removeStorage('socket_key');
      Get.offAll(LoginPage());
    }else{
      BotToast.showText(text: json['message']);
    }
  }

  /// 删除账号
  requestDataWithDeleteAccount()async{
    var json = await DioManager().kkRequest(Address.userDeleteAccount);
    if(json['code'] == 200){
      WebSocketUtility().autoClose = false;
      WebSocketUtility().closeSocket();
      await PersistentStorage().removeStorage('token');
      await PersistentStorage().removeStorage('socket_key');
      Get.offAll(LoginPage());
    }else{
      BotToast.showText(text: json['message']);
    }
  }

  StreamSubscription? eventBusFn;
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    eventBusFn!.cancel();
  }


  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    requestDataWithProfile();

    eventBusFn = EventBusUtil.listen((event) {
      print('menuRefresh===${event}');
      if (event == 'menuRefresh') {
        requestDataWithProfile();
      }
    });

    // eventBusFn = eventBus.on<EventFn>().listen((event) {
    //
    //   if(event.obj == 'menuRefresh'){
    //     requestDataWithProfile();
    //   }
    //
    // });
    getSuppliertToken();
  }
  var _supplierToken;

  getSuppliertToken()async{
    var supplierToken = await PersistentStorage().getStorage('supplierToken');
    _supplierToken = supplierToken;
    setState(() {

    });
  }

  requestDataWithSwitchAccount()async{
    var params = {
      'supplier_token':_supplierToken
    };
    var json = await DioManager().kkRequest(
        profileModel?.data?.type==4?
        Address.supplierSubAccoutBack:
        Address.companySubAccoutBack,bodyParams: params);

    if(json['code'] == 500){
      BotToast.showText(text: json['message']);
      return;
    }

    SupAccountModel model = SupAccountModel.fromJson(json);

    await PersistentStorage().setStorage('token', model.data?.token);
    // await PersistentStorage().setStorage('supplierToken', model.data?.supplierToken);
    await PersistentStorage()
        .setStorage('socket_key', model.data?.socketKey);
    await PersistentStorage().setStorage('id', model.data?.id);
    await PersistentStorage().setStorage('phone', model.data?.phone);

    await PersistentStorage().removeStorage('supplierToken');
    Get.offAll(TabPage1());
  }

  @override
  Widget build(BuildContext context) {
    ThemeData baseColor = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title:  Text(I18nContent.menu.tr),
        actions: [
          profileModel?.data?.type == 4||profileModel?.data?.type==5?TextButton(onPressed:(){
            requestDataWithSwitchAccount();
          }, child: Text(I18nContent.switchPrimaryAccount.tr)):SizedBox()

          // TextButton(onPressed: (){
          //   Get.to(AdsListPage());
          // }, child: Text('通知'))
        ],
      ),
      body: Column(
        children: [
          Expanded(child: ListView.separated(itemBuilder: (context,index){
            if(index == 0){
              return GestureDetector(
                onTap: () {
                  /// type=5 商业买家 子账号
                  ///
                  profileModel?.data?.type==3||profileModel?.data?.type==4?
                  Get.to(SupplierDetailPage()):
                  Get.to(AccountProfilePage());
                },
                child: Container(
                  margin: EdgeInsets.only(top: 15,bottom: 15),
                  padding: const EdgeInsets.only(left: 10, right: 25
                      ,top: 10,bottom: 10),
                  // height: 55,
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Center(
                            child: Container(
                              height: 60,
                              width: 60,
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(30)),
                              ),
                              clipBehavior: Clip.hardEdge,
                              child: CachedNetworkImage(
                                imageUrl: '${Address.storage}/'
                                    '${profileModel?.data?.avatar}',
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
                              Container(

                                width: Get.width - 150,
                                child: Text(
                                  profileModel?.data?.type==1?'${profileModel?.data?.nickName}':
                                  profileModel!.data!.supplier==null?'${profileModel?.data?.company['company_name']}':
                                      '${profileModel?.data?.supplier['supplier_name']}',
                                  maxLines: 1,
                                  style: baseColor.textTheme.titleLarge,
                                ),
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Container(
                                padding: EdgeInsets.only(left: 0,right: 5),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(15)),
                                  // color: kDTCloud700,
                                ),
                                // width: 70,
                                // height: 30,
                                child: Text(
                                 profileModel?.data?.type==3?I18nContent.supplier.tr:profileModel?.data?.type==1?
                                 I18nContent.individualBuyer.tr:profileModel?.data?.type==4?I18nContent.childen.tr:
                                     profileModel?.data?.type ==5?I18nContent.enterpriceChilden.tr:
                                 I18nContent.enterPriseBuyerLabel.tr,
                                  style: baseColor.textTheme.bodySmall!
                                      .copyWith(color: kDTCloud700,fontWeight: FontWeight.w500),maxLines: 1,
                                ),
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
              );
            }
            return Container(
              height: 55,
              color: Colors.white,
              child: ListTile(
                onTap: () => profileModel?.data?.type==3?onSupplierTap(index):profileModel?.data?.type==4?
                onSupplierChildTap(index):profileModel?.data?.type == 2?onEnterPrice(index):
                onTap(index),
                leading:profileModel?.data?.type==3?
                Image.asset('${supplierMenuImage[index]}',width: 35,height: 35,):
                profileModel?.data?.type==4?
                Image.asset('${supplierChildImage[index]}',width: 35,height: 35,):
                profileModel?.data?.type==2?Image.asset('${enterPriceImage[index]}',width: 35,height: 35,):
                Image.asset('${accountMenuImage[index]}',width: 35,height: 35,),

                title:profileModel?.data?.type==3?
                Text('${supplierMenuName[index].tr}'):
                profileModel?.data?.type ==4?
                Text('${supplierChildName[index].tr}'):profileModel?.data?.type ==2?Text('${enterPriceName[index].tr}'):
                Text('${accountMenuName[index].tr}'),
                trailing: Image.asset('images/ic_arrow_right.png',width: 10,height: 10,),



              ),
            );

          },
              separatorBuilder: (context,index){
            return Container(
              height: 1,
              color: Colors.grey.shade200,
            );
          }, itemCount: profileModel?.data?.type==3?supplierMenuName.length:profileModel?.data?.type==4?
          supplierChildName.length:profileModel?.data?.type==2?enterPriceName.length:
          accountMenuImage.length)),


          SizedBox(height: 15,),
          GestureDetector(
            onTap: () async {
              Get.defaultDialog(
                  title: I18nContent.hint.tr,
                  content: Text(I18nContent.areYouSureToLogOut.tr),
                  cancel: MaterialButton(
                    onPressed: () {
                      Get.back();
                    },
                    child: Text(I18nContent.searchCancel.tr),
                  ),
                  confirm: MaterialButton(
                    onPressed: () {
                      Get.back();
                      requestDataWithLoginOut();

                    },
                    child: Text(
                      I18nContent.enterLabel.tr,
                      style: TextStyle(color: AppColor.themeColor),
                    ),
                  ));
            },
             child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                  onTap: () async {
                    Get.defaultDialog(
                        title: I18nContent.hint.tr,
                        content: Text(I18nContent.areYouSureDelete.tr),
                        cancel: MaterialButton(
                          onPressed: () {
                            Get.back();
                          },
                          child: Text(I18nContent.searchCancel.tr),
                        ),
                        confirm: MaterialButton(
                          onPressed: () {
                            Get.back();
                            requestDataWithDeleteAccount();
                          },
                          child: Text(
                            I18nContent.enterLabel.tr,
                            style: TextStyle(color: AppColor.themeColor),
                          ),
                        ));
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 65,
                    color: Colors.red,
                    child: Text(
                      I18nContent.deleteAccount.tr,
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),),
                SizedBox(width: 5,),
                Expanded(
                  flex: 4,
                  child: Container(
                  alignment: Alignment.center,
                  height: 65,
                  color: kDTCloud100,
                  child: Text(
                    I18nContent.loginOut.tr,
                    style: TextStyle(
                        color: AppColor.smallTextColor,
                        fontWeight: FontWeight.w500),
                  ),
                ),),
              ],
            ),
          ),
        ],
      ),
    );
  }
  onEnterPrice(index)async{
    if(index == 1){
      Get.to(SubAccountManagermentPage(0,'enterPrice'));
    }
    else if(index == 2){
      Get.to(const SupplierFollowPage());
    }else if(index == 3){
      Get.to(const HelperPage());
    } else if(index == 4){

      const url = 'whatsapp://send?phone=85297226729';
      await canLaunch(url)?
      launch(url):
      BotToast.showText(text: 'whatsapp is not installed');

    }else if(index ==5){
    Get.to(SelectLanguagePage());
    }
  }

  onSupplierTap(index)async{
    if(index == 1){
      Get.to(PlanMethodPage());
    }else if(index == 2){
      Get.to(SubAccountManagermentPage(0,'Suppler'));
    }
    // else if(index == 3){
    //   Get.to(PostCreatePage(0));
    // }
    // else if(index == 4){
    //   Get.to(PostCreatePage(1));
    // }
    else if(index == 3){
      Get.to(NotificationPage());
    }else if(index == 4){
      Get.to(CommodityManagetMentPage(profileModel?.data?.supplier_id,0));
      // Get.to(ProductCatePage(profileModel?.data?.supplier_id));
    }
    else if(index == 5){
      Get.to(PostPage(profileModel?.data?.supplier_id));
    }
    else if(index == 6){
      Get.to(MyInvoicePage());
    }
    else if(index == 7){
      Get.to(SupplierFollowPage());
    }else if(index == 8){
      Get.to(HelperPage());
    } else if(index == 9){
      // if(await canLaunchUrl(Uri.parse('https://wa.me/send?phone=85297226729'))){
      //   launch('https://wa.me/send?phone=85297226729');
      // }else{
      //   BotToast.showText(text: 'Web Error');
      // }
      // _launchUrl();
      const url = 'whatsapp://send?phone=85297226729';
      await canLaunch(url)?
      launch(url):
      BotToast.showText(text: 'whatsapp is not installed');

      // var encoded = Uri.encodeFull(url);
      // await launch(encoded );
    }else if(index ==10){
      Get.to(SelectLanguagePage());
    }else if(index == 11){
      Get.to(UpdateCatePage());
    }else if(index == 12){
      // Get.to(UpdateCatePage());
      Get.to(PreferencesPage());
    }else if(index == 13){
      /// 指紋登錄
      Get.to(SettingFingerprintLogin());
    }else if(index == 14){
      print('object');
      Get.to(MyAddressListPage());
    }else if(index == 15){
      print('object');
      Get.to(OrderPage());
    }
  }

  onSupplierChildTap(index)async{

    // else if(index == 3){
    //   Get.to(PostCreatePage(0));
    // }
    // else if(index == 4){
    //   Get.to(PostCreatePage(1));
    // }
     if(index == 1){
      Get.to(NotificationPage());
    }else if(index == 2){
       Get.to(ProductCatePage(profileModel?.data?.supplier_id));

       // Get.to(CommodityManagetMentPage(profileModel?.data?.supplier_id));
    }else if(index == 3){
      Get.to(PostPage(profileModel?.data?.supplier_id));
    }else if(index == 4){
      Get.to(SupplierFollowPage());
    }else if(index == 5){
      Get.to(HelperPage());
    } else if(index == 6){
       const url = 'whatsapp://send?phone=85297226729';
       await canLaunch(url)?
       launch(url):
       BotToast.showText(text: 'whatsapp is not installed');

    }else if(index ==7){
      Get.to(SelectLanguagePage());
    }else if(index == 8){
      Get.to(UpdateCatePage());
    }
  }

  onTap(index)async{
    if(index == 1){
      Get.to(const SupplierFollowPage());
    }else if(index == 2){
      Get.to(const HelperPage());
    } else if(index == 3){
      const url = 'whatsapp://send?phone=85297226729';
      await canLaunch(url)?
      launch(url):
      BotToast.showText(text: 'whatsapp is not installed');
    }else if(index ==4){
      // Get.to(SelectLanguagePage());
      // Get.to(SelectLanguagePage());
      Get.to(BuyerInvoicePage());
    }else if(index ==5){
      Get.to(SelectLanguagePage());
    }
  }
}



