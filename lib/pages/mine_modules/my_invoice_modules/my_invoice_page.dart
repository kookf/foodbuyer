import 'package:bot_toast/bot_toast.dart';
import 'package:custom_date_range_picker/custom_date_range_picker.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/mine_modules/my_invoice_modules/my_invoice_model.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'my_invoice_detail_page.dart';
class MyInvoicePage extends StatefulWidget {
  const MyInvoicePage({Key? key}) : super(key: key);

  @override
  State<MyInvoicePage> createState() => _MyInvoicePageState();
}

class _MyInvoicePageState extends State<MyInvoicePage> {

  DateTime? startDate;
  DateTime? endDate;

  String ? starTimeStr;
  String ? endTimeStr;



  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    startDate = DateTime.now();
    endDate = DateTime.now().add(Duration(days: 30));

    var timeFormat = DateFormat("yyyy-MM-dd");
     starTimeStr = timeFormat.format(startDate!);
     endTimeStr = timeFormat.format(endDate!);

    requestDataWithBillList();
  }

  List dataArr = [];
  int page = 1;
  //
  // 0 订单未确认 1 订单已确认，待开发票
  // 11 已开发票 12 发票需更正 13 买家已确等待付款 14 发票已取消
  // 21 已支付 等待发货
  // 31 已发货 32 已签收
  // 41申请退款 42 退款中 43 退款成功 44 退款驳回
  requestDataWithBillList()async{
    var params = {
      'page':page,
      'page_size':2000,
      'start_day':starTimeStr,
      'end_day':endTimeStr,
    };
    var json = await DioManager().kkRequest(Address.billList,bodyParams: params);
    MyInvoiceModel model = MyInvoiceModel.fromJson(json);
    if(page == 1){
      dataArr.clear();
    }
    dataArr.addAll(model.data!.list!);
    setState(() {

    });
  }

  requestDataWithBillEmail()async{

    var params = {
      'start_day':starTimeStr,
      'end_day':endTimeStr,
      // 'order_id':orderId,
    };
    var json = await DioManager().kkRequest(Address.billEmail,bodyParams:params);

    BotToast.showText(text: json['message']);
  }
  /// 去發貨
  
  requestDataWithSend(var orderId)async{
    var params = {
      'order_id':orderId,
    };
    var json = await DioManager().kkRequest(Address.billDisPath,bodyParams: params);
    if(json['code'] == 200){
      BotToast.showText(text: json['message']);
    }else{
      BotToast.showText(text: json['message']);
    }
    requestDataWithBillList();
  }

  String orderStatueText(int index){
    MyInvoiceModelList model = dataArr[index];
    if(model.orderStatus == 0){
      return '訂單未確認';
    }else if(model.orderStatus == 1){
      return '訂單已確認，待開發票';
    }else if(model.orderStatus == 1){
      return '訂單已確認，待開發票';
    }else if(model.orderStatus == 11){
      return '已開發票';
    }else if(model.orderStatus == 12){
      return '發票需更正';
    }else if(model.orderStatus == 13){
      return '訂買家已確等，待付款';
    }else if(model.orderStatus == 14){
      return '發票已取消';
    } else if(model.orderStatus == 21){
      return '已支付 已確認訂單';
    }else if(model.orderStatus == 31){
      return '已發貨';
    }else if(model.orderStatus == 32){
      return '已簽收';
    }else if(model.orderStatus == 41){
      return '買家申請退款';
    }else if(model.orderStatus == 42){
      return '退款中';
    }else if(model.orderStatus == 43){
      return '退款成功';
    }else if(model.orderStatus == 44){
      return '退款駁回';
    }
    return '';
  }

  /// 取消发票
  requestDataWithCancel(var orderId)async{
    var params = {
      'order_id':orderId
    };
    var json = await DioManager().kkRequest(Address.billCancel,
    bodyParams: params
    );
    if(json['code'] == 200){
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.confirmedInvoice.tr),
      ),
      body:Column(
        children: [
          Container(
            height: 180,
            width: Get.width,
            color: kDTCloud100,
            child: Column(
              children: [
                SizedBox(height: 15,),
                Text(I18nContent.generateReports.tr,style: Theme.of(context).textTheme.titleLarge,),
                SizedBox(height: 15,),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: (){
                        showCustomDateRangePicker(
                          context,
                          dismissible: true,
                          minimumDate: DateTime.now().subtract(const Duration(days: 1000)),
                          maximumDate: DateTime.now().add(const Duration(days: 1000)),
                          // endDate: endDate,
                          // startDate: startDate,
                          backgroundColor: Colors.white,
                          primaryColor: kDTCloud700,
                          onApplyClick: (start, end) {
                            setState(() {
                              endDate = end;
                              startDate = start;
                            });
                            var timeFormat = DateFormat("yyyy-MM-dd");
                            starTimeStr = timeFormat.format(startDate!);
                            endTimeStr = timeFormat.format(endDate!);
                            print('object');
                            requestDataWithBillList();

                          },
                          onCancelClick: () {
                            setState(() {
                              endDate = null;
                              startDate = null;
                            });
                          },
                        );
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 150,
                        height: 45,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          border: Border.all(
                            color: kDTCloud700,
                            width: 2
                          )
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${starTimeStr}',style: Theme.of(context).textTheme
                              .bodyLarge,),
                            SizedBox(width: 5,),
                            Image.asset('images/ic_data_down.png',width: 15,height: 15,)
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 5,),
                    Container(
                      width: 8,
                      height: 2,
                      color: Colors.black,
                    ),
                    SizedBox(width: 5,),
                    GestureDetector(
                      onTap: (){
                        showCustomDateRangePicker(
                          context,
                          dismissible: true,
                          minimumDate: DateTime.now().subtract(const Duration(days: 30)),
                          maximumDate: DateTime.now().add(const Duration(days: 1000)),
                          // endDate: endDate,
                          // startDate: startDate,
                          backgroundColor: Colors.white,
                          primaryColor: kDTCloud700,
                          onApplyClick: (start, end) {
                            setState(() {
                              endDate = end;
                              startDate = start;
                            });
                            var timeFormat = DateFormat("yyyy-MM-dd");
                            starTimeStr = timeFormat.format(startDate!);
                            endTimeStr = timeFormat.format(endDate!);

                            print('object');
                            requestDataWithBillList();

                          },
                          onCancelClick: () {
                            setState(() {
                              endDate = null;
                              startDate = null;
                            });
                          },
                        );
                      },
                      child: Container(
                        alignment: Alignment.center,
                        width: 150,
                        height: 45,
                        decoration: BoxDecoration(
                            color: Colors.white,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                          border: Border.all(
                            color: kDTCloud700,
                            width: 2
                          )
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${endTimeStr}',
                              style: Theme.of(context).textTheme.bodyLarge,),
                            SizedBox(width: 5,),
                            Image.asset('images/ic_data_down.png',width: 15,height: 15,)
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 15,),

                MaterialButton(onPressed: (){
                  requestDataWithBillEmail();

                },color: kDTCloud700,
                elevation: 0,height: 40, shape: const RoundedRectangleBorder(
                        borderRadius:BorderRadius.all(Radius.circular(25))
                    ), child: Text(I18nContent.sendEmail.tr,style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  color: Colors.white
                ),),)
              ],
            ),
          ),
          Expanded(child:
         dataArr.isEmpty?NoDataPage(
           onTap: (){
             requestDataWithBillList();
           },
         ):
         EasyRefresh(
            onRefresh: ()async{
              page = 1;
              requestDataWithBillList();
            },
            child: ListView.builder(
              itemBuilder: (context,index){
                MyInvoiceModelList model = dataArr[index];
                return GestureDetector(
                  onTap: (){

                    Get.to(MyInvoiceDetailPage(model.orderNo));
                  },
                  child: Container(
                    color: Colors.transparent,
                    child:  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(15),
                          // height: 80,
                          width: Get.width,
                          color: Colors.white,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('發票單號:${model.orderNo}',style: Theme.of(context).textTheme.
                              titleLarge!.copyWith(fontWeight: FontWeight.w500),),

                              SizedBox(height: 15,),

                              Text('狀態:${orderStatueText(index)}'),

                              SizedBox(height: 15,),

                              Text('日期:${model.createdAt}'),

                              model.orderStatus==21?
                              GestureDetector(
                                onTap: (){
                                  requestDataWithSend(model.orderId);
                                },
                                child: Container(
                                  margin: EdgeInsets.only(left: 10,top: 15),
                                  padding: EdgeInsets.all(5),
                                  height: 35,
                                  width: 100,
                                  decoration: const BoxDecoration(
                                      color: kDTCloud700,
                                      borderRadius: BorderRadius.all(Radius.circular(25))
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(

                                    '去發貨',style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                      color: Colors.white
                                  ),),
                                ),
                              ):SizedBox()
                            ],
                          ),
                        ),

                        // Row(
                        //   children: [
                        //     GestureDetector(
                        //       onTap: (){
                        //         Get.defaultDialog(
                        //           title: '確定取消訂單',
                        //           content: Column(
                        //             children: [
                        //               Text('發票號碼'),
                        //               Text('${model.orderNo}'),
                        //             ],
                        //           ),
                        //           cancel: MaterialButton(onPressed: () {
                        //             requestDataWithCancel(model.orderId);
                        //             Get.back();
                        //           },
                        //             color: kDTCloud500,elevation: 0,shape: RoundedRectangleBorder(
                        //               borderRadius: BorderRadius.all(Radius.circular(20)),
                        //             ),minWidth: 100,child: Text(I18nContent.confirm.tr,style: Theme
                        //                 .of(context).textTheme.bodyLarge!.copyWith(
                        //               color: Colors.white,
                        //             ),),
                        //           ),
                        //           confirm:MaterialButton(onPressed: () {
                        //             Get.back();
                        //           },
                        //             color: Colors.red.shade200,elevation: 0,shape: RoundedRectangleBorder(
                        //               borderRadius: BorderRadius.all(Radius.circular(20)),
                        //             ),
                        //             minWidth: 120,child: Text(I18nContent.no.tr,style: Theme
                        //                 .of(context).textTheme.bodyLarge!.copyWith(
                        //               color: Colors.white,
                        //             ),),
                        //           ),
                        //         );
                        //       },
                        //       child: Container(
                        //         height: 35,
                        //         width: 100,
                        //         child: Text(orderStatueText(index),style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        //             fontSize: 12
                        //         ),),
                        //         decoration: const BoxDecoration(
                        //             color: Colors.greenAccent,
                        //             borderRadius: BorderRadius.all(Radius.circular(20))
                        //         ),
                        //         alignment: Alignment.center,
                        //       ),
                        //     ),
                        //     // SizedBox(width: 15,),
                        //     // Icon(Icons.arrow_forward_ios,size: 15,),
                        //   ],
                        // ),
                        Container(
                          height: 1,
                          color: Colors.grey.shade200,
                        )
                      ],
                    ),
                  ),
                );
              },
              itemCount: dataArr.length,),
          )),
        ],
      ),
    );
  }
}
