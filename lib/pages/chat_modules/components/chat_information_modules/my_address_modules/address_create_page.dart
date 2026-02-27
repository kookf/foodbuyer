import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';

import '../../../../../lang/message.dart';
import '../../../../login_modules/select_region_modules/select_region_detail_page.dart';
class AddressCreatePage extends StatefulWidget {

  var add1;
  var add2;
  var add3;
  var isDefault;
  var addressId;
  var type;  /// 0修改地址页面，1是新增地址页面

   AddressCreatePage({this.add1,
    this.add2,this.add3,this.isDefault,this.type,
     this.addressId,
    Key? key}) : super(key: key);

  @override
  State<AddressCreatePage> createState() => _AddressCreatePageState();
}

class _AddressCreatePageState extends State<AddressCreatePage> {

  bool isEdit = false;

  TextEditingController address2TF = TextEditingController();
  TextEditingController address3TF = TextEditingController();

  String address1 = '';

  int isDefault = 0;
  /// 新增
  requestDataWithAdd(var a1,var a2,var a3)async{

    var params = {
      'is_default':isDefault,
      'addr1':a1,
      'addr2':a2,
      'addr3':a3,
    };

    var json = await DioManager().kkRequest(Address.addressCreate, bodyParams: params);
    if(json['code'] == 200){
      Get.back(result: 'refresh');
    }
  }

  /// 新增
  requestDataWithUpAdd(var a1,var a2,var a3)async{

    var params = {
      'id':widget.addressId,
      'is_default':isDefault,
      'addr1':a1,
      'addr2':a2,
      'addr3':a3,
    };

    var json = await DioManager().kkRequest(Address.addressUpdate,
        bodyParams: params);
    if(json['code'] == 200){
      Get.back(result: 'refresh');
    }
  }

  /// 删除
  requestDataWithDelete(var id)async{
    var params = {
      'id':id
    };
    var json = await DioManager().kkRequest(Address.addressDelete,
        bodyParams: params);
    if(json['code'] == 200){
      Get.back(result: 'refresh');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    address1 = widget.add1??'';
    address2TF.text = widget.add2??'';
    address3TF.text = widget.add3??'';
    isDefault = widget.isDefault??0;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.insterAddress.tr),
        actions: [
        widget.type ==0?TextButton(onPressed: (){

          requestDataWithDelete(widget.addressId);

          }, child: Text(I18nContent.delete.tr,style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: Colors.redAccent
          ),)):SizedBox(),

        ],
      ),
      body: ListView(
        padding: EdgeInsets.only(left: 25,right: 45,top: 15),
        children: [
          Row(
            children: [
              Text(I18nContent.insterAddress.tr,style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                  fontSize: 22
              ),),

            ],
          ),
          SizedBox(height: 15,),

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


          Container(
            child: Row(
              children: [
                GestureDetector(
                  onTap: (){
                    if(isDefault == 1){
                      isDefault = 0;
                    }else{
                      isDefault = 1;
                    }
                    setState(() {

                    });
                  },
                  child: isDefault==1?
                  Image.asset('images/ic_checked.png',width: 20,height: 20,
                    color: kDTCloud700,):
                  Image.asset('images/ic_check.png',width: 20,height: 20,),
                ),
                SizedBox(width: 5,),
                Text(I18nContent.setAsDefaultAddress.tr),
              ],
            ),
          ),
          SizedBox(height: 25,),

          Center(
            child: MaterialButton(onPressed: (){

              if(address1.isEmpty||address2TF.text.isEmpty){
                BotToast.showText(text: '请输入地址信息');
                return;
              }

              if(widget.type == 0){
                requestDataWithUpAdd(address1, address2TF.text, address3TF.text);
              }else{
                requestDataWithAdd(address1, address2TF.text, address3TF.text);
              }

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
