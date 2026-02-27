import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/mine_modules/my_invoice_modules/request_refund_page.dart';
import '../../../services/dio_manager.dart';
import '../../../utils/persisten_storage.dart';
import '../../chat_modules/components/chat_information_modules/order_modules/order_detail_model.dart';
import 'package:get/get.dart';

class MyInvoiceDetailPage extends StatefulWidget {

  var orderNo;
  MyInvoiceDetailPage(this.orderNo,{Key? key}) : super(key: key);

  @override
  State<MyInvoiceDetailPage> createState() => _MyInvoiceDetailPageState();
}

class _MyInvoiceDetailPageState extends State<MyInvoiceDetailPage> {


  /// 订单详情
  OrderDetailModel? _orderDetailModel;
  requestDataWithOrderDetail(String orderNo)async{

    var supplier;
    if(roomSupplier == 1){
      supplier = 0;
    }else{
      supplier = 1;
    }

    var params = {
      // 'order_id':orderId,
      'order_no':orderNo.split(',')[0],
      'supplier':supplier
    };
    var json = await DioManager().kkRequest(Address.orderDetail,bodyParams:params);

    OrderDetailModel model = OrderDetailModel.fromJson(json);

    _orderDetailModel  = model;

    setState(() {

    });

    print('json ====== ${json}');
    print('${Address.storage}/${_orderDetailModel?.data?.supplier?[0]['logo']}',);

  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getType();
  }

  var  type ;
  var  roomSupplier ;

  // var  avatar ;
  getType()async{
    type = await PersistentStorage().getStorage('type');
    roomSupplier = await PersistentStorage().getStorage('roomSupplier');
    // avatar = await PersistentStorage().getStorage('avatar');
    requestDataWithOrderDetail(widget.orderNo);

  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.invoiceDetail.tr),
      ),
      body: ListView(
        // crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.only(left: 15,right: 15),
            color: Colors.white,
            width: Get.width,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              // crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 15),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(5)),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: CachedNetworkImage(
                      width: 65,height: 65,
                      imageUrl: '${Address.storage}/${_orderDetailModel?.data?.supplier?[0]['logo']}',
                      fit: BoxFit.cover,
                      progressIndicatorBuilder:
                          (context, url, downloadProgress) =>
                          Center(
                            child: CircularProgressIndicator(
                                value: downloadProgress.progress,),
                          ),
                      errorWidget: (context, url, error) =>
                      const Icon(Icons.error,),
                    ),
                  )
                  // Image.asset('images/ic_log.png',width: 65,height: 65,),
                ),
                Container(
                  // height: 65,
                  width: 210,
                  // color: Colors.redAccent,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(left: 25,right: 25),
                  child:Text('${I18nContent.invoiceNumber.tr} ${_orderDetailModel?.data?.orderNo??''}',
                    style: Theme.of(context).textTheme.bodyLarge,maxLines: 2,),
                ),
              ],
            ),
          ),


          Container(
            // color: Colors.redAccent,
            // height: 55,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  // color: Colors.yellowAccent,
                  height: 65,
                  width: 65,
                ),
                Container(
                  width: 210,
                  padding: const EdgeInsets.only(left: 10,right: 25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${_orderDetailModel?.data?.fromName??''}',style: Theme.of(context).textTheme.bodyLarge,),
                      Text('${_orderDetailModel?.data?.fromAddr??''}',style: Theme.of(context).textTheme.bodyLarge,),
                      // Text('牛頭角道300-302號',style: Theme.of(context).textTheme.bodyLarge,),

                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 5,),

          Container(
            color: Colors.white,
            // width: Get.width - 300,
            // height: 45,
            padding: EdgeInsets.only(left: 25,right: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('送貨地址：',style: Theme.of(context).textTheme.bodyLarge,),
                const SizedBox(height: 5,),
                Text('${_orderDetailModel?.data?.toName??''}',style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                  fontSize: 20,fontWeight: FontWeight.w700
                ),),
                const SizedBox(height: 5,),
                Container(
                  width: Get.width - 150,
                  child: Text('${_orderDetailModel?.data?.toAddr??''}',
                    style: Theme.of(context).textTheme.bodyLarge,maxLines: 2,),
                ),
              ],
            ),
          ),
          // Container(
          //   color: Colors.white,
          //   padding: EdgeInsets.only(left: 25,right: 25),
          //   child: Row(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     mainAxisAlignment: MainAxisAlignment.start,
          //     children: [
          //       Text('收貨地址：',style: Theme.of(context).textTheme.bodyLarge,),
          //       Container(
          //           width: Get.width - 150,
          //           child: Text('${_orderDetailModel?.data?.toAddr}',
          //             style: Theme.of(context).textTheme.bodyLarge,maxLines: 2,)),
          //     ],
          //   ),
          // ),

          const SizedBox(height: 35,),
          Container(
            // padding: EdgeInsets.only(left: 25,right: 25),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                    flex: 5,
                    child: Container(
                      padding: const EdgeInsets.only(left: 25),
                      alignment: Alignment.centerLeft,

                        child: Text(I18nContent.product.tr,style: Theme.of(context).textTheme.bodyLarge,))),
                Expanded(
                    flex: 2,
                    child: Container(
                      alignment: Alignment.center,

                        child: Text(I18nContent.num.tr,style: Theme.of(context).textTheme.bodyLarge))),
                Expanded(
                  flex: 3,
                  child: Container(
                    alignment: Alignment.center,

                      child: Text(I18nContent.sum.tr,style: Theme.of(context).textTheme.bodyLarge)),),

              ],
            ),
          ),
          Container(
            // height: 150,
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context,index){
                return Container(
                  margin: const EdgeInsets.only(top: 15),
                  child: Row(
                    // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                       flex: 5,
                        child: Container(
                          padding: const EdgeInsets.only(left: 25),
                          color: Colors.white,
                          alignment: Alignment.centerLeft,
                          child:
                          Text('${_orderDetailModel?.data?.products?[index].title}',
                          overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),

                      Expanded(
                        flex: 2,
                        child: Container(
                          color: Colors.white,
                          alignment: Alignment.center,
                          // height: 45,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${_orderDetailModel?.data?.products?[index].num}'),
                              _orderDetailModel?.data?.products?[index].unit==''||_orderDetailModel?.data?.products?[index].unit==null?
                                  SizedBox():Text('(${_orderDetailModel?.data?.products?[index].unit??''})')
                            ],
                          )
                          // Text('${_orderDetailModel?.data?.products?[index].num??''}(${_orderDetailModel?.data?.products?[index].unit??''})'),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Container(
                          color: Colors.white,
                          alignment: Alignment.center,
                          // height: 45,
                          child: Text('${_orderDetailModel?.data?.products?[index].price??0}',
                          overflow: TextOverflow.ellipsis,maxLines: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },itemCount: _orderDetailModel?.data?.products?.length??0,),
          ),

          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 15),
            color: Colors.white,
            height: 60,
            child:Column(
              children: [
                _orderDetailModel?.data?.promoCode==null?const SizedBox():
                Text('優惠碼 ${_orderDetailModel?.data?.promoCode??'暫無'}',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 22
                ),),
                _orderDetailModel?.data?.promoCash==null?const SizedBox():
                Text('折扣 ${_orderDetailModel?.data?.promoCash??'暫無'}',style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.black,fontSize: 22
                ),),
              ],
            ),
          ),

          Container(
            margin: EdgeInsets.only(left: 15,right: 15),
            color: kDTCloud700,
            height: 1,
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

          Container(
            padding: const EdgeInsets.only(left: 15),
            child: Text('${I18nContent.termsAndConditions.tr}:',style: Theme.of(context).textTheme.bodyLarge,),
          ),

          Container(
            padding: const EdgeInsets.only(left: 16,right: 15),
            child: Text('${_orderDetailModel?.data?.term??''}',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(

              ),),
          ),


         type==3?const SizedBox():
         TextButton(onPressed: (){
            Get.to(RequestRefundPage(_orderDetailModel?.data?.orderId,
            _orderDetailModel?.data?.totalPrice
            ));
          }, child: Text(I18nContent.requestArefund.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: kDTCloud700
          ),))
        ],
      ),
    );
  }
}
