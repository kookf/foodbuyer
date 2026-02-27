import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';

import '../../../../../services/dio_manager.dart';
import '../../../../../utils/persisten_storage.dart';
import '../../../../../utils/websocket_kk.dart';
import 'add_order_page.dart';
import 'order_detail_model.dart';
import 'package:get/get.dart';
class UpdataOrderPage extends StatefulWidget {

  var orderNo;
  var roomKey;
  UpdataOrderPage(this.orderNo,this.roomKey,
      {Key? key}) : super(key: key);

  @override
  State<UpdataOrderPage> createState() => _UpdataOrderPageState();
}

class _UpdataOrderPageState extends State<UpdataOrderPage> {

  bool isCheck = true;

  /// 订单详情
  OrderDetailModel? _orderDetailModel;
  requestDataWithOrderDetail(var orderno)async{
    var params = {
      // 'order_id':orderId,
      'order_no':orderno,
      'supplier':type ==3?1:0,
    };
    var json = await DioManager().kkRequest(Address.orderDetail,bodyParams:params);

    OrderDetailModel model = OrderDetailModel.fromJson(json);

    _orderDetailModel  = model;

    setState(() {

    });

    print('json ====== ${json}');
  }
  /// 創建發票
  requestDataWithCreate(var orderId)async{
    var params = {
      'order_id':orderId
    };
    var json = await DioManager().kkRequest(Address.billCreate,bodyParams: params);
    if(json['code'] == 200){
      var params = {
        'room_key': widget.roomKey,
        'msg': 'bill_confirm',
        'type': 6,
        'file_name':'${widget.orderNo}'
      };
      var json = jsonEncode(params);
      print(json);

      WebSocketUtility().sendMessage(json);
      Get.back();
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    getType();
  }

  var  type ;
  getType()async{
    type = await PersistentStorage().getStorage('type');
    requestDataWithOrderDetail(widget.orderNo);
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('更正訂單'),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.only(left: 30,right: 15,top: 15),
            height: 150,
            color: Colors.white,
            child: Column(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('修改訂單產品',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.black,fontSize: 22
                    ),),
                    IconButton(onPressed: ()async{
                      var supplierid = await PersistentStorage().getStorage('supplier_id');
                      print(_orderDetailModel?.data?.products);
                      var data = await Get.dialog(AddOrderPage(
                        supplierid,_orderDetailModel?.data?.orderId,));
                      //   _orderDetailModel?.data?.num));
                      if(data == 'refresh'){
                        requestDataWithOrderDetail(_orderDetailModel?.data?.orderNo);
                      }

                    },
                        icon: Image.asset('images/ic_order_add.png',
                          width: 25,height: 25,)),
                  ],
                ),
                Text('訂單編號: ${_orderDetailModel?.data?.orderNo??'暫無'}',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.black,fontSize: 22
                  ),),
              ],
            ),
          ),

          Container(
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('產品名稱',style: Theme.of(context).textTheme.bodyLarge,),
                Text('數量',style: Theme.of(context).textTheme.bodyLarge),
                Text('金額',style: Theme.of(context).textTheme.bodyLarge),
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
                      Container(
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
                        child: Text('${_orderDetailModel?.data?.products?[index].title}'),
                      ),

                      Container(
                        margin: EdgeInsets.only(left: 5),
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
                            _orderDetailModel?.data?.products?[index].unit==''||_orderDetailModel?.data?.products?[index].unit==null?
                            SizedBox():
                            Text('${_orderDetailModel?.data?.products?[index].unit}'),
                          ],
                        )
                      ),

                      Container(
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
                    ],
                  ),
                );
              },itemCount: _orderDetailModel?.data?.products?.length??0,),
          ),


          Container(
            margin: EdgeInsets.only(left: 15,right: 15),
            color: kDTCloud500,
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


          GestureDetector(
            onTap: (){

            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                isCheck==true? Image.asset('images/ic_or_check.png',width: 25,height: 25,):
                SizedBox(),
                SizedBox(width: 5,),
                Text('供應商支持Foodbuyer平台交易'),
              ],
            ),
          ),
          SizedBox(height: 15,),

          MaterialButton(onPressed: (){

            requestDataWithCreate(_orderDetailModel?.data?.orderId);

          },color: kDTCloud700,elevation: 0,minWidth: Get.width - 25,
            height: 45,shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(25))
            ),
            child: Text('生成發票',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Colors.white
            ),),
          ),

          // Image.asset('images/ic_visa.png',width: 100,height: 100,)
        ],
      ),
    );
  }
}
