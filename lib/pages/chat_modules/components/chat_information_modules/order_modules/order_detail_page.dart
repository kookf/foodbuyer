import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/add_order_page.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';

import '../../../../../components/numchange_widget.dart';
import '../../../../../utils/event_utils.dart';
import '../../../../../utils/websocket_kk.dart';
import 'order_detail_model.dart';
class OrderDetailPage extends StatefulWidget {

  var orderNo;

   OrderDetailPage(this.orderNo,
      {Key? key,}) : super(key: key);

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {


  bool isCheck = true;
  // /// 確認訂單
  // requestDataWithOrderConfirm(var orderId)async{
  //   var params = {
  //     'order_id':orderId,
  //   };
  //   var json = await DioManager().kkRequest(Address.orderConfirm,bodyParams:params);
  //   if(json['code'] == 200){
  //
  //     var params = {
  //       'room_key': _orderDetailModel?.data?.room_key,
  //       'msg': 'order_confirm',
  //       'type': 6,
  //       'file_name':'${widget.orderNo}'
  //     };
  //     var json = jsonEncode(params);
  //     print('aaa=${json}');
  //
  //     WebSocketUtility().sendMessage(json);
  //     // messageController.text = '';
  //     EventBusUtil.fire('');
  //
  //     Get.back();
  //     // Get.back();
  //
  //   }
  // }

  /// 订单详情
  OrderDetailModel? _orderDetailModel;

  requestDataWithOrderDetail(var orderNo)async{

    var params = {
      // 'order_id':orderId,
      'order_no':orderNo,
      'supplier':type ==3?1:0,
    };
    var json = await DioManager().kkRequest(Address.orderDetail,bodyParams:params);

    OrderDetailModel model = OrderDetailModel.fromJson(json);

    _orderDetailModel  = model;

    setState(() {

    });

    print('json ====== ${json}');
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getType();
  }

  var  type ;
  var  roomSupplier ;
  getType()async{
     type = await PersistentStorage().getStorage('type');
     roomSupplier = await PersistentStorage().getStorage('roomSupplier');
     requestDataWithOrderDetail(widget.orderNo);
     setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.orderDetail.tr),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 15,right: 15,top: 25,bottom: 25),
            // height: 100,
            width: Get.width,
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text('訂單產品',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.black,fontSize: 22
                    ),),
                  ],
                ),
                SizedBox(height: 15,),
                Text('訂單號碼 ${_orderDetailModel?.data?.orderNo??''}',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 18
                ),),
                _orderDetailModel?.data?.flow_no==''||_orderDetailModel?.data?.flow_no==null?
                SizedBox(): SizedBox(height: 15,),
                _orderDetailModel?.data?.flow_no==''||_orderDetailModel?.data?.flow_no==null?
                SizedBox():
                Text('交易號碼 ${_orderDetailModel?.data?.flow_no??''}',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.black,fontSize: 18
                  ),),

                SizedBox(height: 15,),
                Text('收货地址 ${_orderDetailModel?.data?.toAddr??''}',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.black,fontSize: 18
                  ),),
              ],
            ),
          ),

          Container(
            padding: EdgeInsets.only(left: 0,right: 0),

            child: Row(
              // mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                    flex: 5,
                    child: Container(
                      alignment: Alignment.center,
                        child: Text('產品名稱',style: Theme.of(context).textTheme.bodyLarge,))),
                SizedBox(width: 5,),
                Expanded(
                    flex:2,
                    child: Container(
                      padding: EdgeInsets.only(left: 0),
                        alignment: Alignment.center,
                        child: Text('數量',style: Theme.of(context).textTheme.bodyLarge))),
                SizedBox(width: 5,),
                Expanded(
                    flex: 3,
                    child: Container(
                        alignment: Alignment.center,
                        child: Text('金額',style: Theme.of(context).textTheme.bodyLarge))),

              ],
            ),
          ),
          Container(
            // height: 150,
            child: ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context,index){
              return Container(
                margin: EdgeInsets.all(5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          border: Border.all(
                            color: kDTCloud700,
                            width: 2
                          )
                        ),
                        padding: EdgeInsets.all(5),
                        width: 190,
                        height: 45,
                        child:
                        Text(
                            '${_orderDetailModel?.data?.products?[index].title}'
                          ,overflow: TextOverflow.ellipsis,maxLines: 1,
                        ),
                      ),
                    ),
                    SizedBox(width: 5,),
                    Expanded(
                      flex: 2,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(

                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            border: Border.all(
                                color: kDTCloud700,
                                width: 2
                            )
                        ),
                        width: 50,
                        height: 45,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${_orderDetailModel?.data?.products?[index].num}'),
                            _orderDetailModel?.data?.products?[index].unit==''||_orderDetailModel?.data?.products?[index].unit==null?
                            SizedBox():
                            Container(
                              width: 45,
                              child: Text('(${_orderDetailModel?.data?.products?[index].unit??''}11111)'
                              ,overflow: TextOverflow.ellipsis,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Container(
                        margin: EdgeInsets.only(left: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            border: Border.all(
                                color: kDTCloud700,
                                width: 2
                            )
                        ),
                        width: 100,
                        height: 45,
                        child: Text('${_orderDetailModel?.data?.products?[index].price??0}'),
                      ),
                    ),
                  ],
                ),
              );
            },itemCount: _orderDetailModel?.data?.products?.length??0,),
          ),

          Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 15),
            color: Colors.white,
            height: 60,
            child:Column(
              children: [
                _orderDetailModel?.data?.promoCode==null?SizedBox():
                Text('優惠碼 ${_orderDetailModel?.data?.promoCode}',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 22
                ),),
                _orderDetailModel?.data?.promoCash==null?
                SizedBox():
                Text('折扣 ${_orderDetailModel?.data?.promoCash}',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 22
                ),),
              ],
            ),
          ),

          Container(
            margin: EdgeInsets.only(left: 15,right: 15),
            color: kDTCloud700,
            height: 2,
            width:Get.width,
          ),
          SizedBox(height: 15,),

          Container(
            color: Colors.white,
            width: Get.width,
            height: 55,
            padding: const EdgeInsets.only(right: 25),
            alignment: Alignment.centerRight,
            child: Text('${I18nContent.totalPrice.tr} ${_orderDetailModel?.data?.totalPrice??0}',
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  color: Colors.black,fontSize: 22
              ),),
          ),


       // widget.type==1?SizedBox():
       // Padding(
       //      padding: EdgeInsets.only(left: 15,right: 15),
       //      child: MaterialButton(onPressed: (){
       //
       //        if(_orderDetailModel!.data!.products!.isEmpty){
       //          BotToast.showText(text: '請添加訂單產品');
       //          return;
       //        }
       //
       //        requestDataWithOrderConfirm(_orderDetailModel?.data?.orderId);
       //
       //      },color: kDTCloud700,elevation: 0,minWidth: Get.width - 25,
       //        height: 45,shape: const RoundedRectangleBorder(
       //            borderRadius: BorderRadius.all(Radius.circular(25))
       //        ),
       //        child: Text('確認訂單',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
       //            color: Colors.white
       //        ),),
       //      ),
       //    ),

          //
         _orderDetailModel?.data?.online_payfor==1?
         Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
            Image.asset('images/ic_or_check.png',width: 25,height: 25,),
            const SizedBox(width: 5,),
              Text(I18nContent.suppliersSupportFoodbuyerPlatformTransactions.tr),
            ],
          ):const SizedBox(),

          // SizedBox(height: 15,),
          //
          // MaterialButton(onPressed: (){
          //
          // },color: kDTCloud700,
          // child: Text('生成發票',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
          //   color: Colors.white
          // ),),elevation: 0,minWidth: Get.width - 25,
          //   height: 45,shape: RoundedRectangleBorder(
          //     borderRadius: BorderRadius.all(Radius.circular(25))
          //   ),
          // ),
          //
          _orderDetailModel?.data?.online_payfor==1?
          Image.asset('images/ic_visa.png',width: 100,height: 100,)
              : const SizedBox()
        ],
      ),
    );
  }
}
