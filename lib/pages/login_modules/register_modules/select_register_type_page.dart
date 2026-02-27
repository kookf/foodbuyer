import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/login_modules/register_modules/sign_up_enterprise_buyer_page.dart';
import 'package:food_buyer/pages/login_modules/register_modules/sign_up_individual_buyer_page.dart';
import 'package:food_buyer/pages/login_modules/register_modules/sign_up_supplier_page.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import '../../../common/style.dart';
import 'package:get/get.dart';

import '../cate_modules/cate_company_page.dart';
import '../cate_modules/cate_page.dart';

class SelectRegisterTypePage extends StatefulWidget {
  const SelectRegisterTypePage({Key? key}) : super(key: key);

  @override
  State<SelectRegisterTypePage> createState() => _SelectRegisterTypePageState();
}

class _SelectRegisterTypePageState extends State<SelectRegisterTypePage> {
  @override
  Widget build(BuildContext context) {
    ThemeData baseColor = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.selectAccountLabel.tr),
      ),
      body: ListView(
        children: [
          // Center(
          //   child: Text(
          //     I18nContent.selectAccountLabel.tr,
          //     style: baseColor.textTheme.headlineSmall!
          //         .copyWith(color: Colors.black),
          //   ),
          // ),
          // const SizedBox(
          //   height: 15,
          // ),
          // Padding(
          //   padding: const EdgeInsets.only(left: 20, right: 20),
          //   child: Center(
          //     child: Text(
          //       'Please select an account ty'
          //       'pe that is most suited to your business needs',
          //       style: baseColor.textTheme.titleLarge!
          //           .copyWith(color: kDTCloudGray),
          //       textAlign: TextAlign.center,
          //     ),
          //   ),
          // ),
          const SizedBox(
            height: 55,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 25, right: 0),
            child: Text(
              I18nContent.individualBuyer.tr,
              style: baseColor.textTheme.headlineSmall!
                  .copyWith(color: Colors.black),
            ),
          ),
          SizedBox(height: 15,),
          GestureDetector(
              onTap: () {
                Get.to(CatePage(0));

                // Get.to(SignUpIndividualBuyerPage());
              },
              child: Container(
                padding: EdgeInsets.only(left: 35,top:0,right: 35),
                height: 100,
                decoration: const BoxDecoration(
                image: DecorationImage(image: AssetImage('images/register_bg1.png'),fit: BoxFit.cover),),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(I18nContent.individualBuyer.tr,style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: kDTCloud700,fontSize: 19,fontWeight: FontWeight.w600
                    ),),
                    Container(
                      alignment: Alignment.center,
                      width: 90,
                      height: 35,
                      decoration: BoxDecoration(
                        color: kDTCloud700,
                        borderRadius: BorderRadius.all(Radius.circular(20))
                      ),
                      child: Text(I18nContent.select.tr,style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Colors.white
                      ),),
                    ),
                  ],
                ),
              ),
          ),
          SizedBox(height: 15,),

          Padding(
            padding: const EdgeInsets.only(left: 25, right: 0),
            child: Text(
              I18nContent.executive.tr,
              style: baseColor.textTheme.headlineSmall!
                  .copyWith(color: Colors.black),
            ),
          ),
          SizedBox(height: 15,),
          GestureDetector(
            onTap: () {
              Get.to(CateCompanyPage(0));
              // Get.to(SignUpEnterPriseBuyerPage());
            },
            child:  Container(
              padding: EdgeInsets.only(left: 35,top:0,right: 35),
              height: 100,
              decoration: const BoxDecoration(
                image: DecorationImage(image: AssetImage('images/register_bg2.png'),fit: BoxFit.cover),),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(I18nContent.enterPriseBuyerLabel.tr,style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: HexColor('#0BC56B'),fontSize: 19,fontWeight: FontWeight.w600
                  ),),
                  Container(
                    alignment: Alignment.center,
                    width: 90,
                    height: 35,
                    decoration: BoxDecoration(
                        color: HexColor('#0BC56B'),
                        borderRadius: BorderRadius.all(Radius.circular(20))
                    ),
                    child: Text(I18nContent.select.tr,style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Colors.white
                    ),),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 15,),
          
          GestureDetector(
            onTap: () {
              // BotToast.showText(text: '暂不开放注册');
              // return;
              Get.to(CatePage(1));

            },
            child: Container(
              padding: EdgeInsets.only(left: 35,top:0,right: 35),
              height: 100,
              decoration: const BoxDecoration(
                image: DecorationImage(image: AssetImage('images/register_bg3.png'),fit: BoxFit.cover),),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(I18nContent.supplier.tr,style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: HexColor('#6C30EB'),fontSize: 19,fontWeight: FontWeight.w600
                  ),),
                  Container(
                    alignment: Alignment.center,
                    width: 90,
                    height: 35,
                    decoration: BoxDecoration(
                        color: HexColor('#6C30EB'),
                        borderRadius: BorderRadius.all(Radius.circular(20))
                    ),
                    child: Text(I18nContent.select.tr,style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Colors.white
                    ),),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
