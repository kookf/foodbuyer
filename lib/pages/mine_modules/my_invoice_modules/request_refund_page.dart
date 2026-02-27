import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';

import '../../../common/foodbuyer_colors.dart';
import '../../../lang/message.dart';
class RequestRefundPage extends StatefulWidget {

  var orderId;
  var price;
  RequestRefundPage(this.orderId,this.price,{Key? key}) : super(key: key);

  @override
  State<RequestRefundPage> createState() => _RequestRefundPageState();
}

class _RequestRefundPageState extends State<RequestRefundPage> {


  List refundReason = [
    '未收到商品',
    '取消訂單',
    '價格調整',
    '其他',
  ];
  String? reasonStr = '選擇退款原因';

  TextEditingController tf2 = TextEditingController();
  TextEditingController tf3= TextEditingController();


  requestDataWithRefund()async{
    var params = {
      'order_id':widget.orderId,
      'refund_reason':reasonStr,
      'refund_price':tf2.text,
      'refund_remark':tf3.text,
    };
    var json = await DioManager().kkRequest(Address.refundCreate,
        bodyParams: params);
    if(json['code'] == 200){
      BotToast.showText(text: json['message']);
      Get.back(result: 'refresh');
    }else{
      BotToast.showText(text: json['message']);
    }
  }


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    tf2.text = '${widget.price}';
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(I18nContent.requestArefund.tr),),
      body: ListView(
        padding: EdgeInsets.all(15),
        children: [
          Row(
            children: [
              Text(I18nContent.reasonForReturn.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(

              ),),
            ],
          ),
          SizedBox(height: 5,),
          Row(
            children: [
              GestureDetector(
                onTap: ()async{
                var data = await  Get.bottomSheet(
                    Material(
                      type: MaterialType.card,
                      child: Container(
                        width: Get.width,
                        // height: 200,
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemBuilder: (context,index){
                          return GestureDetector(
                            onTap: (){
                              Get.back(result:refundReason[index]);
                            },
                            child: Container(
                              color: Colors.white,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(15),
                                    child: Container(
                                      child: Text('${refundReason[index]}'),
                                    ),
                                  ),

                                  Container(
                                    height: 0.1,
                                    width: Get.width,
                                    color: Colors.grey,
                                  )
                                ],
                              ),
                            ),
                          );
                        },itemCount: refundReason.length,),
                      ),
                    )
                  );
                if(data != null){
                  reasonStr = data;
                  setState(() {

                  });
                }},

                child: Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  width: Get.width-40,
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${reasonStr}',style: Theme.of(context).textTheme
                          .bodyLarge,),
                      SizedBox(width: 5,),
                      Image.asset('images/ic_data_down.png',width: 15,height: 15,)
                    ],
                  ),
                ),
              ),
              SizedBox(width: 5,),


            ],
          ),
          SizedBox(height: 15,),
          Text(I18nContent.refundAmount.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(
          ),),
          SizedBox(height: 5,),
          Row(
            children: [
              GestureDetector(
                onTap: (){
                  requestDataWithRefund();
                },
                child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.only(left: 15,right: 15),
                    width: Get.width-40,
                    height: 45,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                        border: Border.all(
                            color: kDTCloud700,
                            width: 2
                        )
                    ),
                    child:TextField(
                      controller: tf2,
                      decoration: const InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: false,
                          contentPadding: EdgeInsets.only(bottom: 5)
                      ),

                    )
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //   children: [
                  //     Text('123',style: Theme.of(context).textTheme
                  //         .bodyLarge,),
                  //     SizedBox(width: 5,),
                  //     Image.asset('images/ic_data_down.png',width: 15,height: 15,)
                  //   ],
                  // ),
                ),
              ),
              SizedBox(width: 5,),


            ],
          ),
          SizedBox(height: 15,),
          Text(I18nContent.remark.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(

          ),),
          SizedBox(height: 5,),

          Row(
            children: [
              GestureDetector(
                onTap: (){
                },
                child: Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  width: Get.width-40,
                  height: 100,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                      border: Border.all(
                          color: kDTCloud700,
                          width: 2
                      )
                  ),
                  child:TextField(
                    maxLines: 4,
                    controller: tf3,
                    decoration: const InputDecoration(
                        border: InputBorder.none,
                      hintText: '備註'
                    ),
                  ),
                ),
              ),
              SizedBox(width: 5,),


            ],
          ),

          SizedBox(height: 25,),

          Center(
            child: MaterialButton(onPressed: (){
              if(reasonStr == '選擇退款原因'){
                BotToast.showText(text: '選擇退款原因');
                return;
              }
              requestDataWithRefund();
            },color: kDTCloud700,shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(25))
            ),height: 50,minWidth: Get.width,
              child: Text(I18nContent.enterLabel.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                color: Colors.white
            ),),),
          )
        ],
      ),
    );
  }
}
