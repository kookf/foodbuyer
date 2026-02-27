import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/common/colors.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:get/get.dart';

class LongMenuItem extends StatefulWidget {
  VoidCallback? replyVoid;
  // VoidCallback? forwardVoid;
  VoidCallback? copyVoid;
  VoidCallback? sendVoid;
  VoidCallback? reportVoid;
  VoidCallback? addToNotepadVoid;
  VoidCallback? deleteVoid;

  LongMenuItem({this.addToNotepadVoid,
    this.reportVoid,
    // this.forwardVoid,
    this.copyVoid,this.replyVoid,Key? key}) : super(key: key);

  @override
  State<LongMenuItem> createState() => _LongMenuItemState();
}

class _LongMenuItemState extends State<LongMenuItem> {
  List item = [
    // I18nContent.reply.tr,
    // I18nContent.forward.tr,
    I18nContent.copy.tr,
    I18nContent.report.tr,
    I18nContent.addNewNotePad.tr,
    // I18nContent.delete.tr
  ];
  List itemImg = [
    'ic_reply',
    // 'ic_forward',
    'ic_copy',
    'ic_report',
    'ic_add_to_notdpad',
    // 'ic_delete'
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Center(
        child: Container(
          decoration: BoxDecoration(
              color: HexColor('#EDEDED'),
              borderRadius: BorderRadius.all(Radius.circular(8))),
          width: 250,
          height: 140,
          child: ListView.builder(
            padding: EdgeInsets.all(0),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Get.back();
                  if (item[index] == I18nContent.addNewNotePad.tr) {
                    widget.addToNotepadVoid!();
                  }else if(item[index] == I18nContent.report.tr){
                    widget.reportVoid!();
                  }else if(item[index] == I18nContent.forward.tr){
                    // widget.forwardVoid!();
                  }else if(item[index] == I18nContent.copy.tr){
                    widget.copyVoid!();
                  }else if(item[index] == I18nContent.reply.tr){
                    widget.replyVoid!();
                  }

                  print('${item[index]}');
                  print('${I18nContent.reply.tr}');
                  // BotToast.showText(text: item[index]);
                },
                child: Container(
                  color: Colors.transparent,
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item[index],
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: index == 4
                                      ? AppColor.themeColor
                                      : index == 5
                                          ? Colors.red
                                          : Colors.black),
                            ),
                            Image.asset(
                              'images/${itemImg[index]}.png',
                              width: 25,
                              height: 25,
                            ),
                          ],
                        ),
                      ),
                      index + 1 == item.length
                          ? SizedBox()
                          : Container(
                              height: 1,
                              color: AppColor.lineColor,
                            )
                    ],
                  ),
                ),
              );
            },
            itemCount: item.length,
          ),
        ),
      ),
    );
  }
}
