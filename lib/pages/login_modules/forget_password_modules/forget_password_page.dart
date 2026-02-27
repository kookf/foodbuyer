import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
import '../../../lang/message.dart';
import '../register_modules/countdown_button.dart';
import '../verified_email_modules/verification_code_page.dart';

class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({Key? key}) : super(key: key);

  @override
  State<ForgetPasswordPage> createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {



  /// 驗證
  requestDataWithForgetSet()async{
    var params = {
      'email':emailController.text,
      'code':codeController.text,
      'password_new':passwordController.text,
      'password_confirmation':enterPasswordController.text,
    };
    var json = await DioManager().kkRequest(Address.forgetPasswordSet,bodyParams: params);
    if(json['code'] == 200){
      BotToast.showText(text: json['message']);
      Get.back();
    }else{
      BotToast.showText(text: json['message']);

    }
  }

  TextEditingController emailController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController enterPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          SizedBox(height: 15,),
          Center(
            child: Text(I18nContent.forgetPassword.tr,style: Theme.of(context).textTheme.headlineSmall,),
          ),
          // Padding(
          //   padding: const EdgeInsets.all(19.0),
          //   child: Center(
          //     child: Text('''Please enter your registered email address to receive the new password
          //     ''',textAlign: TextAlign.center,style: Theme.of(context).textTheme.titleSmall!.copyWith(
          //       color: kDTCloudGray
          //     ),),
          //   ),
          // ),
          Container(
            padding: EdgeInsets.only(left: 25, top: 5),
            child: Text(
              I18nContent.emailAddressLabel.tr,
              style: Theme.of(context).textTheme.headlineSmall!
                  .copyWith(color: Colors.black),
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Center(
            child: Container(
              margin: EdgeInsets.only(left: 25, right: 25),
              height: 55,
              child: TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                    labelText: I18nContent.pleaseEnterYourEmail.tr,
                    labelStyle: TextStyle(fontSize: 14,)
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 15,
          ),
          Row(
            children: [
              Center(
                child: Container(
                  padding: EdgeInsets.only(left: 25,right: 25),
                  height: 55,
                  width: Get.width - 130,
                  //边框设置
                  decoration: BoxDecoration(
                    color: Colors.white,
                    //设置四周圆角 角度
                  ),
                  child: TextField(
                    controller: codeController,
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(4) //限制长度
                    ],
                    decoration: InputDecoration(

                        labelText: I18nContent.pleaseEnterVerificationCode.tr),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 25),
                child: CountDownButton(emailController),
              )
            ],
          ),

          const SizedBox(
            height: 15,
          ),
          Center(
            child: Container(
              height: 55,
              width: Get.width - 50,
              //边框设置
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: TextField(
                controller: passwordController,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(22) //限制长度
                ],
                obscureText: true,
                decoration:  InputDecoration(
                    labelText: I18nContent.pleaseEnterNewPassword.tr),
              ),
            ),
          ),

          const SizedBox(
            height: 15,
          ),
          Center(
            child: Container(
              height: 55,
              width: Get.width - 50,
              //边框设置
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: TextField(
                controller: enterPasswordController,
                inputFormatters: <TextInputFormatter>[
                  LengthLimitingTextInputFormatter(22) //限制长度
                ],
                obscureText: true,
                decoration:  InputDecoration(
                    labelText: I18nContent.pleaseEnterNewPasswordAgain.tr),
              ),
            ),
          ),

          SizedBox(height: 50,),
          Container(
            height: 55,
            child: Center(
              child: MaterialButton(
                onPressed: () {
                  // if(emailController.text.isEmpty||codeController.text.isEmpty){
                  //   BotToast.showText(text: '');
                  //   return;
                  // }
                  //
                  // requestDataWithVerifiedEmail();
                  if(!GetUtils.isEmail(emailController.text)){
                    BotToast.showText(text: '請輸入正確的郵箱地址');
                    return;
                  }
                  requestDataWithForgetSet();
                  // Get.to(VerificationCodePage(emailController.text));
                },
                color: kDTCloud700,
                minWidth: Get.width - 40,
                height: 45,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(22))),
                child: Text(
                  I18nContent.enterLabel.tr,
                  style: TextStyle(
                    color: Colors.white,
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
