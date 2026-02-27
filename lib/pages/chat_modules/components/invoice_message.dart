import 'dart:convert';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/create_order_page.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/generate_invouce_page.dart';
import 'package:food_buyer/pages/chat_modules/components/long_menu_item.dart';
import 'package:food_buyer/utils/hexcolor.dart';
import 'package:url_launcher/link.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../common/colors.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/event_utils.dart';
import '../../../utils/persisten_storage.dart';
import '../../../utils/websocket_kk.dart';
import '../../mine_modules/my_invoice_modules/my_invoice_detail_page.dart';
import '../../mine_modules/plan_method_modules/plan_method_page.dart';
import '../create_notepad_page.dart';
import '../models/ChatMessage.dart';
import 'chat_information_modules/order_modules/order_detail_page.dart';
import 'chat_information_modules/order_modules/pay_order_page.dart';
import 'chat_information_modules/order_modules/updata_order_page.dart';
import 'constants.dart';
import 'package:get/get.dart';
import 'drop_menu_route.dart';

class InvoiceMessage extends StatefulWidget {

  const InvoiceMessage({
    Key? key,
    required this.message,
    required this.roomKey
  }) : super(key: key);

  final ChatMessage message;
  final String roomKey;

  @override
  State<InvoiceMessage> createState() => _InvoiceMessageState();
}

class _InvoiceMessageState extends State<InvoiceMessage> {

  /// 發票確認
  requestDataWithEnter(var orderNo)async{

    var params = {
      'order_no':orderNo
    };
    var json = await DioManager().kkRequest(Address.billConfirm,bodyParams: params);
    if(json['code'] == 200){
      var params1 = {
        'room_key': widget.roomKey,
        'msg': 'bill_confirm_ok',
        'type': 6,
        'file_name':'${widget.message.fileName},${widget.message.fileName?.split(',')[1]}'
      };
      var json1 = jsonEncode(params1);
      print(json1);
      EventBusUtil.fire('');

      WebSocketUtility().sendMessage(json1);
    }


  }
  /// 發票更正
  requestDataWithCorrect(var orderNo)async{

    // bill_confirm_correct 需更正
    // bill_correct 买家更正发票
    // bill_correct_ok 已更正

    var params = {
      'order_no':orderNo
    };
    var json = await DioManager().kkRequest(Address.billCorrect,bodyParams: params);
    if(json['code'] == 200){
      var params = {
        'room_key': widget.roomKey,
        'msg': 'bill_correct',
        'type': 6,
        'file_name':'${widget.message.fileName},${widget.message.fileName?.split(',')[1]}'
      };
      var json = jsonEncode(params);
      print(json);
      EventBusUtil.fire('');
      WebSocketUtility().sendMessage(json);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getType();
  }

  var type;
  var roomSupplier;
  var buyer;

  getType()async{

    // buyer = await PersistentStorage().getStorage('buyer');
    type = await PersistentStorage().getStorage('type');
    roomSupplier = await PersistentStorage().getStorage('roomSupplier');

    var id = await PersistentStorage().getStorage('id');

    print('id=====${id}');
    print('widget.message.fileName?=====${widget.message.fileName?.split(',')[1]}');
    if(id == int.parse('${widget.message.fileName?.split(',')[1]}')){
      buyer = 1;
    }else{
      buyer = 0;
    }

    print('roomSupplier ======= ${roomSupplier}');
    print('buyer ======= ${buyer}');

    // print('buyer ======= ${buyer}');
    print('message ======= ${widget.message.text}');

    setState(() {

    });
  }
  @override
  Widget build(BuildContext context) {


    return GestureDetector(
      onTap: (){
        print('object');
        //  Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
      },
      child: Container(
        child:Column(
          children: [
            widget.message.isSender == true
                ? SizedBox() : Container(
              width: Get.width / 2 - 5,
              // color: Colors.red,
              child: Text(
                '${widget.message.nick_name}',
                style: TextStyle(
                    fontSize: 11, color: AppColor.smallTextColor),
              ),
            ),

              if(widget.message.text=='bill_confirm')...
              [
                if(buyer == 1)...[
                  SizedBox(
                    height: 5,
                  ),
                  Container(
                    width: 230,
                    margin: EdgeInsets.only(bottom: 5),
                    padding: const EdgeInsets.symmetric(
                        horizontal: kDefaultPadding * 0.75,
                        vertical: kDefaultPadding / 2),
                    decoration: BoxDecoration(
                        color: AppColor.themeColor
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('確認訂單',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.black,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                  Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                },
                                child: Text('訂單詳情',style: TextStyle(
                                    decoration: TextDecoration.underline,color: kDTCloud700,
                                    decorationColor: kDTCloud700
                                )),
                              ),
                            ],
                          ),

                        ),
                        Row(
                          children: [
                            MaterialButton(onPressed: (){
                              // print(widget.message.room_key);

                              requestDataWithEnter(widget.message.fileName?.split(',')[0]);

                            },color: HexColor('#7FD461'),elevation: 0,shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(20)),
                              ),
                              child: Text('${I18nContent.enterLabel.tr}',
                                style: Theme.of(context).textTheme.bodyLarge!.copyWith(

                              ),),
                            ),
                            SizedBox(width: 5,),
                            MaterialButton(onPressed: (){
                              requestDataWithCorrect(widget.message.fileName?.split(',')[0]);
                            },
                              child: Text('需更正',style: Theme.of(context).textTheme.bodyLarge!.copyWith(

                              ),),color: HexColor('#d67777'),elevation: 0,shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(20)),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),


                      ],
                    ),
                  ),
                ]else...[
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
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('等待客戶確認',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.white,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                   Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                },
                                child: Text('等待客戶確認',style: TextStyle(
                                    decoration: TextDecoration.underline,color: Colors.white,
                                    decorationColor: Colors.white
                                )),
                              ),
                            ],
                          ),

                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),

                      ],
                    ),
                  )
                ]
              ]else if(widget.message.text=='order_confirm')...
              [
                if(buyer == 1)...[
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
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('確認訂單',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.white,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                   Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                },
                                child: Text('點擊查看訂單詳情',style: TextStyle(
                                    decoration: TextDecoration.underline,color: Colors.white,
                                    decorationColor: Colors.yellow
                                )),
                              ),
                            ],
                          ),

                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),

                      ],
                    ),
                  ),
                ] else...[
                  SizedBox(
                    height: 5,
                  ),
                  Container(
                    width: 230,
                    margin: EdgeInsets.only(bottom: 5),
                    padding: const EdgeInsets.symmetric(
                        horizontal: kDefaultPadding * 0.75,
                        vertical: kDefaultPadding / 2),
                    decoration: BoxDecoration(
                        color: AppColor.themeColor
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('確認訂單',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.black,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                   Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                },
                                child: Text('訂單詳情',style: TextStyle(
                                    decoration: TextDecoration.underline,color: kDTCloud700,
                                    decorationColor: kDTCloud700
                                )),
                              ),
                            ],
                          ),

                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            MaterialButton(onPressed: (){
                              print(widget.message.room_key);
                              Get.to(GenerateInvoucePage(widget.message.fileName?.split(',')[0],widget.roomKey,));
                            },color: HexColor('#7FD461'),elevation: 0,shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(20)),
                              ),
                              child: Text('生成發票',style: Theme.of(context).textTheme.bodyLarge!.copyWith(),),
                            ),
                            // SizedBox(width: 5,),
                            // MaterialButton(onPressed: (){},
                            //   child: Text('需更正',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                            //
                            //   ),),color: HexColor('#d67777'),elevation: 0,shape: RoundedRectangleBorder(
                            //     borderRadius: BorderRadius.all(Radius.circular(20)),
                            //   ),
                            // ),
                          ],
                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ]
              ]else if(widget.message.text =='bill_confirm_pay')...[
                if(buyer == 1)...[
                  SizedBox(
                    height: 5,
                  ),
                  Container(
                    width: 230,
                    margin: EdgeInsets.only(bottom: 5),
                    padding: const EdgeInsets.symmetric(
                        horizontal: kDefaultPadding * 0.75,
                        vertical: kDefaultPadding / 2),
                    decoration: BoxDecoration(
                        color: AppColor.themeColor
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('訂單已生成，請及時付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.black,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                  //  Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                  Get.to(MyInvoiceDetailPage(widget.message.fileName));

                                },
                                child: Text('查看發票',style: TextStyle(
                                    decoration: TextDecoration.underline,color: kDTCloud700,
                                    decorationColor: kDTCloud700
                                )),
                              ),
                            ],
                          ),

                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            MaterialButton(onPressed: (){
                              Get.to(PayOrderPage(widget.message.fileName,widget.roomKey));

                            },color: kDTCloud700,elevation: 0,shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(20)),
                              ),
                              child: Text('去付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                color: Colors.white
                              ),),
                            ),
                            // SizedBox(width: 5,),
                            // MaterialButton(onPressed: (){},
                            //   child: Text('需更正',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                            //
                            //   ),),color: HexColor('#d67777'),elevation: 0,shape: RoundedRectangleBorder(
                            //     borderRadius: BorderRadius.all(Radius.circular(20)),
                            //   ),
                            // ),
                          ],
                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ]else ...[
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
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('等待客戶付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.white,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                   Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                },
                                child: Text('點擊查看訂單詳情',style: TextStyle(
                                    decoration: TextDecoration.underline,color: Colors.white,
                                    decorationColor: Colors.red
                                )),
                              ),
                            ],
                          ),

                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),

                      ],
                    ),
                  ),
                ]
              ]
              else if(widget.message.text =='order_confirm_ok')...[
                if(buyer == 1)...[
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
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('供應商已創建發票',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.white,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                   Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                },
                                child: Text('點擊查看訂單詳情',style: TextStyle(
                                    decoration: TextDecoration.underline,color: Colors.white,
                                    decorationColor: Colors.red
                                )),
                              ),
                            ],
                          ),

                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),

                      ],
                    ),
                  ),
                ]else...[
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
                            .withOpacity(widget.message.isSender ? 1 : 0.08),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('發票已經生成',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.black,fontSize: 13
                              ),),
                              GestureDetector(
                                onTap: (){
                                   Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                },
                                child: Text('發票已經生成',style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    color: Colors.black,
                                    decorationColor: Colors.black
                                )),
                              ),
                            ],
                          ),

                        ),
                        Container(
                          // color: Colors.red,
                          padding: EdgeInsets.only(top: 5),
                          alignment:  widget.message.isSender
                              ? Alignment.centerRight
                              : Alignment.centerRight,
                          width: 200,
                          // color: Colors.red,
                          child: Text(
                            widget.message.time,
                            style: TextStyle(
                                color:  widget.message.isSender ? Colors.white : Colors.grey,
                                fontSize: 11),
                          ),
                        ),

                      ],
                    ),
                  )
                ]
            ]
                else if(widget.message.text == 'bill_confirm_ok')...[
                  if(buyer == 1)...[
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
                              .withOpacity(widget.message.isSender ? 1 : 0.08),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('訂單已生產，請及時付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                    color: Colors.white,fontSize: 13
                                ),),

                                MaterialButton(onPressed: (){
                                  Get.to(PayOrderPage(widget.message.fileName,widget.roomKey));

                                },color: HexColor('#7FD461'),elevation: 0,shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(20)),
                                ),
                                  child: Text('去付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                    color: Colors.black
                                  ),),
                                ),

                                // GestureDetector(
                                //   onTap: (){
                                //     //  Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                //     Get.to(PayOrderPage(widget.message.fileName,widget.roomKey));
                                //   },
                                //   child: Text('去付款1',style: TextStyle(
                                //       decoration: TextDecoration.underline,color: Colors.white,
                                //       decorationColor: Colors.white
                                //   )),
                                // ),
                              ],
                            ),

                          ),
                          Container(
                            // color: Colors.red,
                            padding: EdgeInsets.only(top: 5),
                            alignment:  widget.message.isSender
                                ? Alignment.centerRight
                                : Alignment.centerRight,
                            width: 200,
                            // color: Colors.red,
                            child: Text(
                              widget.message.time,
                              style: TextStyle(
                                  color:  widget.message.isSender ? Colors.white : Colors.grey,
                                  fontSize: 11),
                            ),
                          ),

                        ],
                      ),
                    ),
                  ]
                  else...[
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
                              .withOpacity(widget.message.isSender ? 1 : 0.08),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('買家已經確認，等待付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                    color: Colors.black,fontSize: 13
                                ),),
                                GestureDetector(
                                  onTap: (){
                                    Get.to(MyInvoiceDetailPage(widget.message.fileName));
                                    //  Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                  },
                                  child: Text('發票已經生成',style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      color: Colors.black,
                                      decorationColor: Colors.black
                                  )),
                                ),
                              ],
                            ),

                          ),
                          Container(
                            // color: Colors.red,
                            padding: EdgeInsets.only(top: 5),
                            alignment:  widget.message.isSender
                                ? Alignment.centerRight
                                : Alignment.centerRight,
                            width: 200,
                            // color: Colors.red,
                            child: Text(
                              widget.message.time,
                              style: TextStyle(
                                  color:  widget.message.isSender ? Colors.white : Colors.grey,
                                  fontSize: 11),
                            ),
                          ),

                        ],
                      ),
                    )
                  ]
                ]
                  else if(widget.message.text == 'bill_correct')...[
                  if(buyer == 1)...[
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
                              .withOpacity(widget.message.isSender ? 1 : 0.08),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('等待更正',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                    color: Colors.white,fontSize: 13
                                ),),
                                GestureDetector(
                                  onTap: (){
                                     Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                  },
                                  child: Text('等待供應商更正',style: TextStyle(
                                      decoration: TextDecoration.underline,color: Colors.white,
                                      decorationColor: Colors.white
                                  )),
                                ),
                              ],
                            ),

                          ),
                          Container(
                            // color: Colors.red,
                            padding: EdgeInsets.only(top: 5),
                            alignment:  widget.message.isSender
                                ? Alignment.centerRight
                                : Alignment.centerRight,
                            width: 200,
                            // color: Colors.red,
                            child: Text(
                              widget.message.time,
                              style: TextStyle(
                                  color:  widget.message.isSender ? Colors.white : Colors.grey,
                                  fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]else...[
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
                              .withOpacity(widget.message.isSender ? 1 : 0.08),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('買家需更正，',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                    color: Colors.black,fontSize: 13
                                ),),
                                GestureDetector(
                                  onTap: ()async{
                                    var supplier_id = await PersistentStorage().getStorage('supplier_id');
                                    print('supplier_id=${supplier_id}');
                                    Get.to(GenerateInvoucePage(widget.message.fileName, widget.roomKey));
                                    // Get.to(UpdataOrderPage(widget.message.fileName,widget.roomKey));

                                  },
                                  child: Text('去更正',style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      color: Colors.black,
                                      decorationColor: Colors.black
                                  )),
                                ),
                              ],
                            ),

                          ),
                          Container(
                            // color: Colors.red,
                            padding: EdgeInsets.only(top: 5),
                            alignment:  widget.message.isSender
                                ? Alignment.centerRight
                                : Alignment.centerRight,
                            width: 200,
                            // color: Colors.red,
                            child: Text(
                              widget.message.time,
                              style: TextStyle(
                                  color:  widget.message.isSender ? Colors.white : Colors.grey,
                                  fontSize: 11),
                            ),
                          ),

                        ],
                      ),
                    )
                  ]]
                    else if(widget.message.text == 'bill_confirm_correct')...[
                    if(buyer == 1)...[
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
                                .withOpacity(widget.message.isSender ? 1 : 0.08),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('等待供應商更正',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                      color: Colors.black,fontSize: 13
                                  ),),
                                  GestureDetector(
                                    onTap: (){
                                       Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                    },
                                    child: Text('等待供應商更正',style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: Colors.black,
                                        decorationColor: Colors.black
                                    )),
                                  ),
                                ],
                              ),

                            ),
                            Container(
                              // color: Colors.red,
                              padding: EdgeInsets.only(top: 5),
                              alignment:  widget.message.isSender
                                  ? Alignment.centerRight
                                  : Alignment.centerRight,
                              width: 200,
                              // color: Colors.red,
                              child: Text(
                                widget.message.time,
                                style: TextStyle(
                                    color:  widget.message.isSender ? Colors.white : Colors.grey,
                                    fontSize: 11),
                              ),
                            ),

                          ],
                        ),
                      )
                    ]else...[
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
                                .withOpacity(widget.message.isSender ? 1 : 0.08),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('等待供應商更正',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                      color: Colors.white,fontSize: 13
                                  ),),
                                  GestureDetector(
                                    onTap: (){
                                      Get.to(GenerateInvoucePage(widget.message.fileName, widget.roomKey));
                                      //  Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                    },
                                    child: Text('客戶需更正，去更正',style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: Colors.white,
                                        decorationColor: Colors.white
                                    )),
                                  ),
                                ],
                              ),

                            ),
                            Container(
                              // color: Colors.red,
                              padding: EdgeInsets.only(top: 5),
                              alignment:  widget.message.isSender
                                  ? Alignment.centerRight
                                  : Alignment.centerRight,
                              width: 200,
                              // color: Colors.red,
                              child: Text(
                                widget.message.time,
                                style: TextStyle(
                                    color:  widget.message.isSender ? Colors.white : Colors.grey,
                                    fontSize: 11),
                              ),
                            ),

                          ],
                        ),
                      )
                    ]
                  ]
                      else if(widget.message.text == 'bill_correct_ok')...[
                    if(buyer == 1)...[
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
                                .withOpacity(widget.message.isSender ? 1 : 0.08),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('供應商已更正',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                      color: Colors.white,fontSize: 13
                                  ),),
                                  GestureDetector(
                                    onTap: (){
                                       Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                    },
                                    child: Text('發票已經生成',style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: Colors.white,
                                        decorationColor: Colors.white
                                    )),
                                  ),
                                ],
                              ),

                            ),
                            Container(
                              // color: Colors.red,
                              padding: EdgeInsets.only(top: 5),
                              alignment:  widget.message.isSender
                                  ? Alignment.centerRight
                                  : Alignment.centerRight,
                              width: 200,
                              // color: Colors.red,
                              child: Text(
                                widget.message.time,
                                style: TextStyle(
                                    color:  widget.message.isSender ? Colors.white : Colors.grey,
                                    fontSize: 11),
                              ),
                            ),

                          ],
                        ),
                      )
                    ]else...[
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
                                .withOpacity(widget.message.isSender ? 1 : 0.08),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('等待買家確認',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                      color: Colors.black,fontSize: 13
                                  ),),
                                  GestureDetector(
                                    onTap: (){
                                       Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                    },
                                    child: Text('發票已經生成',style: TextStyle(
                                        decoration: TextDecoration.underline,
                                        color: Colors.black,
                                        decorationColor: Colors.black
                                    )),
                                  ),
                                ],
                              ),

                            ),
                            Container(
                              // color: Colors.red,
                              padding: EdgeInsets.only(top: 5),
                              alignment:  widget.message.isSender
                                  ? Alignment.centerRight
                                  : Alignment.centerRight,
                              width: 200,
                              // color: Colors.red,
                              child: Text(
                                widget.message.time,
                                style: TextStyle(
                                    color:  widget.message.isSender ? Colors.white : Colors.grey,
                                    fontSize: 11),
                              ),
                            ),

                          ],
                        ),
                      )
                    ]
                  ]
                    else if(widget.message.text=='order_payment_ok')...[
                      if(buyer == 1)...[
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
                                  .withOpacity(widget.message.isSender ? 1 : 0.08),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('已付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                        color: Colors.white,fontSize: 13
                                    ),),
                                    GestureDetector(
                                      onTap: (){
                                         Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                      },
                                      child: Text('查看訂單詳情',style: TextStyle(
                                          decoration: TextDecoration.underline,color: Colors.white,
                                          decorationColor: Colors.white
                                      )),
                                    ),
                                  ],
                                ),

                              ),
                              Container(
                                // color: Colors.red,
                                padding: EdgeInsets.only(top: 5),
                                alignment:  widget.message.isSender
                                    ? Alignment.centerRight
                                    : Alignment.centerRight,
                                width: 200,
                                // color: Colors.red,
                                child: Text(
                                  widget.message.time,
                                  style: TextStyle(
                                      color:  widget.message.isSender ? Colors.white : Colors.grey,
                                      fontSize: 11),
                                ),
                              ),

                            ],
                          ),
                        ),
                      ]else...[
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
                                  .withOpacity(widget.message.isSender ? 1 : 0.08),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('買家已付款',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                        color: Colors.black,fontSize: 13
                                    ),),
                                    GestureDetector(
                                      onTap: (){
                                         Get.to(OrderDetailPage(widget.message.fileName?.split(',')[0]));
                                      },
                                      child: Text('買家已付款',style: TextStyle(
                                          decoration: TextDecoration.underline,
                                          color: Colors.black,
                                          decorationColor: Colors.black
                                      )),
                                    ),
                                  ],
                                ),

                              ),
                              Container(
                                // color: Colors.red,
                                padding: EdgeInsets.only(top: 5),
                                alignment:  widget.message.isSender
                                    ? Alignment.centerRight
                                    : Alignment.centerRight,
                                width: 200,
                                // color: Colors.red,
                                child: Text(
                                  widget.message.time,
                                  style: TextStyle(
                                      color:  widget.message.isSender ? Colors.white : Colors.grey,
                                      fontSize: 11),
                                ),
                              ),

                            ],
                          ),
                        )
                      ]
                    ]
          ],
        ),
      ),
    );
  }

}
