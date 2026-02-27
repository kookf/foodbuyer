import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:food_buyer/lang/message.dart';
import 'package:food_buyer/pages/login_modules/cate_modules/cate_page.dart';
import 'package:food_buyer/services/address.dart';
import 'package:food_buyer/services/dio_manager.dart';
import 'package:get/get.dart';

import '../../common/foodbuyer_colors.dart';
import '../../utils/persisten_storage.dart';
import '../login_modules/cate_modules/cate_company_page.dart';
import '../login_modules/select_region_modules/city_page.dart';
import '../login_modules/select_region_modules/select_region_detail_page.dart';
class NotificationPage extends StatefulWidget {
  const NotificationPage({Key? key}) : super(key: key);

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {

  String cityName = I18nContent.selectCity.tr;
  String region = 'Hong Kong';
  List? type_ids;
  String cate_name = '';
  String cate_ids = '';

  String userType = '用戶類型';

  List? cateArr;

  var city_pid;
  var city_cid;
  var city_id;
  var location_id = 1;
  requestDataWithSend()async{
    var params = {
      'title':_titleController.text,
      'body':_bodyController.text,
      'city_pid': city_pid,
      'city_cid':city_cid,
      'city_id': city_id,
      'location_id':location_id,
      'cate_ids':cate_ids,
      'type_ids':type_ids!.join(','),
      'company_cates': cateArr!.join(','),

    };

    var json = await DioManager().kkRequest(Address.supplierCreateAd,bodyParams:params);
    if(json['code'] == 200){
      BotToast.showText(text: json['message']);

      Get.back();
    }else{
      BotToast.showText(text: json['message']);
    }

  }

  bool openNotification = true;

  TextEditingController _titleController = TextEditingController();
  TextEditingController _bodyController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(I18nContent.promotionNotification.tr),
      ),
      body: ListView(
        padding: EdgeInsets.all(15),
        children: [

          Center(
            child: Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                  border: Border.all(color: kDTCloudGray,width: 1),
                  borderRadius: BorderRadius.all(Radius.circular(8))
              ),
              alignment: Alignment.centerLeft,
              width: Get.width-25,
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      // region == 'Hong Kong'?Image.asset('images/ic_hongkong.png',width: 35,
                      //   height: 35,
                      // ):region == 'Macao'?Image.asset('images/ic_macao.png',width: 35,
                      //   height: 35,):Image.asset('images/ic_china.png',width: 35,height: 35,),
                      // const SizedBox(width: 5,),
                      Text(region),
                    ],
                  ),
                  TextButton(onPressed: ()async{

                    var data = await Get.to(SelectCountryDetailPage());

                    // if(data == 1){
                    //   region = 'Hong Kong';
                    // }else if(data == 2){
                    //   region = 'Macao';
                    // }else if(data == 3){
                    //   region = 'Chinese Mainland';
                    // }
                    region = data;
                    location_id = await PersistentStorage().getStorage('region');
                    print('region ======= ${region}');
                    print('location ======= ${location_id}');

                    // if(data == 1){
                    //   region = 'Hong Kong';
                    // }else if(data == 2){
                    //   region = 'Macao';
                    // }else if(data == 3){
                    //   region = 'China';
                    // }
                    //
                    // location_id = data;

                    setState(() {

                    });
                  }, child: Text(I18nContent.change.tr))
                ],
              ),

            ),
          ),

          // region=='China'? Container(
          //   padding: const EdgeInsets.only(left: 30),
          //   child: Text(I18nContent.selectCity.tr),
          // ):SizedBox(),
          SizedBox(height: 15,),
          location_id==3? const SizedBox(height: 5,):SizedBox(),

          location_id==3? Center(
            child: Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                  border: Border.all(color: kDTCloudGray,width: 1),
                  borderRadius: BorderRadius.all(Radius.circular(8))
              ),
              alignment: Alignment.centerLeft,
              width: Get.width-25,
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
// 123123
                  Text(cityName),

                  TextButton(onPressed: ()async{
                    var data = await Get.to(CityPage());
                    if(data != null){
                      print('=============== ${data}');
                      cityName = data['cityName'];
                      city_pid = data['cityPid'];
                      city_cid = data['cityId'];
                      city_id = data['id'];
                    }
                    setState(() {

                    });
                  }, child: Text(I18nContent.change.tr))
                ],
              ),

            ),
          ):SizedBox(),

          ListTile(
            contentPadding: EdgeInsets.all(0),
            onTap: ()async{
             var data = await Get.to(TypePage());
             if(data != null){
                 type_ids = data['typIds'];
                 userType = data['typName'].join(',');

                 print('type_ids ====== ${type_ids}');
                 setState(() {

                 });
             }
             // var data = await Get.to(CatePage(2));
             // if(data != null){
             //   print(data);
             //   cate_ids = data['cate'].join(',');
             //   cate_name = data['name'].join(',');
             //   print(data['name'].join(','));
             //   setState(() {
             //
             //   });
             // }
            },
            title: Text(userType),
            trailing: Icon(Icons.arrow_forward_ios,size: 15,),
          ),
          ListTile(
            contentPadding: EdgeInsets.all(0),
            onTap: ()async{

              if(type_ids?[0] == 1){
                var data = await Get.to(CatePage(2));
                if(data != null){
                  print(data);
                  // cate_ids = data['cate'].join(',');

                  cate_name = data['name'].join(',');
                  cateArr = data['cate'];
                  print(data['name'].join(','));
                }
              }else{
                var data = await Get.to(CateCompanyPage(1));
                if(data != null){
                  print(data);
                  cateArr = data;
                }
              }
              setState(() {

              });
            },
            title: Text(I18nContent.selectBusinessType.tr),
            trailing: Icon(Icons.arrow_forward_ios,size: 15,),
          ),

         cate_name ==''?SizedBox():
         Text('${I18nContent.pushCategory.tr}:${cate_name}'),
          Container(
            height: 45,
            child: TextField(
              controller: _titleController,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w500,
              ),
              decoration:  InputDecoration(
                  border: InputBorder.none,
                  hintText: I18nContent.title.tr,
                  errorBorder: InputBorder.none
              ),
            ),
          ),

          Container(
            height: 0.5,
            color: kDTCloudGray,
          ),
          Container(
            padding: EdgeInsets.only(bottom: 5,right: 5),
            height: 100,
            child: TextField(
              maxLength: 20,
              controller: _bodyController,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: I18nContent.content.tr,
              ),
              maxLines: 5,
            ),
          ),
          Container(
            height: 0.5,
            color: kDTCloudGray,
          ),

          SizedBox(height: 55,),
          MaterialButton(onPressed: (){

            // if(cate_ids == ''){
            //   BotToast.showText(text: '請選擇一個類別');
            //   return;
            // }
            if(type_ids == null){
              BotToast.showText(text: '請選擇用戶類型');
              return;
            }
            if(cateArr ==null){
              BotToast.showText(text: '請選擇類型');
              return;
            }

            requestDataWithSend();

          },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(25))
            ),
            child: Text(I18nContent.sendLabel.tr,style: Theme.of(context).textTheme.labelLarge!.copyWith(
            color: Colors.white
          ),),
          color: kDTCloud500,height: 45,
          )
        ],
      ),
    );
  }
}

class TypePage extends StatefulWidget {
  const TypePage({Key? key}) : super(key: key);

  @override
  State<TypePage> createState() => _TypePageState();
}

class _TypePageState extends State<TypePage> {

  List<String> name = [
    I18nContent.supplier,
    I18nContent.enterPriseBuyerLabel,
    I18nContent.individualBuyer,
  ];
  List <bool> select =[
    false,
    false,
    false,
  ];

  List typIds = [];
  List typName = [];

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(onPressed: (){
            
            if(typIds.isEmpty){
              BotToast.showText(text: '請選擇一個類型');
              return;
            }
            print(typIds);
            print(typName);
            var params = {
              'typIds':typIds,
              'typName':typName,
            };
            Get.back(result: params);
            // Get.back(result: typIds);
          }, child: Text(I18nContent.enterLabel.tr))
        ],
      ),
      body: ListView.builder(itemBuilder: (context,index){
        return Column(
          children: [
            Container(
              child: ListTile(
                onTap: (){
                  select[index] =! select[index];
                  if(select[index] ==true){
                    typIds.add(index+1);
                    typName.add(name[index].tr);
                  }else if(select[index] ==false){
                    typIds.remove(index+1);
                    typName.remove(name[index].tr);
                  }

                  var params = {
                    'typIds':typIds,
                    'typName':typName,
                  };
                  Get.back(result: params);


                  setState(() {

                  });
                },
                title: Text(name[index].tr),
                trailing:select[index]==true? Image.asset('images/ic_cate_check.png',width: 15,height: 15,):
                Image.asset('images/ic_check.png',width: 15,height: 15,),
              ),
            ),
            Container(
              height: 0.5,
              color: Colors.grey.shade200,
            )
          ],
        );
      },itemCount: 3,),
    );
  }
}



