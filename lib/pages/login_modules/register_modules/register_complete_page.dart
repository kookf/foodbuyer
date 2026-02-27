import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/style.dart';
import 'package:get/get.dart';

import '../../../common/colors.dart';
import '../../../lang/message.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/persisten_storage.dart';
import '../../bottom_nav_moudules/bottom_tab_controller.dart';
import '../login_model.dart';
import '../verified_email_modules/verified_email_page.dart';

class RegisterCompletePage extends StatefulWidget {

  String email;
  RegisterCompletePage(this.email,{Key? key}) : super(key: key);

  @override
  State<RegisterCompletePage> createState() => _RegisterCompletePageState();
}

class _RegisterCompletePageState extends State<RegisterCompletePage> {




  /// 註冊成功自動登錄
  requestDataWithLogin() async {
    var params = {
      'email': widget.email,
      'password': await PersistentStorage().getStorage('password'),
      'reg_id': await PersistentStorage().getStorage('registerID'),
    };
    var json =
    await DioManager().kkRequest(Address.userLogin, bodyParams: params);
    LoginModel loginModel = LoginModel.fromJson(json);
    if(loginModel.code == 503){
      Get.to(VerifiedEmailPage(widget.email));
    }
    if (loginModel.code == 200) {
      await PersistentStorage().setStorage('token', loginModel.data?.token);
      await PersistentStorage()
          .setStorage('socket_key', loginModel.data?.socketKey);
      await PersistentStorage().setStorage('id', loginModel.data?.id);
      await PersistentStorage().setStorage('phone', loginModel.data?.phone);

      Get.offAll(TabPage1());
    } else {
      BotToast.showText(text: loginModel.message!);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Center(
            child: Text(
              I18nContent.registrationCompleted.tr,
              style: size21BlackW700,
            ),
          ),
          SizedBox(
            height: 15,
          ),
          Container(
            margin: EdgeInsets.only(left: 35, right: 35),
            child: Center(
              child: Text(
                'Lorem ipsum dolor sit amet consectetur. '
                'Lacus nunc fusce sed aenean nisl est vitae. '
                'Ipsum porttitor elit imperdiet felis iaculis.',
                style: size17SmailW700,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.only(left: 35, right: 35),
            child: Image.asset(
              'images/ic_register_complete_bg.png',
            ),
          ),
          SizedBox(
            height: 15,
          ),
          Container(
            padding: const EdgeInsets.only(left: 40, right: 40),
            child: MaterialButton(
              onPressed: () {
                Get.back();
                Get.back();
                Get.back();
                Get.back();
                requestDataWithLogin();
                // Get.to(VerifiedEmailPage(widget.email));
                // Get.to(RegisterCompletePage());
              },
              color: AppColor.themeColor,
              minWidth: Get.width,
              height: 55,
              shape: RoundedRectangleBorder(
                //边框颜色
                side: BorderSide(
                  color: AppColor.themeColor,
                  width: 1,
                ),
                borderRadius: BorderRadius.all(Radius.circular(25)),
              ),
              child: Text(
                I18nContent.confirm.tr,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
