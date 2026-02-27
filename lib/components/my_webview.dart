import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/foodbuyer_colors.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/order_detail_page.dart';
import 'package:food_buyer/services/address.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get/get.dart';

import '../utils/event_utils.dart';
import '../utils/hexcolor.dart';
import '../utils/websocket_kk.dart';

class MyWebView extends StatefulWidget {
  var title;
  var urlStr;
  var orderNo;
  var roomKey;

  MyWebView(this.title, this.urlStr, {this.orderNo, this.roomKey});
  // MyWebView(this.title,this.urlStr, {Key? key}) : super(key: key)

  _MyWebViewState createState() => _MyWebViewState();
}

class _MyWebViewState extends State<MyWebView> {
  double lineProgress = 0.0;
  final Completer<WebViewController> _controller =
      Completer<WebViewController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: PreferredSize(
      //   preferredSize: Size(Get.width, kToolbarHeight),
      //   child: AppBar(
      //     backgroundColor: Colors.white,
      //     title: Text(widget.title),
      //     leading: IconButton(
      //       onPressed: () async{
      //         Get.back();
      //       },
      //       icon: Image.asset(
      //         'images/leftarr.png',
      //         color: Colors.black87,
      //         width: 15,
      //         height: 15,
      //       ),
      //     ),
      //     bottom: PreferredSize(
      //       child: _progressBar(lineProgress,context),
      //       preferredSize: Size.fromHeight(3.0),
      //     ),
      //   ),
      // ),
      appBar: AppBar(
        bottom: PreferredSize(
          child: _progressBar(lineProgress, context),
          preferredSize: Size.fromHeight(3.0),
        ),
      ),
      body: Builder(builder: (BuildContext context) {
        return WebView(
          initialUrl: widget.urlStr,
          javascriptMode: JavascriptMode.unrestricted,
          onWebViewCreated: (WebViewController webViewController) {
            _controller.complete(webViewController);
          },
          onProgress: (int progress) {
            print("WebView is loading (progress : $progress)");
            setState(() {
              lineProgress = progress.toDouble() / 100;
            });
          },
          javascriptChannels: <JavascriptChannel>{
            // _toasterJavascriptChannel(context),
          },
          navigationDelegate: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              print('blocking navigation to $request}');
              return NavigationDecision.prevent;
            }

            print('url3333 =========${request.url}');

            if (request.url.startsWith("https://wx.tenpay.com")) {
              // _controller.loadUrl(request.url,
              //     headers: {"Referer": 'H5 Referer'});
              return NavigationDecision.prevent;
            }
            if (request.url.startsWith("weixin://wap/pay")) {
              launch(request.url);
              return NavigationDecision.prevent;
            }
            if (request.url.contains("alipayhk") ||
                request.url.startsWith("alipay://") ||
                request.url.startsWith("hsbcpaymepay") ||
                request.url.startsWith("zabank") ||
                request.url.startsWith("market") ||
                request.url.startsWith("haserbapp") ||
                request.url.startsWith("bochkxbk") ||
                request.url.startsWith('intent')) {
              launch(request.url);
              print('url2222 =========${request.url}');
              return NavigationDecision.prevent;
            }

            // launch(request.url);

            print('allowing navigation to $request');
            return NavigationDecision.navigate;
          },
          onPageStarted: (String url) {
            print('Page started loading: $url');
          },
          onPageFinished: (String url) {
            print('Page finished loading: $url');
            if (url == '${Address.host1}wonder/redirect') {
              Get.back();
              Get.back();
              Get.back();

              /// 支付成功了
              // var params = {
              //   'room_key': widget.roomKey,
              //   'msg': 'order_payment_ok',
              //   'type': 6,
              //   'file_name':'${widget.orderNo}'
              // };
              // var json = jsonEncode(params);
              // print(json);
              // EventBusUtil.fire('');
              // WebSocketUtility().sendMessage(json);
              Get.to(OrderDetailPage(widget.orderNo));
            }
          },
          onWebResourceError: (WebResourceError error) {
            print('error ===== ${error}');
          },
          gestureNavigationEnabled: true,
        );
      }),
    );
  }

  _progressBar(double progress, BuildContext context) {
    return LinearProgressIndicator(
      minHeight: 1.5,
      backgroundColor: Colors.white70.withOpacity(0),
      value: progress == 1.0 ? 0 : progress,
      valueColor: AlwaysStoppedAnimation<Color>(kDTCloud500),
    );
  }
}
