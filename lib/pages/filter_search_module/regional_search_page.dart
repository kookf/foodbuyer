import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/foodbuyer_colors.dart';
import '../../lang/message.dart';
import '../login_modules/select_region_modules/city_page.dart';
import '../login_modules/select_region_modules/select_region_detail_page.dart';
class RegionalSearchPage extends StatefulWidget {
  const RegionalSearchPage({Key? key}) : super(key: key);

  @override
  State<RegionalSearchPage> createState() => _RegionalSearchPageState();
}

class _RegionalSearchPageState extends State<RegionalSearchPage> {


  String region = 'Hong Kong';
  String cityName = 'Select City';

  int locationId = 1;
  int? pid;
  int? cityId;
  int? id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(
        title: Text(I18nContent.search.tr),
        actions: [
          TextButton(onPressed: (){
              Get.back(result: {
                'location_id':locationId,
                'pid':pid,
                'cityId':cityId,
                'id':id,
              });
          }, child: Text(I18nContent.enterLabel.tr))
        ],
      ),
      body: Column(
        children: [

          const SizedBox(height: 5,),
          Center(
            child: Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                  border: Border.all(color: kDTCloudGray,width: 1),
                  borderRadius: BorderRadius.all(Radius.circular(8))
              ),
              alignment: Alignment.centerLeft,
              width: Get.width-50,
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      region == 'Hong Kong'?Image.asset('images/ic_hongkong.png',width: 35,
                        height: 35,
                      ):region == 'Macao'?Image.asset('images/ic_macao.png',width: 35,
                        height: 35,):Image.asset('images/ic_china.png',width: 35,height: 35,),
                      const SizedBox(width: 5,),
                      Text(region),
                    ],
                  ),
                  TextButton(onPressed: ()async{
                    var data = await Get.to(SelectCountryDetailPage());

                    locationId = data;
                    if(data == 1){
                      region = 'Hong Kong';
                    }else if(data == 2){
                      region = 'Macao';
                    }else{
                      region = 'China';
                    }
                    setState(() {

                    });
                  }, child: Text(I18nContent.change.tr))
                ],
              ),

            ),
          ),

          SizedBox(height: 15,),
          region=='China'? const SizedBox(height: 5,):SizedBox(),
          region=='China'? Center(
            child: Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                  border: Border.all(color: kDTCloudGray,width: 1),
                  borderRadius: BorderRadius.all(Radius.circular(8))
              ),
              alignment: Alignment.centerLeft,
              width: Get.width-50,
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
// 123123
                  Text(cityName),

                  TextButton(onPressed: ()async{
                    var data = await Get.to(CityPage());
                    if(data != null){
                      print(data);

                      cityName = data['cityName'];
                      pid = data['pid'];
                      cityId = data['cityId'];
                      id = data['id'];
                      // var cityPid = data['cityPid'];
                      // var cityId = data['cityId'];
                      // await PersistentStorage().setStorage('cityPid', cityPid);
                      // await PersistentStorage().setStorage('cityId', cityId);
                      // await PersistentStorage().setStorage('cityQid', data['id']);
                    }

                    setState(() {

                    });
                  }, child: Text(I18nContent.change.tr))
                ],
              ),

            ),
          ):SizedBox(),

        ],
      ),
    );
  }
}
