import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:food_buyer/utils/persisten_storage.dart';
import 'package:get/get.dart';
import '../../../../../common/foodbuyer_colors.dart';
import '../../../../login_modules/select_region_modules/select_region_detail_page.dart';

class MyAddressPage extends StatefulWidget {

  var type;

   MyAddressPage(this.type,
      {Key? key}) : super(key: key);

  @override
  State<MyAddressPage> createState() => _MyAddressPageState();
}

class _MyAddressPageState extends State<MyAddressPage> {

  bool isEdit = false;

  TextEditingController address2TF = TextEditingController();
  TextEditingController address3TF = TextEditingController();

  String address1 = '';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    print(widget.type);
    requestDataWithAddress();
  }

  /// 获取地址
  requestDataWithAddress()async{
    var json = await DioManager().kkRequest(
        widget.type==3?
        Address.addressSaler:Address.addressBuyer);

    address1 = json['data']['addr1'];
    address2TF.text = json['data']['addr2'];
    address3TF.text = json['data']['addr3'];
    setState(() {

    });
  }
  /// 修改地址
  requestDataWithUpdateAddress(var a1,var a2,var a3)async{
    var params = {
      'addr1':a1,
      'addr2':a2,
      'addr3':a3,
    };
    var json = await DioManager().kkRequest(
        widget.type==3?
        Address.addressUpdateSaler:
        Address.addressUpdateBuyer,
        bodyParams: params);

    if(json['code']== 200){
      BotToast.showText(text: I18nContent.updateSuccessfully.tr);
    }
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type ==3?
          I18nContent.companyAddress.tr:I18nContent.myAddress.tr,
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
        ),),
      ),
      body: ListView(
        padding: const EdgeInsets.only(left: 25,right: 45,top: 15),
        children: [
          Row(
            children: [
              Text(I18nContent.companyAddress.tr,style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                fontSize: 22
              ),),
              IconButton(onPressed: (){

              }, icon: Image.asset('images/ic_edit_address.png',
              width: 25,height: 25,))
            ],
          ),

          Row(

            children: [
              GestureDetector(
                onTap: ()async{
                 var data = await Get.to(SelectCountryDetailPage());
                 address1 = data;
                 setState(() {

                 });
                 print(data);
                },
                child: Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  width: Get.width-80,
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
                      Text('${address1}',style: Theme.of(context).textTheme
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
          Row(

            children: [
              GestureDetector(
                onTap: (){
                },
                child: Container(
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.only(left: 15,right: 15),
                  width: Get.width-80,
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
                    controller: address2TF,
                    decoration: InputDecoration(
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
          Row(

            children: [
              GestureDetector(
                onTap: (){
                },
                child: Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  width: Get.width-80,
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
                    controller: address3TF,
                    decoration: InputDecoration(
                      border: InputBorder.none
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

              requestDataWithUpdateAddress(address1, address2TF.text,
                  address3TF.text);

            },color: kDTCloud700,shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(25))
            ),height: 50,minWidth: Get.width,child: Text(I18nContent.enterLabel.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: Colors.white
            ),),),
          )
        ],
      ),

    );
  }
}
