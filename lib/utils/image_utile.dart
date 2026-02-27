import 'dart:async';
import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';
class ImageUtile{

  ///value: 文本内容；fontSize : 文字的大小；fontWeight：文字权重；maxWidth：文本框的最大宽度；maxLines：文本支持最大多少行 ；locale：当前手机语言；textScaleFactor：手机系统可以设置字体大小（默认1.0）
   double calculateTextHeight(
      String value, fontSize, FontWeight fontWeight, double maxWidth, int maxLines) {
    value = filterText(value);
    TextPainter painter = TextPainter(
      ///AUTO：华为手机如果不指定locale的时候，该方法算出来的文字高度是比系统计算偏小的。
        locale: WidgetsBinding.instance!.window.locale,
        maxLines: maxLines,
        textDirection: TextDirection.ltr,
        textScaleFactor: 1.0, //字体缩放大小
        text: TextSpan(
        text: value,
        style: TextStyle(
          fontWeight: fontWeight,
          fontSize: fontSize,
        )));
    painter.layout(maxWidth: maxWidth);
    ///文字的宽度:painter.width
    return painter.height;
  }

  static String filterText(String text) {
    String tag = '<br>';
    while (text.contains('<br>')) {
      // flutter 算高度,单个\n算不准,必须加两个
      text = text.replaceAll(tag, '\n\n');
    }
    return text;
  }

  Future<ImageInfo> getImageInfo(String imageUrl) async {
    var completer = new Completer<ImageInfo>();
    if (imageUrl.startsWith('http')) {
      // For web and mobile platforms
      var httpClient = new HttpClient();
      try {
        var request = await httpClient.getUrl(Uri.parse(imageUrl));
        var response = await request.close();
        var bytes = await consolidateHttpClientResponseBytes(response);
        var image = Image.memory(bytes);
        image.image
            .resolve(new ImageConfiguration())
            .addListener(ImageStreamListener((imageInfo, _) {
          completer.complete(imageInfo);
        }));
      } catch (error) {
        completer.completeError(error);
      }
    } else {
      // For desktop platforms
      var file = new File(imageUrl);
      var bytes = await file.readAsBytes();
      var image = Image.memory(bytes);
      image.image
          .resolve(new ImageConfiguration())
          .addListener(ImageStreamListener((imageInfo, _) {
        completer.complete(imageInfo);
      }));
    }
    return completer.future;
  }


}