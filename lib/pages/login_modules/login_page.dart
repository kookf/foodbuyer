import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/login_modules/cate_modules/cate_page.dart';
import 'package:food_buyer/pages/login_modules/register_modules/select_register_type_page.dart';
import 'package:food_buyer/pages/login_modules/select_region_modules/select_region_page.dart';
import 'package:food_buyer/pages/login_modules/verified_email_modules/verification_code_page.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:get/get.dart';
import '../../components/zhihu_swiper_pagination.dart';
import 'create_new_account_page.dart';
import 'login_in_page.dart';

class LoginPage extends GetView {

   LoginPage({super.key});

  List<String> nameArr = [
    I18nContent.welcomeTo,
    I18nContent.becomeSupplier,
    I18nContent.becomeEnterpriseBuyer,
    I18nContent.becomeindIvidualBuyer,
  ];

  List<String> introductionArr = [
    I18nContent.introduction,
    I18nContent.introduction1,
    I18nContent.introduction2,
    I18nContent.introduction3,
  ];
  @override
  Widget build(BuildContext context) {
    final baseColor = Theme.of(context);

    // TODO: implement build
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(0),
        children: [
          Container(
            margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
            height: 35,
            width: Get.width,
            color: Colors.white,
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () {
                // Get.to(const SelectLanguagePage());
                Get.to(SelectRegionPage(type: 0,));
              },
              icon: Image.asset('images/ic_language.png'),
            ),
          ),
          Container(
            margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
            width: Get.width,
            // color: AppColor.themeColor,
            height: 480 ,
            child: Swiper(itemCount: nameArr.length,
              autoplay: true,
              itemBuilder: (context,index){
              return Column(
                children: [
                  Center(child: Image.asset(
                    'images/banner_${index+1}.jpeg',width: 280,height: 280,),),
                  Center(
                    child: RichText(
                        text: TextSpan(children: [
                          TextSpan(
                              text: nameArr[index].tr,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall!
                                  .copyWith(color: Colors.black)),
                          // TextSpan(
                          //     text: 'FoodBuyer',
                          //     style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                          //         color: kDTCloud700
                          //     )),

                        ])),
                  ),
                  Container(
                    margin: const EdgeInsets.only(left: 55, right: 55, top: 25),
                    child: Text(
                      introductionArr[index].tr,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge!
                          .copyWith(color: kDTCloudGray),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            },
              pagination: ZhiHuSwiperPagination(),
            ),
          ),
          const SizedBox(
            height: 35,
          ),

          const SizedBox(
            height: 35,
          ),
          Container(
            padding: const EdgeInsets.only(left: 15, right: 15),
            child: MaterialButton(
              onPressed: () {
                Get.to(const LoginInPage());
              },
              color: AppColor.themeColor,
              height: 55,
              minWidth: Get.width,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(25)),
              ),
              child: Text(
                I18nContent.loginLabel.tr,
                style: baseColor.textTheme.titleLarge!
                    .copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Container(
            padding: const EdgeInsets.only(left: 15, right: 15),
            child: MaterialButton(
              onPressed: () {

                Get.to( SelectRegionPage());
              },
              color: kDTCloud50,
              minWidth: Get.width,
              height: 55,
              shape: const RoundedRectangleBorder(
                //边框颜色
                side: BorderSide(
                  color: kDTCloud500,
                  width: 1,
                ),
                borderRadius: BorderRadius.all(Radius.circular(25)),
              ),
              child: Text(
                I18nContent.createNewAccLabel.tr,
                style: baseColor.textTheme.titleLarge,
              ),
            ),
          ),
          const SizedBox(
            height: kBottomNavigationBarHeight,
          ),
        ],
      ),
    );
  }
}
