import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/login_modules/login_model.dart';
import 'package:food_buyer/pages/login_modules/select_region_modules/select_region_page.dart';
import 'package:food_buyer/pages/login_modules/verified_email_modules/verified_email_page.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import '../bottom_nav_moudules/bottom_tab_controller.dart';
import '../home_modules/home_page.dart';
import 'fingerprint_login_page.dart';
import 'forget_password_modules/forget_password_page.dart';
import 'package:local_auth_android/local_auth_android.dart';

class LoginInPage extends StatefulWidget {
  const LoginInPage({Key? key}) : super(key: key);

  @override
  State<LoginInPage> createState() => _LoginInPageState();
}

class _LoginInPageState extends State<LoginInPage> {

  bool showPs = true;
  bool remember = false;

  TextEditingController emailAddressTextEditingController =
      TextEditingController();
  TextEditingController passWordTextEditingController = TextEditingController();

  requestDataWithLogin() async {
    var params = {
      'email': emailAddressTextEditingController.text,
      'password': passWordTextEditingController.text,
      'reg_id': await PersistentStorage().getStorage('registerID'),
    };
    var json =
        await DioManager().kkRequest(Address.userLogin, bodyParams: params);
    LoginModel loginModel = LoginModel.fromJson(json);
    if(loginModel.code == 503){
      Get.to(VerifiedEmailPage(emailAddressTextEditingController.text));
    }
    if (loginModel.code == 200) {
      await PersistentStorage().setStorage('token', loginModel.data?.token);
      await PersistentStorage().setStorage('type', loginModel.data?.type);
      await PersistentStorage()
          .setStorage('socket_key', loginModel.data?.socketKey);
      await PersistentStorage().setStorage('id', loginModel.data?.id);
      await PersistentStorage().setStorage('supplier_id', loginModel.data?.supplier_id);
      await PersistentStorage().setStorage('phone', loginModel.data?.phone);
      await PersistentStorage().setStorage('avatar', loginModel.data?.avatar);

      Get.offAll(TabPage1());
    } else {
      BotToast.showText(text: loginModel.message!);
    }
  }

  rememberPassword()async{
    await PersistentStorage().setStorage('account', emailAddressTextEditingController.text);
    await PersistentStorage().setStorage('password', '${passWordTextEditingController.text}');
    print('======${await PersistentStorage().getStorage('account')}');
    print('======${await PersistentStorage().getStorage('password')}');

  }
  initRememberPassword()async{
    bool _remember = await PersistentStorage().getStorage('remember');
    print('======${await PersistentStorage().getStorage('account')}');
    print('======${_remember}');
    remember = _remember;
    if(_remember == true){
      emailAddressTextEditingController.text = await PersistentStorage().getStorage('account');
      passWordTextEditingController.text = '${await PersistentStorage().getStorage('password')}';
    }else{
      emailAddressTextEditingController.text = '';
      passWordTextEditingController.text = '';
    }
    setState(() {

    });
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initRememberPassword();
    initData();
  }

  bool isShow = false;

  initData()async{
    if(await PersistentStorage().hasKey('userToken') == true){
      if(await PersistentStorage().getStorage('userToken')==null){
        isShow = false;
      }else{
        isShow = true;
      }
    }else{
      isShow = false;
    }
    print('isShow == ${isShow}');
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {

    final baseColor = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
            child: RichText(
                text: TextSpan(children: [
              TextSpan(
                  text: I18nContent.welcomeTo.tr,
                  style: baseColor.textTheme.headlineSmall!
                      .copyWith(color: Colors.black)),
              // TextSpan(
              //     text: 'FoodBuyer', style: baseColor.textTheme.headlineSmall!.copyWith(
              //   color: kDTCloud700
              // )),
            ])),
          ),
          Container(
              width: 200,
              color: Colors.white,
              margin: const EdgeInsets.only(left: 25, top: 15, right: 55),
              child: Text(
                I18nContent.pleaseYouRegisteredEmailAndPassword.tr,
                style: baseColor.textTheme.titleLarge!
                    .copyWith(color: kDTCloudGray),
              )),
          Container(
            padding: const EdgeInsets.only(left: 25, top: 45),
            child: Text(
              I18nContent.emailAddressLabel.tr,
              style: baseColor.textTheme.headlineSmall!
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
                controller: emailAddressTextEditingController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: I18nContent.pleaseEnterYourEmail.tr,
                  labelStyle: TextStyle(fontSize: 14,)
                ),
              ),
            ),
          ),
          SizedBox(
            height: 25,
          ),
          Container(
            padding: EdgeInsets.only(left: 25, top: 0),
            child: Text(
              I18nContent.passWord.tr,
              style: baseColor.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          Center(
            child: Container(
              margin: EdgeInsets.only(left: 25, right: 25),
              height: 55,
              child: TextFormField(

                obscureText: showPs,
                controller: passWordTextEditingController,
                decoration: InputDecoration(
                  labelText: I18nContent.pleaseEnterYourPassword.tr,
                  labelStyle: TextStyle(fontSize: 14,),
                  suffixIcon: IconButton(
                    icon: Image.asset('images/ic_showps.png',width: 20,height: 20,
                    ),onPressed: (){
                      showPs =! showPs;
                      setState(() {
                        
                      });
                  },)
                ),
              ),
            ),
          ),
          SizedBox(
            height: 55,
          ),
          Container(
            padding: EdgeInsets.only(left: 15, right: 15),
            child: MaterialButton(
              onPressed: () {
                // initRememberPassword();
                rememberPassword();
                requestDataWithLogin();

                // if(emailAddressTextEditingController.text == '123'){
                //   Get.offAll(TabPage());
                // }
              },
              child: Text(
                I18nContent.loginLabel.tr,
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              color: AppColor.themeColor,
              minWidth: Get.width,
              height: 55,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(25)),
              ),
            ),
          ),
          SizedBox(height: 15,),

          /// 判斷是否顯示指紋登錄
          isShow == true? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('images/finger_icon.png',width: 25,height: 25,),
              Center(
                  child: TextButton(
                    onPressed: ()async{
                      // _authenticateWithBiometrics();
                      // 水電費
                      var data = await Get.to(FinferprintLoginPage());
                      if(data == 'refresh'){

                        initData();
                        setState(() {

                        });
                      }
                    },
                    child: Text(I18nContent.fingerprintLogin.tr),
                  )
              ),
            ],
          ):SizedBox(),
          SizedBox(height: 15,),

          GestureDetector(
            onTap: ()async{

              if(remember == true){
                await PersistentStorage().setStorage('remember', false);

              }else{
                await PersistentStorage().setStorage('remember', true);
              }
              remember =! remember;
              setState(() {
                
              });
            },
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  remember==false?Image.asset('images/ic_remeber_check.png',width: 15,height: 15,):
                  Image.asset('images/ic_checked.png',width: 15,height: 15,color: kDTCloud700,),
                  SizedBox(width: 5,),
                  Text(I18nContent.pleaseRememberMyEmail.tr,style: Theme.of(context).textTheme.
                  labelLarge!.copyWith(
                    color: kDTCloudGray
                  ),)
                ],
              ),
            ),
          ),

          Center(
            child: TextButton(onPressed: (){
              Get.to(ForgetPasswordPage());
            }, child: Text(I18nContent.forgetPassword.tr,style: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: kDTCloud700
            ),)),
          )
        ],
      ),
    );
  }
  final LocalAuthentication auth = LocalAuthentication();
  _SupportState _supportState = _SupportState.unknown;
  bool? _canCheckBiometrics;
  List<BiometricType>? _availableBiometrics;
  String _authorized = 'Not Authorized';
  bool _isAuthenticating = false;



  Future<void> _authenticateWithBiometrics() async {
    bool authenticated = false;
    try {
      setState(() {
        _isAuthenticating = true;
        _authorized = 'Authenticating';
      });
      authenticated = await auth.authenticate(
          localizedReason:
          '指紋驗證',
          options: const AuthenticationOptions(
            // stickyAuth: true,
            biometricOnly: true,
            // useErrorDialogs: false
          ),
          authMessages: const <AuthMessages>[
            AndroidAuthMessages(
              signInTitle: '驗證登錄',
              biometricHint:'',
              cancelButton: '取消',
            ),
          ]
      );

      print('authenticated ====  ${authenticated}');
      
      if(authenticated == true){
        await PersistentStorage().setStorage('token', await PersistentStorage().getStorage('userToken'));
        Get.offAll(TabPage1());
      }else{
        
      }
      setState(() {
        _isAuthenticating = false;
        _authorized = 'Authenticating';
      });
    } on PlatformException catch (e) {

      print(e);
      setState(() {
        _isAuthenticating = false;
        _authorized = 'Error - ${e.message}';
      });
      return;
    }
    if (!mounted) {
      return;
    }

    final String message = authenticated ? 'Authorized' : 'Not Authorized';
    setState(() {
      _authorized = message;
    });
  }

}

enum _SupportState {
  unknown,
  supported,
  unsupported,
}
