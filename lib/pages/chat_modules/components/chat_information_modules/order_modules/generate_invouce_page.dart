import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_buyer/lang/message.dart';

import '../../../../../services/dio_manager.dart';
import '../../../../../utils/event_utils.dart';
import '../../../../../utils/persisten_storage.dart';
import '../../../../../utils/websocket_kk.dart';
import 'add_order_page.dart';
import 'order_detail_model.dart';
import 'package:get/get.dart';
class GenerateInvoucePage extends StatefulWidget {

  var orderNo;
  var roomKey;
   GenerateInvoucePage(this.orderNo,this.roomKey,{Key? key}) : super(key: key);

  @override
  State<GenerateInvoucePage> createState() => _GenerateInvoucePageState();
}

class _GenerateInvoucePageState extends State<GenerateInvoucePage> {



  /// 订单详情
  OrderDetailModel? _orderDetailModel;
  requestDataWithOrderDetail()async{
    var params = {
      // 'order_id':orderId,
      'order_no':widget.orderNo.split(',')[0],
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
        'file_name':'${widget.orderNo},${_orderDetailModel?.data?.user_id}'
      };
      var json = jsonEncode(params);
      print(json);
      EventBusUtil.fire('');

      WebSocketUtility().sendMessage(json);
      Get.back();
    }
  }

  /// 修改金额
  requestDataWithUpdatePrice(var orderId,var postId,var price)async{
    var params = {
      'order_id':orderId,
      'post_id':postId,
      'price':price,
    };
    var json = await DioManager().kkRequest(Address.updatePrice,
        bodyParams:params);

    requestDataWithOrderDetail();

  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print('gengengen${widget.roomKey}');
    getType();
  }


  var  type ;
  getType()async{
    type = await PersistentStorage().getStorage('type');
    requestDataWithOrderDetail();
    setState(() {

    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(),
      body:  GestureDetector(
        onTap: (){
          print('object');
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: ListView(
          children: [
            Container(
              padding: EdgeInsets.only(left: 15,right: 15,top: 15,bottom: 15),
              // height: 130,
              // color: Colors.red,
              width: Get.width,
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
                        var supplierid = await PersistentStorage().getStorage('supplier_id');
                        print(_orderDetailModel?.data?.products);
                        var data = await Get.dialog(AddOrderPage(
                          supplierid,_orderDetailModel?.data?.orderId,));
                        //   _orderDetailModel?.data?.num));
                        if(data == 'refresh'){
                          requestDataWithOrderDetail();
                        }
                      },
                          icon: Image.asset('images/ic_order_add.png',
                            width: 25,height: 25,)),
                    ],
                  ),
                  Text('發票號碼 ${_orderDetailModel?.data?.orderNo}',
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.black,fontSize: 18
                    ),),
                  SizedBox(height: 15,),
                  Text('送货地址 ${_orderDetailModel?.data?.toAddr}',
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Colors.black,fontSize: 18
                    ),),
                ],
              ),
            ),

            Container(
              color: Colors.white,
              child: Row(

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
                            width: 45,
                            height: 45,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('${_orderDetailModel?.data?.products?[index].num}'),
                                _orderDetailModel?.data?.products?[index].unit==''||_orderDetailModel?.data?.products?[index].unit==null?
                                SizedBox():
                                Container(
                                  alignment: Alignment.centerLeft,
                                  width: 35,
                                  child: Text('(${_orderDetailModel?.data?.products?[index].unit??''})',
                                    overflow: TextOverflow.ellipsis,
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
                            alignment: Alignment.centerLeft,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(12)),
                                border: Border.all(
                                    color: kDTCloud700,
                                    width: 2
                                )
                            ),
                            width: 100,
                            height: 45,
                            child: TextField(
                              onTapOutside: (value){
                                requestDataWithUpdatePrice(_orderDetailModel?.data?.orderId,
                                    _orderDetailModel?.data?.products?[index].postId,
                                    _orderDetailModel?.data?.products?[index].priceTF.text);
                              },
                              onSubmitted: (value){
                                requestDataWithUpdatePrice(_orderDetailModel?.data?.orderId,
                                    _orderDetailModel?.data?.products?[index].postId,
                                    _orderDetailModel?.data?.products?[index].priceTF.text);
                              },
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$')),
                              ],
                              keyboardType: TextInputType.numberWithOptions(decimal: true),

                              controller: _orderDetailModel?.data?.products?[index].priceTF?..text =
                                  '${_orderDetailModel?.data?.products?[index].price??'0'}',
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                isCollapsed: true,
                                contentPadding: EdgeInsets.only(left: 15)
                              ),
                            )
                            // Text('${_orderDetailModel?.data?.products?[index].price??0}'),
                          ),
                        ),
                      ],
                    ),
                  );
                },itemCount: _orderDetailModel?.data?.products?.length??0,),
            ),
            SizedBox(height: 15,),
            Container(
              alignment: Alignment.centerRight,
              padding: EdgeInsets.only(right: 15),
              color: Colors.white,
              height: 60,
              child:Column(
                children: [
                  _orderDetailModel?.data?.promoCode==null?SizedBox():
                  Text('優惠碼 ${_orderDetailModel?.data?.promoCode??'暫無使用'}',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.black,fontSize: 22
                  ),),
                  _orderDetailModel?.data?.promoCash==null?SizedBox():
                  Text('折扣 ${_orderDetailModel?.data?.promoCash??''}',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.black,fontSize: 22
                  ),),
                ],
              ),
            ),

            SizedBox(height: 25,),
            Container(
              margin: EdgeInsets.only(left: 15,right: 15),
              color: kDTCloud500,
              height: 2,
              width:Get.width,
            ),
            SizedBox(height: 15,),

            Container(
              color: Colors.white,
              width: Get.width,
              height: 55,
              padding: EdgeInsets.only(right: 25),
              alignment: Alignment.centerRight,
              child: Text('${I18nContent.totalPrice.tr} ${_orderDetailModel?.data?.totalPrice??0}',
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 22
                ),),
            ),

            SizedBox(height: 15,),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: MaterialButton(onPressed: (){

                requestDataWithCreate(_orderDetailModel?.data?.orderId);

              },color: kDTCloud700,elevation: 0,minWidth: Get.width - 25,
                height: 45,shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25))
                ),
              child: Text('生成發票',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Colors.white
              ),),
              ),
            ),

            // Image.asset('images/ic_visa.png',width: 100,height: 100,)
          ],
        ),
      ),
    );
  }
}
