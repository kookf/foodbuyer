import 'package:bot_toast/bot_toast.dart';
import 'package:event_bus/event_bus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/chat_modules/chat_list_page.dart';
import 'package:food_buyer/pages/chat_modules/components/forward_page.dart';
import 'package:food_buyer/pages/chat_modules/components/long_menu_item.dart';
import 'package:food_buyer/pages/chat_modules/create_notepad_page.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/event_utils.dart';
import '../../mine_modules/plan_method_modules/plan_method_page.dart';
import '../models/ChatMessage.dart';
import 'constants.dart';
import 'package:get/get.dart';

import 'drop_menu_route.dart';

class TextMessage extends StatelessWidget {
  const TextMessage({
    Key? key,
    required this.message,
    this.hintChat,
  }) : super(key: key);
  final ChatMessage message;
  final int? hintChat;

  requestDataWithAddNotPad() async {
    var params = {'from_user_id': message.userId, 'msg_id': message.msgId};
    var json =
        await DioManager().kkRequest(Address.notePadAdd, bodyParams: params);
    if (json['code'] == 200) {
      BotToast.showText(text: '添加成功');
    } else {
      BotToast.showText(text: json['message']);
    }
  }
  /// 舉報
  requestDataWithReport()async{
    var params = {'from_user_id': message.userId, 'msg_id': message.msgId};
    var json =
    await DioManager().kkRequest(Address.chatReport, bodyParams: params);
    if (json['code'] == 200) {
      BotToast.showText(text: '舉報成功,隨後我們將會處理');
    } else {
      BotToast.showText(text: json['message']);
    }
  }

  @override
  Widget build(BuildContext context) {

    print('text === ${message.room_key}');
    return GestureDetector(
        onLongPressStart: (olpdt) async {
          print(' olpdt.globalPosition.dx, ==${olpdt.globalPosition.dx}');
          print(' olpdt.globalPosition.dy, ==${olpdt.globalPosition.dy}');
          print(' Get.height, ==${Get.height}');

          print('${message.text.split(',')}');

          var itemView = LongMenuItem(
            addToNotepadVoid: () {
              Get.to(CreateNotePadPage(message: message,));
              return;
              requestDataWithAddNotPad();
            },
            reportVoid: (){
              requestDataWithReport();
            },
            // forwardVoid: (){
            //   Get.to(ForwardPage(message));
            // },
            copyVoid: (){
              Clipboard.setData(ClipboardData(text: message.text.replaceAll('reply', '')));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(I18nContent.textCopiedToClipboard.tr),
                ),
              );
            },
            replyVoid: (){
              print('text reply');

              Map params = {
                'type':'replyMessage',
                'message':'${message.nick_name}:${message.text}',
              };

              EventBusUtil.fire(params);
              // EventBus().fire('textReply');
            },
          );
          if (olpdt.globalPosition.dy + 280 >= Get.height) {
            Navigator.push(
                context,
                DropDownMenuRoute(
                    position: Rect.fromCenter(
                        center: Offset(olpdt.globalPosition.dx,
                            olpdt.globalPosition.dy - 280),
                        width: 0,
                        height: 10), //弹窗位置信息
                    menuWidth: 250, //弹窗宽度
                    menuHeight: 280, //弹窗高度
                    offset: 100, //偏移量
                    itemView: itemView //这里的PopSubjectWidget就是弹窗布局
                    ));
          } else {
            Navigator.push(
                context,
                DropDownMenuRoute(
                    position: Rect.fromCenter(
                        center: olpdt.globalPosition,
                        width: 0,
                        height: 10), //弹窗位置信息
                    menuWidth: 250, //弹窗宽度
                    menuHeight: 280, //弹窗高度
                    offset: 100, //偏移量
                    itemView: itemView //这里的PopSubjectWidget就是弹窗布局
                    ));
          }
          // Get.dialog(LongMenuItem());
        },
        child: Column(
          children: [
            message.isSender == true
                ? Container()
                : Container(
                    width: Get.width / 2 - 5,
                    // color: Colors.red,
                    child: Text(
                      '${message.nick_name}',
                      style: TextStyle(
                          fontSize: 11, color: AppColor.smallTextColor),
                    ),
                  ),

            SizedBox(
              height: 5,
            ),

            Container(
              width: 200,
              margin: EdgeInsets.only(bottom: 5),
              padding: const EdgeInsets.symmetric(
                  horizontal: kDefaultPadding * 0.75,
                  vertical: kDefaultPadding / 2),
              decoration: BoxDecoration(
                  color: AppColor.themeColor
                      .withOpacity(message.isSender ? 1 : 0.08),
                  borderRadius: BorderRadius.circular(5)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                GestureDetector(
                  onTap: (){
                    print('object');
                    Get.to(PlanMethodPage());
                  },
                  child: Text(hintChat==1&&message.isSender==false?I18nContent.upgradePlan.tr:
                   message.text,
                    style: TextStyle(
                        color: message.isSender
                            ? Colors.white
                            :hintChat==1&&message.isSender==false?kDTCloud700:
                        Theme.of(context).textTheme.bodyMedium?.color),
                  ),
                ),

                  Container(
                    // color: Colors.red,
                    padding: EdgeInsets.only(top: 5),
                    alignment: message.isSender
                        ? Alignment.centerRight
                        : Alignment.centerRight,
                    width: 200,
                    // color: Colors.red,
                    child: Text(
                      message.time,
                      style: TextStyle(
                          color: message.isSender ? Colors.white : Colors.grey,
                          fontSize: 11),
                    ),
                  ),

                ],
              ),
            ),

          ],
        )
    );
  }
}
