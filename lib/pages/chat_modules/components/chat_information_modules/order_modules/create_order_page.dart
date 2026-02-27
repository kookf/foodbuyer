import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/my_address_modules/my_address_list_page.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/order_detail_model.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';

import '../../../../../common/foodbuyer_colors.dart';
import '../../../../../utils/event_utils.dart';
import '../../../../../utils/persisten_storage.dart';
import '../../../../../utils/websocket_kk.dart';
import 'add_order_page.dart';
class CreateOrderPage extends StatefulWidget {
  var supplier_id;
  var roomKey;
  var orderId;
  var orderNo;
   CreateOrderPage(this.supplier_id,this.roomKey,this.orderId,this.orderNo,
       {Key? key}) : super(key: key);

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {

  TextEditingController promoTF = TextEditingController();

  bool isCheck = true;


  /// 生成 訂單編號和Id
  // var orderId;
  // var orderNo;
  // requestDataWithCreateOrder()async{
  //
  //   var params = {
  //     'supplier_id':widget.supplier_id
  //   };
  //   var json = await DioManager().kkRequest(Address.orderCreate,
  //   bodyParams: params);
  //
  //   orderId = json['data']['order_id'];
  //    orderNo = json['data']['order_no'];
  //   var data = await Get.dialog(AddOrderPage(widget.supplier_id,orderId,_orderDetailModel?.data?.products));
  //   if(data == 'refresh'){
  //     requestDataWithOrderDetail(orderId);
  //   }
  //
  // }

  /// 订单详情
  OrderDetailModel? _orderDetailModel;
  requestDataWithOrderDetail(var orderId)async{
    var params = {
      'order_id':orderId,
      'supplier':await PersistentStorage().getStorage('type')==3?1:0,
    };
    var json = await DioManager().kkRequest(Address.orderDetail,bodyParams:params);

   OrderDetailModel model = OrderDetailModel.fromJson(json);

   _orderDetailModel  = model;
    
    setState(() {
      
    });

    print('order_detail_json ====== ${json}');
  }

  /// 優惠碼接口
  ///
  var promoCash;
  requestDataWithOrderPromo(var orderId,var promo_code)async{
    var params = {
      'promo_code':promo_code,
      'order_id':orderId,
    };
    var json = await DioManager().kkRequest(Address.orderPromo,bodyParams: params);

    promoCash = json['data']['promo_cash'];

    setState(() {

    });
  }

  MyAddressModel? _addressModel;
  requestDataWithAddressList()async{

    var json = await DioManager().kkRequest(Address.addressList);

    MyAddressModel model = MyAddressModel.fromJson(json);

    _addressModel = model;

    if(_addressModel!.data!.list!.isEmpty){
      address_id = '';
      add1 = '';
      add2 = '';
      add3 = '';
    }else{
      address_id = '${_addressModel?.data?.list?[0].id??''}';
      add1 = '${_addressModel?.data?.list?[0].addr1}';
      add2 = '${_addressModel?.data?.list?[0].addr2}';
      add3 = '${_addressModel?.data?.list?[0].addr3}';
    }


    setState(() {

    });
  }

  var address_id = '';
  var add1 = '';
  var add2 = '';
  var add3 = '';


  /// 確認訂單
  requestDataWithOrderConfirm(var orderId,)async{


    requestDataWithOrderChangeAddress();

    var params = {
      'order_id':orderId,
      'address_id':address_id
    };
    var json = await DioManager().kkRequest(Address.orderConfirm,bodyParams:params);
    if(json['code'] == 200){

      var params = {
        'room_key': widget.roomKey,
        'msg': 'order_confirm',
        'type': 6,
        'file_name':'${widget.orderNo},${_orderDetailModel?.data?.user_id}'
      };
      var json = jsonEncode(params);
      print('aaa=${json}');

      WebSocketUtility().sendMessage(json);
      // messageController.text = '';
      EventBusUtil.fire('');

      Get.back();
      Get.back();

    }
  }

  /// 修改订单地址
  requestDataWithOrderChangeAddress()async{
    var params = {
      'order_id':widget.orderId,
      'address_id':address_id
    };
    var json = await DioManager().kkRequest(Address.orderChangeAddress,
    bodyParams: params,);

  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    requestDataWithOrderDetail(widget.orderId);
    requestDataWithAddressList();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.createOrder.tr),
      ),
      body: ListView(
        children: [
          Container(
            padding: EdgeInsets.only(left: 30,right: 15,top: 15,),
            // height: 140,
            color: Colors.white,
            child: Column(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('訂單產品',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.black,fontSize: 22
                    ),),
                    IconButton(onPressed: ()async{

                      var data = await Get.dialog(
                          AddOrderPage(widget.supplier_id,_orderDetailModel?.data?.orderId,),
                      barrierDismissible: false
                      );
                      //   _orderDetailModel?.data?.num));
                      if(data == 'refresh'){
                        requestDataWithOrderDetail(_orderDetailModel?.data?.orderId);
                      }
                       // requestDataWithCreateOrder();

                    },
                        icon: Image.asset('images/ic_order_add.png',
                          width: 25,height: 25,)),
                  ],
                ),
                Text('訂單編號: ${_orderDetailModel?.data?.orderNo??'暫無'}',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 18
                ),),
              ],
            ),
          ),

          SizedBox(height: 15,),

         GestureDetector(
            onTap: ()async{
             var data = await Get.to(MyAddressListPage(type: 0));
             print(data);

             if(data != null){
               address_id = data['id'];
               add1 = data['ad1'];
               add2 = data['ad2'];
               add3 = data['ad3'];
               setState(() {

               });
             }
            },
            child: Container(
              padding: EdgeInsets.only(left: 30,right: 25),
              width: Get.width,
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  address_id==''?
                  Text('请选择一个收货地址',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.black,fontSize: 18
                  )):
                  Container(
                    // color: Colors.redAccent,
                    padding: EdgeInsets.only(left: 0,right: 0),
                    child:  Container(
                      width: Get.width - 100,
                      child: Text('收货地址：${add1}${add2}${add3}',
                        style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                            color: Colors.black,fontSize: 18
                        ),maxLines: 11,),
                    ),),

                  Image.asset('images/arrow-right.png',width: 20,height: 20,)
                ],
              ),
            ),
          ),



          SizedBox(height: 15,),

          Container(

            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                    flex: 5,
                    child: Container(
                      alignment: Alignment.center,
                        child: Text('產品名稱',style: Theme.of(context).textTheme.bodyLarge,))),
                SizedBox(width: 15,),
                Expanded(
                    flex: 3,
                    child: Container(
                        alignment: Alignment.center,
                        child: Text('數量',style: Theme.of(context).textTheme.bodyLarge))),
                SizedBox(width: 15,),
                Expanded(
                    flex: 2,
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
                  padding: const EdgeInsets.only(left: 5,right: 5,top: 10),
                  child: Row(
                    children: [
                      Expanded(flex: 5,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                              border: Border.all(
                                  color: kDTCloud700,
                                  width: 2
                              )
                          ),
                          width: 130,
                          height: 45,
                          child: Text('${_orderDetailModel?.data?.products?[index].title}',
                          textAlign: TextAlign.center,),
                        ),
                      ),
                      SizedBox(width: 15,),
                      Expanded(
                      flex: 3,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                              border: Border.all(
                                  color: kDTCloud700,
                                  width: 2
                              )
                          ),
                          width: 45,
                          height: 45,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${_orderDetailModel?.data?.products?[index].num}'),
                              _orderDetailModel?.data?.products?[index].unit==null||_orderDetailModel?.data?.products?[index].unit==''?
                              const SizedBox():
                              Text('(${_orderDetailModel?.data?.products?[index].unit??''})'),
                            ],
                          )
                          // Text('${_orderDetailModel?.data?.products?[index].num}'
                          //     '(${_orderDetailModel?.data?.products?[index].unit??''})'),
                        ),
                      ),
                      SizedBox(width: 15,),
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
            // alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 5,left: 15),
            color: Colors.white,
            height: 60,
            child:Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

              _orderDetailModel?.data?.online_payfor==1?
              Row(
                  children: [
                    Text('優惠碼',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.black,fontSize: 18
                    ),),
                    Container(
                      margin: EdgeInsets.only(left: 5),
                      padding: EdgeInsets.only(left: 5,right: 0),
                      // alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                          border: Border.all(
                              color: kDTCloud700,
                              width: 2
                          )
                      ),
                      width: 120,
                      height: 30,
                      child:  TextField(
                        controller: promoTF,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                          LengthLimitingTextInputFormatter(15), // 限制长度为15
                        ],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.only(top: 0),
                          isCollapsed: true,
                        ),
                      ),
                    ),
                    SizedBox(width: 15,),
                    MaterialButton(onPressed: (){

                      requestDataWithOrderPromo(widget.orderId, promoTF.text);
                    },
                    minWidth: 50,height: 30,child: Text(I18nContent.enterLabel.tr,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: Colors.white),
                      ),
                    color: kDTCloud700,elevation: 0,shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(25))
                      ),),
                  ],
                ):
              SizedBox(),

               promoCash==null?SizedBox():
               Text('折扣 ${promoCash??'暫無'}',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 16
                ),),
              ],
            ),
          ),

          Container(
            margin: EdgeInsets.only(left: 5,right: 5),
            color: kDTCloud700,
            height: 2,
            width:Get.width,
          ),
          SizedBox(height: 25,),


          Container(
            color: Colors.white,
            width: Get.width,
            height: 55,
            padding: EdgeInsets.only(right: 25),
            alignment: Alignment.centerRight,
            child: Text('${I18nContent.totalPrice.tr} ${_orderDetailModel?.data?.totalPrice??''}',
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                color: Colors.black,fontSize: 22
            ),),
          ),


         _orderDetailModel?.data?.online_payfor==1? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('images/ic_or_check.png',width: 25,height: 25,),
              SizedBox(width: 5,),
              Text(I18nContent.suppliersSupportFoodbuyerPlatformTransactions.tr),
            ],
          )
             :const Center(
           child: Text('本公司不接受網上付款，請使用線下交易'),
         ),

          SizedBox(height: 15,),

          _orderDetailModel?.data?.online_payfor==1?Image.asset('images/ic_visa.png',width: 100,height: 100,)
              : SizedBox(),

          Padding(
            padding: EdgeInsets.only(left: 15,right: 15),
            child: MaterialButton(onPressed: (){

              if(_orderDetailModel!.data!.products!.isEmpty){
                BotToast.showText(text: '請添加訂單產品');
                return;
              }
              if(address_id == ''){
                BotToast.showText(text: '请添加一个收货地址');
                return;
              }

              requestDataWithOrderConfirm(widget.orderId);

            },color: kDTCloud700,elevation: 0,minWidth: Get.width - 25,
              height: 45,shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25))
              ),
              child: Text(I18nContent.createOrder.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  color: Colors.white
              ),),
            ),
          ),
        ],
      ),
    );
  }
}
