import 'package:bot_toast/bot_toast.dart';
import 'package:bubble_tab_indicator/bubble_tab_indicator.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/components/not_data_page.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/draft_order_page.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/order_model.dart';
import 'package:food_buyer/pages/chat_modules/components/chat_information_modules/order_modules/pay_order_page.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';
import '../../../../../lang/message.dart';
import 'order_detail_page.dart';
class OrderPage extends StatefulWidget {

   OrderPage({Key? key}) : super(key: key);

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> with TickerProviderStateMixin{


  List dataArr = [];
  int page = 1;
  var confirm_status = 0;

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

  /// 取消訂單
  requestDataWithCancel(var orderId)async{
    var params = {
      'order_id':orderId
    };
    var json = await DioManager().kkRequest(Address.orderDelete,
        bodyParams: params
    );
    if(json['code'] == 200){
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
    }
    requestDataWithList();
  }

  /// 签收
  requestDataWithComplete(var orderId)async{
    var params = {
      'order_id':orderId
    };
    var json = await DioManager().kkRequest(Address.billComplete,
        bodyParams: params
    );
    if(json['code'] == 200){
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
      requestDataWithList();
    }
    requestDataWithList();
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
    tabController = TabController(length: _tabs.length, vsync: this);
    getType();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.orderList.tr),
      ),
      body:
      EasyRefresh(
        child: Column(
          children: [
            Container(
              height: 45,
              child: buildTabBar(),
            ),

             Expanded(child:

             dataArr.length==0?
             NoDataPage(
               onTap: (){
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
                    if(model.orderStatus == 0){
                      // Get.to(OrderDetailPage(model.orderNo,type: 0,));
                      Get.to(DraftOrderPage(orderId: model.orderId,orderNo: model.orderNo,));
                    }else{
                      Get.to(OrderDetailPage(model.orderNo));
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
                        model.orderStatus==0?
                        GestureDetector(
                          onTap: (){
                            Get.defaultDialog(
                              title: '確定取消訂單',
                              content: Column(
                                children: [
                                  Text('發票號碼'),
                                  Text('${model.orderNo}'),
                                ],
                              ),
                              cancel: MaterialButton(onPressed: () {
                                requestDataWithCancel(model.orderId);
                                Get.back();
                              },
                                color: kDTCloud500,elevation: 0,shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(20)),
                                ),minWidth: 100,child: Text(I18nContent.confirm.tr,style: Theme
                                    .of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.white,
                                ),),
                              ),
                              confirm:MaterialButton(onPressed: () {
                                Get.back();
                              },
                                color: Colors.red.shade200,elevation: 0,shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(20)),
                                ),
                                minWidth: 120,child: Text(I18nContent.no.tr,style: Theme
                                    .of(context).textTheme.bodyLarge!.copyWith(
                                  color: Colors.white,
                                ),),
                              ),
                            );
                            // requestDataWithCancel(model.orderId);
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
                              I18nContent.cancelOrder.tr,style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: Colors.white
                            ),),
                          ),
                        ):
                        SizedBox(),


                        model.orderStatus==13?
                        GestureDetector(
                          onTap: (){

                            Get.to(PayOrderPage(model.orderNo,model.room_key));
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

                              '去付款',style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: Colors.white
                            ),),
                          ),
                        ):
                        SizedBox(),

                        model.orderStatus==31?
                        GestureDetector(
                          onTap: (){
                            requestDataWithComplete(model.orderId);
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
                              '簽收',style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                color: Colors.white
                            ),),
                          ),
                        ):
                        SizedBox(),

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
      ),
    );
  }
  List _tabs = [I18nContent.draft.tr,I18nContent.confirmOrder.tr];
  TabController? tabController;
  var cateId = 0;
  Widget buildTabBar() {
    return Container(
      width: Get.width,
      margin: const EdgeInsets.only(left: 5),
      child: TabBar(
        onTap: (index){
          // page = 1;
          print(index);

          confirm_status = index;

          requestDataWithList();
        },
        indicatorSize: TabBarIndicatorSize.label,
        // indicator: const BubbleTabIndicator(
        //     indicatorHeight: 45.0,
        //     indicatorColor: kDTCloud700,
        //     tabBarIndicatorSize: TabBarIndicatorSize.tab,
        //     // Other flags
        //     // indicatorRadius: 8,
        //     // insets: EdgeInsets.all(1),
        //     // padding: EdgeInsets.all(15)
        // ),
        //
        indicatorColor: kDTCloud700,
        isScrollable: false,
        labelStyle: const TextStyle(
            fontWeight: FontWeight.w500, fontSize: 18,
            color: Colors.white),
        unselectedLabelStyle:
        const TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
        unselectedLabelColor: Colors.black,
        labelColor: kDTCloud700,
        // tabs: _tabs.map((String name) => Tab(text: name)).toList(),
        tabs: _tabs.map((e) => Tab(text: e,)).toList(),
        controller: tabController,
      ),
    );
  }

  String orderStatueText(int index){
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
      return '申請退款，等待處理';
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
