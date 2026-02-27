import 'dart:convert';
import 'package:bot_toast/bot_toast.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/pages/login_modules/login_in_page.dart';
import 'package:food_buyer/pages/login_modules/login_page.dart';
import 'package:food_buyer/utils/printer.dart';
import '../pages/bottom_nav_moudules/guide_page.dart';
import '../pages/mine_modules/plan_method_modules/plan_method_page.dart';
import '../utils/persisten_storage.dart';
import '../utils/websocket_kk.dart';
import 'address.dart';
import 'package:get/get.dart';
export 'package:food_buyer/common/foodbuyer_colors.dart';
export 'address.dart';
class DioManager {

  static final DioManager _instance = DioManager._internal();

  factory DioManager() => _instance;

  DioManager._internal() {
    init();
  }

  late Dio dio;

  late BaseOptions baseOptions;

  init() {
    baseOptions = BaseOptions(
      baseUrl: Address.homeHost,
      connectTimeout: 3000,
    );
    dio = Dio(baseOptions);
  }

  Future kkRequest(
    String url, {
    bool isShowLoad = true,
    String method = 'post',
    Map<String, dynamic>? params,
    var bodyParams,
    String contentType = Headers.formUrlEncodedContentType,
    Map<String, dynamic>? header,
  }) async {
    if (await PersistentStorage().hasKey('urlStr')) {
      baseOptions.baseUrl = await PersistentStorage().getStorage('urlStr');
      print('baseOptions.baseUrl == ${baseOptions.baseUrl}');
    }
    if (isShowLoad == true) {
      BotToast.showCustomLoading(
          clickClose: true,
          toastBuilder: (void Function() cancelFunc) {
            return const CupertinoActivityIndicator();
          },
          backgroundColor: Colors.transparent);
    }

    Map<String, dynamic> baseHeader = {
      'Authorization':
          'Bearer ${await PersistentStorage().getStorage('token')}',
    };

    print('baseHeader ================ $baseHeader');
    Options options =
        Options(method: method, contentType: contentType, headers: baseHeader);

    print(
        '请求地址 ==== ${baseOptions.baseUrl}$url 请求参数===== $params 请求body =====$bodyParams');

    try {
      var json = await dio.request(url,
          options: options, queryParameters: params, data: bodyParams);

      var s = jsonEncode(json.data);
      // print('请求结果===== result.data ======= ${s}');
      LogUtil.d('请求结果===== result.data ======= ${s}');
      if (json.data['code'] == 400) {
        BotToast.showText(text: '${json.data['message']}');
        // Get.offNamed(AppRoutes.login);
      }
      if (json.data['code'] == 404) {
        await PersistentStorage().removeStorage('token');
        print('404 === ${await PersistentStorage().removeStorage('token')}');
        WebSocketUtility().autoClose = false;
        WebSocketUtility().closeSocket();
        // BotToast.showText(text: '${json.data['message']}');
        // Get.offNamed(AppRoutes.login);
        BotToast.showText(text: '請重新登錄');
      }
      if(json.data['code'] == 504){
        Get.to(PlanMethodPage());
        BotToast.showText(text: '${json.data['message']}');
      }
      BotToast.closeAllLoading();
      return json.data;
    } on DioError catch (error) {
      print('请求结果mess===== ${error}');

      if (error.response?.statusCode == 302) {
        await PersistentStorage().removeStorage('token');
        print('404 === ${await PersistentStorage().removeStorage('token')}');
        WebSocketUtility().autoClose = false;
        WebSocketUtility().closeSocket();
        BotToast.showText(text: '請登錄');
        Get.to(LoginPage(),);
      } else if (error.response?.statusCode == 413) {
        BotToast.showText(text: '上傳文件超出指定空間，請使用1MB或以下的相片');
      }else if(error.response?.statusCode == 429){
        BotToast.showText(text: '操作太快了，請稍後重試');
      }
      BotToast.closeAllLoading();
    }
  }
}
