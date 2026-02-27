import 'dart:async';
import 'dart:convert';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:food_buyer/common/foodbuyer_theme.dart';
import 'package:food_buyer/pages/bottom_nav_moudules/bottom_tab_controller.dart';
import 'package:food_buyer/pages/chat_modules/chat_list_page.dart';
import 'package:food_buyer/pages/chat_modules/components/body.dart';
import 'package:food_buyer/pages/handwrittent_signature_modules/HandwrittenSignatureWidget.dart';
import 'package:food_buyer/pages/handwrittent_signature_modules/demo2.dart';
import 'package:food_buyer/pages/handwrittent_signature_modules/demo_page.dart';
import 'package:food_buyer/pages/home_modules/home_detail_page.dart';
import 'package:food_buyer/pages/login_modules/cate_modules/cate_company_page.dart';
import 'package:food_buyer/pages/login_modules/login_page.dart';
import 'package:food_buyer/pages/login_modules/select_region_modules/select_region_page.dart';
import 'package:food_buyer/pages/mine_modules/supplier_mine_page.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';
// import 'package:jpush_flutter/jpush_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
// import 'package:uni_links/uni_links.dart';
import 'common/app_theme.dart';
import 'components/voice_widget.dart';
import 'lang/message.dart';
import 'dart:io' show Platform;
import 'package:local_auth/local_auth.dart';
import 'package:responsive_framework/responsive_framework.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  lockDevicePortrait();
  // Firebase.initializeApp();
  /// 先判断是否支持指纹登录
  ///
  setCustomErrorPage();
  // await initUniLinks();

  // await initPlatformStateForStringUniLinks();
  // await Firebase.initializeApp();
  // await FirebaseAnalytics.instance.logEvent(name: "login", parameters: {
  //   'success': true,
  // });

  initData();

  runApp(const MyApp());
}

void lockDevicePortrait() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
}

StreamSubscription? _sub;

// Future<void> initUniLinks() async {
//   // ... check initialLink

//   // Attach a listener to the stream
//   _sub = linkStream.listen((String? link) {
//     print('init link ${link}');
//     schemeJump(link!);
//     // Parse the link and warn the user, if it is not correct
//   }, onError: (err) {
//     print('Error occurred: $err');
//     // Handle exception by warning the user their action did not succeed
//   });
// }

// Future<void> initPlatformStateForStringUniLinks() async {
//   // App未打开的状态在这个地方捕获scheme
//   try {
//     final initialLink = await getInitialLink();

//     print('object===${initialLink}');
//     if (initialLink != null) {
//       //  跳转到指定页面
//       schemeJump(initialLink);
//     }
//   } on PlatformException {
//     // initialLink = 'Failed to get initial link.';
//   } on FormatException {
//     // initialLink = 'Failed to parse the initial link as Uri.';
//   }
// }

void schemeJump(String schemeUrl) {
  print('scheme url ========= ${schemeUrl}');
  final _jumpUri = Uri.parse(schemeUrl.replaceFirst(
    'customscheme://foodbuyer.com',
    'http://path/',
  ));
  print('jupuri === ${_jumpUri}');
  print('jupuriPath === ${_jumpUri.path}');
  switch (_jumpUri.path) {
    case '//detail':
      Get.to(HomeDetailPage(
        id: int.parse(_jumpUri.queryParameters['id']!),
      ));

      // Get.to(HomeDetailPage({
      //   'id': _jumpUri.queryParameters['id'],
      //   'code': _jumpUri.queryParameters['code']
      // }));
      break;
    case '//supplier':
      Get.to(SupplierMinePage(
        userId: int.parse(_jumpUri.queryParameters['id']!),
      ));
      break;
    default:
      break;
  }
}

void setCustomErrorPage() {
  ErrorWidget.builder = (FlutterErrorDetails flutterErrorDetails) {
    return Container(
      color: Colors.white,
      // child: const CupertinoActivityIndicator(),
    );
  };
}

void initData() async {
  final LocalAuthentication auth = LocalAuthentication();

  // auth.isDeviceSupported().then(
  //       (bool isSupported) => setState(() => _supportState = isSupported
  //       ? _SupportState.supported
  //       : _SupportState.unsupported),
  // );

  auth.isDeviceSupported().then((value) {
    print('是否支持指纹登录${value}');
  });

  await PersistentStorage().setStorage('region', 1);

  if (await PersistentStorage().hasKey('language') == true) {
    String type = await PersistentStorage().getStorage('language');

    print('当前语言 ======= ${type}');
    if (type == 'english') {
      var locale = Locale('en', 'US');
      await Get.updateLocale(locale);
    } else if (type == 'chineseT') {
      var locale = Locale('zh', 'Hant');
      await Get.updateLocale(locale);
    } else {
      var locale = Locale('zh', 'CN');
      await Get.updateLocale(locale);
    }
  } else {
    await PersistentStorage().setStorage('language', 'chineseT');
  }
  // requestData();
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  // int badge = 0;
  // JPush jpush = JPush();
  // /// 极光注册
  // connect() async {
  //   // final fcmToken = await FirebaseMessaging.instance.getToken();
  //   // print('===========${fcmToken}');

  //   jpush.applyPushAuthority(
  //       const NotificationSettingsIOS(sound: true, alert: true, badge: true));

  //   jpush.setup(
  //     appKey: "c4210ccd3f31e26e8274dd2d",
  //     channel: "theChannel",
  //     production: true,
  //     debug: true, // 设置是否打印 debug 日志
  //   );
  //   jpush.setUnShowAtTheForeground(unShow: true);
  //   jpush.addEventHandler(
  //     // 接收通知回调方法。
  //     onReceiveNotification: (Map<String, dynamic> message) async {
  //       /// ios 接受到极光推送的方法
  //       debugPrint("flutter onReceiveNotification: $message");
  //       badge++;
  //       jpush.setBadge(badge);
  //       // var json = message['message'];
  //       // Get.snackbar('${json['msg_type']}', '${json['alert']}');
  //       // var localNotification = LocalNotification(
  //       //     id: 234,
  //       //     title: "本地推送",
  //       //     buildId: 1,
  //       //     content: "😁 随便写点内容，时间 ${DateTime.now().toIso8601String()}",
  //       //     fireTime: DateTime.now(), // 立即发送
  //       //     subtitle: "副标题 123456",

  //       //     badge: 1,
  //       //     extra: {"myInfo": "推送信息balabla"} // 携带数据
  //       // );
  //       // jpush.sendLocalNotification(localNotification);
  //     },
  //     // 点击通知回调方法。
  //     onOpenNotification: (Map<String, dynamic> message) async {
  //       /// ios 点击推送的方法
  //       jpush.setBadge(0);
  //       badge = 0;
  //       debugPrint("flutter onOpenNotification: $message");

  //       print('================== ${message['extras']['cn.jpush.android.EXTRA']}');

  //       String str = message['extras']['cn.jpush.android.EXTRA'];
  //       Map map = json.decode(str);

  //       print('==================  ${map['room_key']}');

  //       // Get.to(ChatPage(message['extras']['cn.jpush.android.EXTRA']['room_key'],roomName: '',));

  //       if (Platform.isAndroid) {
  //        if(map['type'] == 1){
  //          Get.to(ChatPage(map['room_key'], target_name: ' '));
  //        }
  //       } else {
  //         if(map['type'] == 1){
  //           Get.to(ChatPage(map['room_key'], target_name: ' '));
  //         }
  //       }
  //     },
  //     // 接收自定义消息回调方法。
  //     onReceiveMessage: (Map<String, dynamic> message) async {
  //       debugPrint("接收自定义消息回调方法 --- flutter onReceiveMessage: $message");
  //     },
  //   );
  //   jpush.setBadge(0);
  //   jpush.getRegistrationID().then((value) async {
  //     debugPrint('getRegistrationID  === $value');
  //     await PersistentStorage().setStorage('registerID', value);
  //     // BotToast.showText(text: 'reg_id ========== ${value}');
  //     // requestDataWithUpDataResgister(value);
  //   });
  //   debugPrint('getRegistrationID=== ${await jpush.getRegistrationID()}');
  // }

  faceidLogin() async {
    // bool canCheckBiometrics = await localAuth.canCheckBiometrics;
  }
  @override
  void initState() {
    // jpush.setBadge(0);

    // TODO: implement initState
    // connect();
    requestPermission();
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _sub!.cancel();
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final botToastBuilder = BotToastInit(); //1.调用BotToastInit

    return Center(
      child: Container(
        width: 480,
        child: GetMaterialApp(
          title: 'FoodBuyer',
          theme: FoodBuyerTheme().buildThemeData(),
          // 1 设置localizationsDelegates
          localizationsDelegates: const [
            GlobalWidgetsLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // 2 设置 supportedLocales 表示支持的国际化语言
          supportedLocales: const [
            Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'), //
            Locale.fromSubtags(
              languageCode: 'zh',
            ), //
            Locale.fromSubtags(languageCode: 'en'),
          ],
          translations: Messages(), // 你的翻译
          locale: Locale('zh', 'Hant'), // 默认指定的语言翻译
          // fallbackLocale: const Locale('zh', 'Hant'), // 添
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            child = MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
                child: child ?? Container());
            child = botToastBuilder(context, child);
            return ResponsiveBreakpoints.builder(child: child, breakpoints: [
              const Breakpoint(start: 0, end: 450, name: MOBILE),
              const Breakpoint(start: 0, end: 450, name: TABLET),
              const Breakpoint(start: 0, end: 450, name: DESKTOP),
            ]);
          },
          navigatorObservers: [BotToastNavigatorObserver()],
          home: LoginPage(),
        ),
      ),
    );
  }

  //监听程序进入前后台的状态改变的方法
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // TODO: implement didChangeAppLifecycleState
    super.didChangeAppLifecycleState(state);
    switch (state) {
      //进入应用时候不会触发该状态 应用程序处于可见状态，并且可以响应用户的输入事件。它相当于 Android 中Activity的onResume
      case AppLifecycleState.resumed:
        // print("应用进入前台======");
        // badge = 0;
        // jpush.setBadge(0);
        break;
      //应用状态处于闲置状态，并且没有用户的输入事件，
      // 注意：这个状态切换到 前后台 会触发，所以流程应该是先冻结窗口，然后停止UI
      case AppLifecycleState.inactive:
        print("应用处于闲置状态，这种状态的应用应该假设他们可能在任何时候暂停 切换到后台会触发======");
        break;
      //当前页面即将退出
      case AppLifecycleState.detached:
        print("当前页面即将退出======");
        break;
      // 应用程序处于不可见状态
      case AppLifecycleState.paused:
        print("应用处于不可见状态 后台======");
        break;
    }
  }

  //申请权限
  requestPermission() async {
    //多个权限申请
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      // Permission.location,
      Permission.storage,
      Permission.mediaLibrary,
      Permission.microphone,
      Permission.notification
    ].request();
    debugPrint('权限状态  ==== $statuses');
  }
}
