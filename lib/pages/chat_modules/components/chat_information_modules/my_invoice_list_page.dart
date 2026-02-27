import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/my_address_modules/my_address_list_page.dart';
import 'package:food_buyer/pages/mine_modules/buyer_invoice_page.dart';
import 'package:get/get.dart';
import '../../../../common/colors.dart';
import '../../../../lang/message.dart';
import '../../../../services/dio_manager.dart';
import '../../../../utils/event_utils.dart';
import '../../../../utils/persisten_storage.dart';
import '../../../mine_modules/my_invoice_modules/my_invoice_page.dart';
import 'chat_information_detail_page.dart';
import 'my_address_modules/my_address_page.dart';
import 'order_modules/create_order_page.dart';
import 'order_modules/order_detail_page.dart';
import 'order_modules/order_page.dart';
class MyInvoiceListPage extends StatefulWidget {

   var roomKey;

   MyInvoiceListPage(this.roomKey,{Key? key}) : super(key: key);

  @override
  State<MyInvoiceListPage> createState() => _MyInvoiceListPageState();
}

class _MyInvoiceListPageState extends State<MyInvoiceListPage> {

  List? titleArr ;
  // List titleArr = ['聊天室資訊',];



  requestDataWithLeave(String roomKey) async {
    var params = {
      'room_key': roomKey,
    };
    var json =
    await DioManager().kkRequest(Address.leaveChatRoom, bodyParams: params);
    if (json['code'] == 200) {
      Get.back();
      Get.back();
      Get.back();
      EventBusUtil.fire('chatListRefresh');
    } else {
      BotToast.showText(text: json['message']);
    }
  }

  ChatInfomationDetailModel? _chatInfomationDetailModel;
  requestWithDetail()async{
    var params = {
      'room_key':widget.roomKey,
    };
    var json = await DioManager().kkRequest(Address.chatRoom,bodyParams: params);
    ChatInfomationDetailModel model = ChatInfomationDetailModel.fromJson(json);
    _chatInfomationDetailModel = model;
    print('type == ${model?.data?.target_type}');
    getType();
    setState(() {

    });
  }


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    requestWithDetail();

  }

  var type;
  getType()async{

    // titleArr = ['聊天室資訊'];

    type =  await PersistentStorage().getStorage('type');
    print('type == ${type}');
    print('type == ${_chatInfomationDetailModel?.data?.target_type}');


    if(_chatInfomationDetailModel?.data?.target_type == 3){
        titleArr = [I18nContent.ltzx.tr,I18nContent.createOrder.tr];
    }else{
        titleArr = [I18nContent.ltzx.tr];
    }

    // /// type =3 供应商，type=2 商业买家，type=1 个人买家


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.ltzx.tr),
      ),
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
         Expanded(child:  ListView.builder(itemBuilder: (context,index){
           return GestureDetector(
             onTap: ()async{
               if(index==0){
                 Get.to(ChatInformationDetailPage(widget.roomKey));
               }else if(index == 1){
                 if(_chatInfomationDetailModel?.data?.target_type == 3){
                   /// 自己是買家
                   // await PersistentStorage().setStorage('buyer', '1');
                   //生成 訂單編號和Id
                   var params = {
                     'supplier_id':_chatInfomationDetailModel?.data?.target_supplier_id,
                     'room_key':_chatInfomationDetailModel?.data?.roomKey
                   };
                   var json = await DioManager().kkRequest(Address.orderCreate,
                       bodyParams: params);

                   var orderId = json['data']['order_id'];
                   var orderNo = json['data']['order_no'];

                   Get.to(CreateOrderPage(_chatInfomationDetailModel?.data?.target_supplier_id,
                       widget.roomKey,orderId,orderNo));

                 }else{
                   // Get.to(OrderPage());

                   // 对方身份是买家身份，无需操作
                 }
               }
             },
             child: Container(
               color: Colors.white,
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Container(
                     padding: EdgeInsets.only(left: 25,right: 25),
                     alignment: Alignment.centerLeft,
                     height: 55,
                     child: Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         Text(
                           '${titleArr?[index]??''}',style: Theme.of(context).textTheme.bodyLarge,
                         ),
                         Icon(Icons.arrow_forward_ios,size: 15,)
                       ],
                     ),
                   ),
                   Container(
                     height: 1,
                     color: Colors.grey.shade200,
                   ),
                 ],
               ),
             ),
           );
         },
           itemCount: titleArr?.length??0,),),
          GestureDetector(
            onTap: () {
              Get.defaultDialog(
                  title: '提示',
                  content: Text(
                    '是否退出聊天室',
                  ),
                  cancel: MaterialButton(
                    onPressed: () {
                      Get.back();
                    },
                    child: Text(
                      '取消',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  confirm: MaterialButton(
                    onPressed: () {
                      requestDataWithLeave('${widget.roomKey}');
                    },
                    child: Text(
                      '確定',
                      style: TextStyle(color: AppColor.themeColor),
                    ),
                  ));
            },
            child: Container(
              color: Colors.white,
              alignment: Alignment.center,
              height: 15+kBottomNavigationBarHeight,
              child: Text(
                I18nContent.loginOutChatRom.tr,
                style: TextStyle(color: Colors.red),
              ),
            ),
          )
        ],
      ),
    );
  }
}
