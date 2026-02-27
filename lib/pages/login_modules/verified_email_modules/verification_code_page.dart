import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_verification_code/flutter_verification_code.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/pages/login_modules/register_modules/register_complete_page.dart';
import 'package:get/get.dart';
import '../../../lang/message.dart';
import '../../../services/address.dart';
import '../../../services/dio_manager.dart';

class VerificationCodePage extends StatefulWidget {

  String email;

  VerificationCodePage(this.email,{Key? key}) : super(key: key);

  @override
  State<VerificationCodePage> createState() => _VerificationCodePageState();
}

class _VerificationCodePageState extends State<VerificationCodePage> {




  /// 发送验证码
  requestDataWithSendEmail()async{
    var param = {
      'email':widget.email,
    };

    var json = await DioManager().kkRequest(Address.emailVerifiedSend,
        bodyParams: param);
    if(json['code'] == 200){
      BotToast.showText(text: I18nContent.sentSuccessfully.tr);
    }else{
      BotToast.showText(text: json['message']);
    }
  }

  /// 验证
  var _code = '';
  requestDataWithVerifiedEmail(var code)async{
    var params = {
      'email':widget.email,
      'code':code,
    };
    var json = await DioManager().kkRequest(Address.userEmailVerified,
        bodyParams: params);
    BotToast.showText(text: json['message']);
    if(json['code'] == 200){
      Get.to(RegisterCompletePage(widget.email));
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestDataWithSendEmail();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(''),
      ),
      body: Column(
        children: [
           Center(
              child: Text(
            I18nContent.verificationEmail.tr,
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.w700, fontSize: 21),
          )),
          Padding(
            padding: const EdgeInsets.only(left: 55, right: 55, top: 15),
            child: Center(
              child: Text(
                'Please enter the 4 digit veri'
                'fication code that is sent to your Email',
                style: TextStyle(fontSize: 17, color: AppColor.smallTextColor),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          SizedBox(
            height: 55,
          ),
          VerificationCode(
            autofocus: true,
            textStyle: TextStyle(
                fontSize: 20.0,
                color: AppColor.themeColor,
                fontWeight: FontWeight.w600),
            keyboardType: TextInputType.number,
            underlineColor: Colors.transparent,
            //
            fillColor: Colors.grey.shade200,
            underlineUnfocusedColor: Colors.transparent,
            fullBorder: true,
            itemSize: 70,
            padding: EdgeInsets.all(20),
            // If this is null it will use primaryColor: Colors.red from Theme
            length: 4,
            cursorColor: Colors.blue,
            // If this is null it will default to the ambient
            onCompleted: (String value) {
              requestDataWithVerifiedEmail(value);

              setState(() {
                _code = value;
              });
            },
            onEditing: (bool value) {
              setState(() {
                // _onEditing = value;
              });

              // if (!_onEditing) FocusScope.of(context).unfocus();
            },
          ),
          SizedBox(
            height: 55,
          ),
          Container(
            padding: const EdgeInsets.only(left: 40, right: 40),
            child: MaterialButton(
              onPressed: () {
                requestDataWithVerifiedEmail(_code);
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
                I18nContent.done.tr,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
          TextButton(
              onPressed: () {
                requestDataWithSendEmail();
              },
              child: Text(
                I18nContent.resendLabel.tr,
                style: TextStyle(fontSize: 15, color: AppColor.themeColor),
              ))
        ],
      ),
    );
  }
}
