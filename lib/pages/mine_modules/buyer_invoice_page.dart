import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:get/get.dart';

import '../../services/dio_manager.dart';
import '../../utils/persisten_storage.dart';
import '../chat_modules/components/chat_information_modules/order_modules/draft_order_page.dart';
import '../chat_modules/components/chat_information_modules/order_modules/order_detail_page.dart';
import '../chat_modules/components/chat_information_modules/order_modules/order_model.dart';
import 'my_invoice_modules/my_invoice_detail_page.dart';
class BuyerInvoicePage extends StatefulWidget {
  const BuyerInvoicePage({Key? key}) : super(key: key);

  @override
  State<BuyerInvoicePage> createState() => _BuyerInvoicePageState();
}

class _BuyerInvoicePageState extends State<BuyerInvoicePage> {

  List dataArr = [];
  int page = 1;
  var confirm_status = 1;

  /// 獲取訂單列表
  requestDataWithList()async{
    var params = {
      'page':page,
      'page_size':200,
      'confirm_status':confirm_status, // 0草稿，1已確認訂單
      'supplier':type==3?1:0
    };
    var json = await DioManager().kkRequest(Address.orderList,bodyParams: params);

    OrderModel model = OrderModel.fromJson(json);

    if(page == 1){
      dataArr.clear();
    }
    dataArr.addAll(model.data!.list!);

    setState(() {

    });
  }
  var type;
  getType()async{
    type = await PersistentStorage().getStorage('type');
    requestDataWithList();
    setState(() {

    });
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getType();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.myInvoice.tr),
      ),
      body: Column(
        children: [
          Expanded(
              child: dataArr.isEmpty?NoDataPage(
                onTap: (){
                  page = 1;
                  requestDataWithList();
                },
              ): EasyRefresh(
              onRefresh: ()async{
                requestDataWithList();
              },
              child: ListView.builder(
                itemBuilder: (context,index){

                  OrderModelList model = dataArr[index];

                  return GestureDetector(
                    onTap: (){
                      if(model.orderStatus == 32||model.orderStatus == 31||model.orderStatus == 21){
                        Get.to(MyInvoiceDetailPage(model.orderNo));
                      }
                    },
                    child: Container(
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 15,),
                          Container(
                            padding: EdgeInsets.only(left: 15,right: 15),
                            // height: 80,
                            child: Text('訂單號碼：${model.orderNo}',style: Theme.of(context).textTheme.
                            titleLarge!.copyWith(fontWeight: FontWeight.w500),),
                          ),
                          SizedBox(height: 15,),
                          Container(
                              padding: EdgeInsets.only(left: 15),
                              child: Text('日期：${model.createdAt}')),
                          SizedBox(height: 15,),

                          Container(
                              padding: EdgeInsets.only(left: 15),
                              child: Text('狀態：${orderStatueText(index)}')),

                          SizedBox(height: 15,),
                          Container(
                            height: 1,
                            color: Colors.grey.shade200,
                          ),
                        ],
                      ),
                    ),
                  );
                },
                itemCount: dataArr.length,))),
        ],
      ),
    );
  }String orderStatueText(int index){
    OrderModelList model = dataArr[index];
    if(model.orderStatus == 0){
      return '草稿';
    }else if(model.orderStatus == 1){
      return '訂單已確認，待開發票';
    }else if(model.orderStatus == 1){
      return '訂單已確認，待開發票';
    }else if(model.orderStatus == 11){
      return '已開發票';
    }else if(model.orderStatus == 12){
      return '發票需更正';
    }else if(model.orderStatus == 13){
      return '已確認訂單，等待付款';
    }else if(model.orderStatus == 14){
      return '發票已取消';
    } else if(model.orderStatus == 21){
      return '已支付 已確認訂單';
    }else if(model.orderStatus == 31){
      return '已發貨,等待簽收';
    }else if(model.orderStatus == 32){
      return '已簽收';
    }else if(model.orderStatus == 41){
      return '申請退款';
    }else if(model.orderStatus == 42){
      return '退款中';
    }else if(model.orderStatus == 43){
      return '退款成功';
    }else if(model.orderStatus == 44){
      return '退款駁回';
    }
    return '';
  }
}
