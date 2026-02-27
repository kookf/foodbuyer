
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
class SettingFingerprintLogin extends StatefulWidget {
  const SettingFingerprintLogin({super.key});

  @override
  State<SettingFingerprintLogin> createState() => _SettingFingerprintLoginState();
}

enum _SupportState {
  unknown,
  supported,
  unsupported,
}

class _SettingFingerprintLoginState extends State<SettingFingerprintLogin> {

  final LocalAuthentication auth = LocalAuthentication();

  bool isOpen = false;
  _SupportState _supportState = _SupportState.unknown;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    initData();
    auth.isDeviceSupported().then(
          (bool isSupported) => setState(() => _supportState = isSupported
          ? _SupportState.supported
          : _SupportState.unsupported),
    );
    // auth.isDeviceSupported().then((value) {
    //
    //   print('是否支持指纹登录${value}');
    // });
  }

  initData()async{
    print('userToken = ${await PersistentStorage().getStorage('userToken')}');
    print('userToken = ${await PersistentStorage().hasKey('userToken')}');
    if(await PersistentStorage().hasKey('userToken') == true){
      if(await PersistentStorage().getStorage('userToken') == null){
        isOpen = false;
      }else{
        isOpen = true;
      }
    }else{
      isOpen = false;
    }
    print(isOpen);
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.settingFingerPrintLogin.tr),
      ),
      body: ListView(
        children: [
          ListTile(
            title: Text(I18nContent.isOpenFingerPrint.tr),
            trailing: Switch(
              activeColor: Colors.blueAccent,
              value: isOpen,
              onChanged: (bool value)async {

                print(_supportState);

                if(_supportState == _SupportState.unsupported||_supportState == _SupportState.unknown){
                  BotToast.showText(text: '設備不支持');
                  return;
                }

                isOpen =! isOpen;
                setState(() {

                });

                print(isOpen);

                if(isOpen == true){
                  await PersistentStorage().setStorage('userToken',  await PersistentStorage().getStorage('token'));
                  print( await PersistentStorage().getStorage('token'));
                }else{
                  await PersistentStorage().removeStorage('userToken');
                }

              },

            ),
          ),
        ],
      ),
    );

  }
}
