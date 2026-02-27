import 'package:flutter/material.dart';
import 'dart:async';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:get/get.dart';
import '../../utils/persisten_storage.dart';
import '../bottom_nav_moudules/bottom_tab_controller.dart';

class FinferprintLoginPage extends StatefulWidget {
  const FinferprintLoginPage({super.key});

  @override
  State<FinferprintLoginPage> createState() => _FinferprintLoginPageState();
}

class _FinferprintLoginPageState extends State<FinferprintLoginPage> {

  final LocalAuthentication auth = LocalAuthentication();
  _SupportState _supportState = _SupportState.unknown;
  bool? _canCheckBiometrics;
  List<BiometricType>? _availableBiometrics;
  String _authorized = 'Not Authorized';
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    auth.isDeviceSupported().then(
          (bool isSupported) => setState(() => _supportState = isSupported
          ? _SupportState.supported
          : _SupportState.unsupported),
    );

    initData();
  }

  String? emailText;

  initData()async{

    emailText = await PersistentStorage().getStorage('account');


    _authenticateWithBiometrics();

    setState(() {

    });

  }

  Future<void> _checkBiometrics() async {
    late bool canCheckBiometrics;
    try {
      canCheckBiometrics = await auth.canCheckBiometrics;
    } on PlatformException catch (e) {
      canCheckBiometrics = false;
      print(e);
    }
    if (!mounted) {
      return;
    }

    setState(() {
      _canCheckBiometrics = canCheckBiometrics;
    });
  }

  Future<void> _getAvailableBiometrics() async {
    late List<BiometricType> availableBiometrics;
    try {
      availableBiometrics = await auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      availableBiometrics = <BiometricType>[];
      print(e);
    }
    if (!mounted) {
      return;
    }

    setState(() {
      _availableBiometrics = availableBiometrics;
    });
  }

  Future<void> _authenticate() async {
    bool authenticated = false;
    try {
      setState(() {
        _isAuthenticating = true;
        _authorized = 'Authenticating';
      });
      authenticated = await auth.authenticate(
        localizedReason: 'Let OS determine authentication method',
        options: const AuthenticationOptions(
          stickyAuth: true,
        ),
      );
      setState(() {
        _isAuthenticating = false;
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

    setState(
            () => _authorized = authenticated ? 'Authorized' : 'Not Authorized');
  }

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
            // biometricOnly: true,
            // useErrorDialogs: false

            useErrorDialogs: true,
            stickyAuth: true,
            biometricOnly: true, // 仅使用生物识别（如指纹）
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

        // Get.back();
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

  Future<void> _cancelAuthentication() async {
    await auth.stopAuthentication();
    setState(() => _isAuthenticating = false);
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text(''),
        ),
        body: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          // crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(height: 0,),
           Column(
             children: [
               Center(
                   child: Text('歡迎回來',style: TextStyle(fontSize: 45),)
               ),
               SizedBox(height: 15,),
               Center(
                 child: Text('${emailText}',style: TextStyle(fontSize: 21),),
               ),
               SizedBox(height: 15,),
               
               TextButton(onPressed: (){
                 _authenticateWithBiometrics();
               }, child: Text('點擊繼續登錄')),
             ],
           ),
            Text(''),
            TextButton(onPressed: ()async{

              await PersistentStorage().removeStorage('userToken');

              Get.back(result: 'refresh');
            },
                child: Text('切換賬號')),
            // Text('data'),
          ],
        )
    );
  }

}

enum _SupportState {
  unknown,
  supported,
  unsupported,
}